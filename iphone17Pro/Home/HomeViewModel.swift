
import SwiftUI
import Combine
import Foundation

@MainActor
class HomeViewModel: ObservableObject {
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var popularMovie: [Movie] = []
    @Published var topRatedMovie: [Movie] = []
    @Published var upComingMovie: [Movie] = []
    @Published var searchResult: [Media] = []
    @Published var popularPersonResult: PopularActorResponse? = nil
    @Published var searchText: String = ""
    var isLoaded = false
    
    func fetchAllMovies() async {
            guard !isLoaded else { return }  // sadece ilk sefer çalışacak
            isLoaded = true
            await fetchPopularMovies()
            await fetchTopRatedMovies()
            await fetchUpComingMovies()
            await fetchPopularPersonResult()
        }
    
    
    func fetchSearchResult(query: String) async {
        isLoading = true
        errorMessage = nil

        let urlString = Api.BaseUrl + Api.search
        guard var components = URLComponents(string: urlString) else {
            errorMessage = "Geçersiz URL"
            isLoading = false
            return
        }

        components.queryItems = [
            URLQueryItem(name: "language", value: Api.language),
            URLQueryItem(name: "page", value: "1"),
            URLQueryItem(name: "query", value: query)
        ]

        guard let url = components.url else {
            errorMessage = "Geçersiz URL"
            isLoading = false
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(Api.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let decodedResponse = try JSONDecoder().decode(SearchResponse.self, from: data)
            searchResult = decodedResponse.results

        } catch {
            errorMessage = "Veri çekilemedi: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func fetchPopularPersonResult() async {
        isLoading = true
        errorMessage = nil

        let urlString = Api.BaseUrl + Api.popularPerson
        guard var components = URLComponents(string: urlString) else {
            errorMessage = "Geçersiz URL"
            isLoading = false
            return
        }

        components.queryItems = [
            URLQueryItem(name: "language", value: Api.language),
            URLQueryItem(name: "page", value: "1")
        ]

        guard let url = components.url else {
            errorMessage = "Geçersiz URL"
            isLoading = false
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(Api.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let decodedResponse = try JSONDecoder().decode(PopularActorResponse.self, from: data)
            popularPersonResult = decodedResponse

        } catch {
            errorMessage = "Veri çekilemedi: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func fetchPopularMovies() async {
        isLoading = true
        errorMessage = nil

        let urlString = Api.BaseUrl + Api.popularMovies
        guard var components = URLComponents(string: urlString) else {
            errorMessage = "Geçersiz URL"
            isLoading = false
            return
        }

        components.queryItems = [
            URLQueryItem(name: "language", value: Api.language),
            URLQueryItem(name: "page", value: "1")
        ]

        guard let url = components.url else {
            errorMessage = "Geçersiz URL"
            isLoading = false
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(Api.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        do {
            // 4️⃣ API çağrısı
            let (data, _) = try await URLSession.shared.data(for: request)

            // 5️⃣ JSON decode
            let decodedResponse = try JSONDecoder().decode(MovieResponse.self, from: data)
            popularMovie = decodedResponse.results

        } catch {
            errorMessage = "Veri çekilemedi: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func fetchTopRatedMovies() async {
        isLoading = true
        errorMessage = nil

        let urlString = Api.BaseUrl + Api.topRated
        guard var components = URLComponents(string: urlString) else {
            errorMessage = "Geçersiz URL"
            isLoading = false
            return
        }

        components.queryItems = [
            URLQueryItem(name: "language", value: Api.language),
            URLQueryItem(name: "page", value: "1")
        ]

        guard let url = components.url else {
            errorMessage = "Geçersiz URL"
            isLoading = false
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(Api.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let decodedResponse = try JSONDecoder().decode(MovieResponse.self, from: data)
            topRatedMovie = decodedResponse.results

        } catch {
            errorMessage = "Veri çekilemedi: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func fetchUpComingMovies() async {
        isLoading = true
        errorMessage = nil

        let urlString = Api.BaseUrl + Api.upcoming
        guard var components = URLComponents(string: urlString) else {
            errorMessage = "Geçersiz URL"
            isLoading = false
            return
        }

        components.queryItems = [
            URLQueryItem(name: "language", value: Api.language),
            URLQueryItem(name: "page", value: "1")
        ]

        guard let url = components.url else {
            errorMessage = "Geçersiz URL"
            isLoading = false
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(Api.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let decodedResponse = try JSONDecoder().decode(MovieResponse.self, from: data)
            upComingMovie = decodedResponse.results

        } catch {
            errorMessage = "Veri çekilemedi: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
}
