import Foundation

struct SearchResponse: Codable {
    let page: Int
    let results: [Media]
    let totalPages: Int
    let totalResults: Int

    enum CodingKeys: String, CodingKey {
        case page, results
        case totalPages = "total_pages"
        case totalResults = "total_results"
    }
}

// MARK: - Media Result
struct Media: Codable, Identifiable {
    let id: Int
    let mediaType: MediaType?
    let title: String?
    let originalTitle: String?
    let name: String?             // person için
    let originalName: String?     // person için
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let firstAirDate: String?     // tv için
    let popularity: Double
    let adult: Bool?
    let voteAverage: Double?
    let voteCount: Int?
    let video: Bool?
    let originalLanguage: String?
    let genreIDs: [Int]?
    let gender: Int?
    let knownForDepartment: String?
    let knownFor: [Media]?
    
    var asMovie: Movie {
            Movie(
                id: id,
                title: title,
                originalTitle: originalTitle,
                originalLanguage: originalLanguage,
                overview: overview,
                popularity: popularity,
                posterPath: posterPath,
                backdropPath: backdropPath,
                releaseDate: releaseDate,
                adult: adult,
                video: video,
                voteAverage: voteAverage,
                voteCount: voteCount,
                genreIDs: [],
                media_type: ""
            )
        }
    
    var posterURL: URL? {
        guard let path = posterPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(path)")
    }

    enum CodingKeys: String, CodingKey {
        case id
        case mediaType = "media_type"
        case title
        case originalTitle = "original_title"
        case name
        case originalName = "original_name"
        case overview
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case releaseDate = "release_date"
        case firstAirDate = "first_air_date"
        case popularity
        case adult
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case video
        case originalLanguage = "original_language"
        case genreIDs = "genre_ids"
        case gender
        case knownForDepartment = "known_for_department"
        case knownFor = "known_for"
    }
}

// MARK: - Media Type
enum MediaType: String, Codable {
    case movie
    case tv
    case person
}
