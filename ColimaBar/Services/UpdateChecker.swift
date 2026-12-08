import Foundation

enum UpdateChecker {
    private static let feedURL = URL(string: "https://api.github.com/repos/kry-oss/colimabar/releases/latest")!
    private static let colimaFeedURL = URL(string: "https://api.github.com/repos/abiosoft/colima/releases/latest")!

    enum Outcome {
        case available(UpdateInfo)
        case upToDate
        case failed
    }

    static func fetchLatest() async -> Outcome {
        let current = currentVersion()
        guard shouldCheck(currentVersion: current) else { return .upToDate }
        return await fetchFrom(feedURL, current: current)
    }

    static func fetchLatestColima(current: String) async -> UpdateInfo? {
        guard !current.isEmpty else { return nil }
        guard case .available(let info) = await fetchFrom(colimaFeedURL, current: current)
        else { return nil }
        return info
    }

    private static func fetchFrom(_ url: URL, current: String) async -> Outcome {
        var request = URLRequest(url: url)
        request.timeoutInterval = 5
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")

        guard let (data, response) = try? await URLSession.shared.data(for: request),
              let http = response as? HTTPURLResponse
        else { return .failed }

        guard http.statusCode == 200,
              let payload = try? JSONDecoder().decode(RawRelease.self, from: data)
        else { return .failed }

        let latest = payload.tagName.hasPrefix("v")
            ? String(payload.tagName.dropFirst())
            : payload.tagName

        guard UpdateInfo.isNewer(latest: latest, than: current) else { return .upToDate }

        return .available(UpdateInfo(
            currentVersion: current,
            latestVersion: latest,
            releaseURL: URL(string: payload.htmlURL) ?? url,
            publishedAt: payload.publishedAt.flatMap { ISO8601DateFormatter().date(from: $0) }
        ))
    }

    private static func currentVersion() -> String {
        (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? ""
    }

    private static func shouldCheck(currentVersion: String) -> Bool {
        !currentVersion.isEmpty
            && currentVersion.lowercased() != "dev"
            && !currentVersion.hasPrefix("0.0")
    }
}

private struct RawRelease: Decodable {
    let tagName: String
    let htmlURL: String
    let publishedAt: String?

    private enum CodingKeys: String, CodingKey {
        case tagName     = "tag_name"
        case htmlURL     = "html_url"
        case publishedAt = "published_at"
    }
}
