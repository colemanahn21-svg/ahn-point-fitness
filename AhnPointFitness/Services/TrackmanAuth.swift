import Foundation
import Security

/// Sign-in to TrackMan's cloud with the device-code flow.
///
/// TrackMan has no public golf API. This uses the same login and GraphQL
/// API the TrackMan Golf app does, with its public client id (no secret),
/// read-only and for this one account. It can break whenever TrackMan
/// changes it; typing numbers into the log form always still works.
///
/// The flow: ask for a code, open the TrackMan login page in Safari, and
/// poll the token endpoint until the user approves. The password is only
/// ever typed on TrackMan's own page. Tokens live in the Keychain.
enum TrackmanConfig {
    static let authority = "https://login.trackmangolf.com"
    static let deviceEndpoint = authority + "/connect/deviceauthorization"
    static let tokenEndpoint = authority + "/connect/token"
    static let revocationEndpoint = authority + "/connect/revocation"
    static let graphQLEndpoint = "https://api.trackmangolf.com/graphql"
    /// The TrackMan Golf app's public client (see docs: l3wi/apiman protocol.md).
    static let clientID = "old-golf-app.c686e909-5102-45ac-9860-8d0b789073ae"
    static let scopes = "openid offline_access profile https://auth.trackman.com/dr/simulate https://auth.trackman.com/dr/cloud https://auth.trackman.com/login/autoconsent"
    static let keychainService = "com.ahnpoint.trackman"

    /// HTTPS only (App Transport Security, TLS 1.2+), and nothing kept on
    /// disk: no response cache and no cookies. Tokens live only in the Keychain.
    static let session: URLSession = {
        let c = URLSessionConfiguration.ephemeral
        c.urlCache = nil
        c.httpCookieStorage = nil
        c.httpShouldSetCookies = false
        c.requestCachePolicy = .reloadIgnoringLocalCacheData
        c.tlsMinimumSupportedProtocolVersion = .TLSv12
        c.timeoutIntervalForRequest = 30
        return URLSession(configuration: c)
    }()

    /// The sign-in page must be TrackMan's own, over HTTPS, since it is where
    /// the password gets typed.
    static func isTrustedLoginURL(_ url: URL) -> Bool {
        guard url.scheme?.lowercased() == "https", let host = url.host?.lowercased() else { return false }
        return host == "trackmangolf.com" || host.hasSuffix(".trackmangolf.com")
    }
}

enum TrackmanError: LocalizedError {
    case notConnected
    case loginExpired
    case loginDenied
    case http(Int, String)
    case api(String)
    case keychain(OSStatus)

    var errorDescription: String? {
        switch self {
        case .notConnected: return "TrackMan isn't connected."
        case .loginExpired: return "The sign-in code expired. Start again."
        case .loginDenied:  return "The sign-in was declined."
        case .http(let s, _): return "TrackMan answered HTTP \(s)."
        case .api(let m):   return "TrackMan: \(m)"
        case .keychain(let s): return "Keychain error \(s)."
        }
    }
}

/// What the user needs to approve a sign-in.
struct TrackmanDeviceCode: Equatable {
    let deviceCode: String
    let userCode: String
    let loginURL: URL
    let expiresAt: Date
    let interval: TimeInterval
}

@MainActor
final class TrackmanAuth: ObservableObject {
    @Published private(set) var isConnected = false

    private let session: URLSession
    private var refreshInFlight: Task<String, Error>?

    private enum Key {
        static let access = "access_token"
        static let refresh = "refresh_token"
        static let expiresAt = "expires_at"
    }

    init(session: URLSession = TrackmanConfig.session) {
        self.session = session
        isConnected = Self.load(Key.refresh) != nil || Self.load(Key.access) != nil
    }

    // MARK: Sign-in

    func requestCode() async throws -> TrackmanDeviceCode {
        struct Response: Decodable {
            let device_code: String
            let user_code: String
            let verification_uri: String
            let verification_uri_complete: String?
            let expires_in: Double
            let interval: Double?
        }
        let data = try await post(TrackmanConfig.deviceEndpoint, [
            "client_id": TrackmanConfig.clientID,
            "scope": TrackmanConfig.scopes,
        ])
        let r = try JSONDecoder().decode(Response.self, from: data)
        guard let url = URL(string: r.verification_uri_complete ?? r.verification_uri),
              TrackmanConfig.isTrustedLoginURL(url) else {
            throw TrackmanError.api("the sign-in page isn't a TrackMan HTTPS page, so it won't be opened")
        }
        return TrackmanDeviceCode(deviceCode: r.device_code, userCode: r.user_code, loginURL: url,
                                  expiresAt: Date().addingTimeInterval(r.expires_in),
                                  interval: max(r.interval ?? 5, 1))
    }

