import Foundation

struct AnimeEntry: Identifiable, Equatable {
    let id: Int
    var progress: Int
    let media: Media

    /// Episodes released so far (nil if unknown).
    var airedEpisodes: Int? {
        if let next = media.nextEpisode { return next - 1 }
        return media.episodes
    }

    var episodesBehind: Int {
        guard let aired = airedEpisodes else { return 0 }
        return max(aired - progress, 0)
    }

    var isBehind: Bool { episodesBehind > 0 }
}

struct Media: Equatable {
    let id: Int
    let title: String
    let coverURL: URL?
    let siteURL: URL?
    let synonyms: [String]
    let averageScore: Int?
    let seasonYear: Int?
    let episodes: Int?
    let nextEpisode: Int?
    let airingAt: Date?
    let isReleasing: Bool
    let endYear: Int?
    let endMonth: Int?

    /// Releasing, or finished during the current season (Jan–Mar, Apr–Jun, Jul–Sep, Oct–Dec).
    var isInCurrentSeason: Bool {
        if isReleasing { return true }
        guard let endYear, let endMonth else { return false }
        let now = Calendar.current.dateComponents([.year, .month], from: .now)
        return endYear == now.year && (endMonth - 1) / 3 == (now.month! - 1) / 3
    }
}

/// User-defined link for a title (stream site, download, etc.).
struct CustomLink: Codable, Equatable, Identifiable {
    var id = UUID()
    var name: String
    var url: URL

    var displayName: String { name.isEmpty ? url.host() ?? url.absoluteString : name }

    /// Parses user input, defaulting to https when no scheme is given.
    static func url(from text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let url = URL(string: trimmed) else { return nil }
        return url.scheme == nil ? URL(string: "https://" + trimmed) : url
    }
}

// MARK: - GraphQL payloads

struct GraphQLResponse<T: Decodable>: Decodable {
    let data: T?
    let errors: [GraphQLError]?
}

struct GraphQLError: Decodable {
    let message: String
}

struct ViewerPayload: Decodable {
    let viewer: Viewer

    enum CodingKeys: String, CodingKey { case viewer = "Viewer" }

    struct Viewer: Decodable {
        let id: Int
        let name: String
    }
}

struct ListPayload: Decodable {
    let collection: Collection

    enum CodingKeys: String, CodingKey { case collection = "MediaListCollection" }

    struct Collection: Decodable {
        let lists: [List]
    }

    struct List: Decodable {
        let entries: [Entry]
    }

    struct Entry: Decodable {
        let id: Int
        let progress: Int
        let media: RawMedia
    }

    struct RawMedia: Decodable {
        let id: Int
        let status: String?
        let title: Title
        let coverImage: Cover
        let siteUrl: String?
        let synonyms: [String]?
        let averageScore: Int?
        let seasonYear: Int?
        let episodes: Int?
        let nextAiringEpisode: Airing?
        let endDate: FuzzyDate?
    }

    struct Title: Decodable { let userPreferred: String }
    struct Cover: Decodable { let extraLarge: String?; let large: String? }
    struct Airing: Decodable { let episode: Int; let airingAt: Int }
    struct FuzzyDate: Decodable { let year: Int?; let month: Int? }
}

struct SavePayload: Decodable {
    let entry: Saved

    enum CodingKeys: String, CodingKey { case entry = "SaveMediaListEntry" }

    struct Saved: Decodable {
        let id: Int
        let progress: Int
    }
}
