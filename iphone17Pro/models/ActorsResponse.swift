import Foundation

struct ActorsResponse: Codable {
    let cast: [Actor]
    let crew: [Actor]

    enum CodingKeys: String, CodingKey {
        case cast = "cast"
        case crew = "crew"
    }
}

struct PopularActorResponse: Codable {
    let results: [Actor]
    
    enum CodingKeys: String, CodingKey {
        case results = "results"
    }
}


struct Actor: Codable, Identifiable {
    let id: Int
    let name: String?
    let originalName: String?
    let gender: Int?
    let knownForDepartment: String?
    let profilePath: String?
    let creditId: String?
    let department: String?
    let character: String?
    let job: String?
    let overview: String?
    let backdrop_path: String?
    let release_date: String?
    let adult: Bool
    let popularity: Double?
    let original_title: String?
    
    var asMovie: Movie {
            Movie(
                id: id,
                title: original_title,
                originalTitle: originalName,
                originalLanguage: "",
                overview: overview,
                popularity: popularity,
                posterPath: backdrop_path,
                backdropPath: backdrop_path,
                releaseDate: release_date,
                adult: adult,
                video: false,
                voteAverage: popularity,
                voteCount: 0,
                genreIDs: [],
                media_type: ""
            )
        }
    
    var posterURL: URL? {
        let path = profilePath ?? backdrop_path
        guard let path else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(path)")
    }

    // Eğer JSON snake_case ise CodingKeys ile eşleştiriyoruz
    enum CodingKeys: String, CodingKey {
        case id, name, gender, department, job, adult, popularity, overview, release_date, backdrop_path,original_title
        case originalName = "original_name"
        case knownForDepartment = "known_for_department"
        case profilePath = "profile_path"
        case creditId = "credit_id"
        case character = "character"
    }
}

struct ActorDetail: Codable, Identifiable {
    let id: Int
    let adult: Bool
    let alsoKnownAs: [String]
    let biography: String
    let birthday: String?
    let deathday: String?
    let gender: Int
    let homepage: String?
    let imdbId: String?
    let knownForDepartment: String
    let name: String
    let placeOfBirth: String?
    let popularity: Double?
    let profilePath: String?

    enum CodingKeys: String, CodingKey {
        case adult
        case alsoKnownAs = "also_known_as"
        case biography
        case birthday
        case deathday
        case gender
        case homepage
        case id
        case imdbId = "imdb_id"
        case knownForDepartment = "known_for_department"
        case name
        case placeOfBirth = "place_of_birth"
        case popularity
        case profilePath = "profile_path"
    }
}