    /// Polls until the user approves on TrackMan's page, then stores tokens.
    /// Cancelling the task stops the polling.
    ///
    /// Approving means switching to Safari, and iOS suspends this app there:
    /// a poll in flight dies with "The network connection was lost." Those
    /// errors are skipped, so polling picks up again on return.
    func waitForApproval(_ code: TrackmanDeviceCode) async throws {
        var interval = code.interval
        while Date() < code.expiresAt {
            try await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
            let data: Data, status: Int
            do {
                (data, status) = try await postRaw(TrackmanConfig.tokenEndpoint, [
                    "grant_type": "urn:ietf:params:oauth:grant-type:device_code",
                    "client_id": TrackmanConfig.clientID,
                    "device_code": code.deviceCode,
                ])
            } catch where Self.isTransient(error) {
                continue
            }
            if (200..<300).contains(status) {
                try store(try JSONDecoder().decode(TokenResponse.self, from: data))
                isConnected = true
                return
            }
            switch Self.oauthError(data) {
            case "authorization_pending": continue
            case "slow_down": interval += 5
            case "access_denied": throw TrackmanError.loginDenied
            case "expired_token": throw TrackmanError.loginExpired
            default: throw TrackmanError.http(status, String(data: data, encoding: .utf8) ?? "")
            }
        }
        throw TrackmanError.loginExpired
    }

    /// Forgets the tokens here and, best effort, revokes the refresh token
    /// at TrackMan so it stops working everywhere.
    func disconnect() {
        let refresh = Self.load(Key.refresh)
        for k in [Key.access, Key.refresh, Key.expiresAt] { Self.delete(k) }
        isConnected = false
        guard let refresh else { return }
        Task {
            _ = try? await postRaw(TrackmanConfig.revocationEndpoint, [
                "client_id": TrackmanConfig.clientID,
                "token": refresh,
                "token_type_hint": "refresh_token",
            ])
        }
    }

    // MARK: Tokens

    func accessToken(forceRefresh: Bool = false) async throws -> String {
        if !forceRefresh, let access = Self.load(Key.access),
           let raw = Self.load(Key.expiresAt), let exp = Double(raw),
           Date().timeIntervalSince1970 < exp - 60 {
            return access
        }
        if let inFlight = refreshInFlight { return try await inFlight.value }
        let task = Task { try await refresh() }
        refreshInFlight = task
        defer { refreshInFlight = nil }
        return try await task.value
    }

    private func refresh() async throws -> String {
        guard let refresh = Self.load(Key.refresh) else {
            // Signed in without a refresh token: once the access token
            // expires, the only way back is signing in again.
            disconnect()
            throw TrackmanError.notConnected
        }
        let (data, status) = try await postRaw(TrackmanConfig.tokenEndpoint, [
            "grant_type": "refresh_token",
            "client_id": TrackmanConfig.clientID,
            "refresh_token": refresh,
        ])
        guard (200..<300).contains(status) else {
            // Only a rejected refresh token means signing in again; network
            // and server errors keep the tokens for the next try.
            if Self.oauthError(data) == "invalid_grant" { disconnect() }
            throw TrackmanError.http(status, String(data: data, encoding: .utf8) ?? "")
        }
        let token = try JSONDecoder().decode(TokenResponse.self, from: data)
        try store(token)
        return token.access_token
    }

    private struct TokenResponse: Decodable {
        let access_token: String
        let refresh_token: String?
        let expires_in: Double
    }

    private func store(_ t: TokenResponse) throws {
        try Self.save(Key.access, t.access_token)
        // Keep the old refresh token if a refresh response omits a new one.
        if let r = t.refresh_token { try Self.save(Key.refresh, r) }
        try Self.save(Key.expiresAt, String(Date().timeIntervalSince1970 + t.expires_in))
    }

    /// Network failures worth retrying: the app was suspended mid-request,
    /// or the phone briefly lost signal.
    nonisolated static func isTransient(_ error: Error) -> Bool {
        guard let e = error as? URLError else { return false }
        return [.networkConnectionLost, .notConnectedToInternet, .timedOut,
                .cannotConnectToHost, .cannotFindHost, .dnsLookupFailed,
                .dataNotAllowed, .backgroundSessionWasDisconnected].contains(e.code)
    }

    nonisolated static func oauthError(_ data: Data) -> String? {
        (try? JSONSerialization.jsonObject(with: data) as? [String: Any])?["error"] as? String
    }

    // MARK: HTTP

    private func post(_ url: String, _ form: [String: String]) async throws -> Data {
        let (data, status) = try await postRaw(url, form)
        guard (200..<300).contains(status) else {
            throw TrackmanError.http(status, String(data: data, encoding: .utf8) ?? "")
        }
        return data
    }

    private func postRaw(_ url: String, _ form: [String: String]) async throws -> (Data, Int) {
        var req = URLRequest(url: URL(string: url)!)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        req.httpBody = form.map { k, v in
            "\(k)=\(v.addingPercentEncoding(withAllowedCharacters: allowed) ?? v)"
        }.joined(separator: "&").data(using: .utf8)
        let (data, response) = try await session.data(for: req)
        return (data, (response as? HTTPURLResponse)?.statusCode ?? 0)
    }

    // MARK: Keychain

    private static func base(_ account: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: TrackmanConfig.keychainService,
         kSecAttrAccount as String: account]
    }

    private static func save(_ account: String, _ value: String) throws {
        let attrs: [String: Any] = [kSecValueData as String: Data(value.utf8),
                                    kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly]
        var status = SecItemUpdate(base(account) as CFDictionary, attrs as CFDictionary)
        if status == errSecItemNotFound {
            status = SecItemAdd(base(account).merging(attrs) { $1 } as CFDictionary, nil)
        }
        guard status == errSecSuccess else { throw TrackmanError.keychain(status) }
    }

    private static func load(_ account: String) -> String? {
        var q = base(account)
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var out: AnyObject?
        guard SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess,
              let data = out as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private static func delete(_ account: String) {
        SecItemDelete(base(account) as CFDictionary)
    }
}
