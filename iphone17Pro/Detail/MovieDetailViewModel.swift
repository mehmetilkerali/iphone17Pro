
import SwiftUI
import Combine
import Foundation

@MainActor
class MovieDetailViewModel: ObservableObject {
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var actorResponse: ActorsResponse? = nil
    
    
    func fetchMovieActorsResult(movieId: String) async {
        isLoading = true
        errorMessage = nil

        let urlString = Api.BaseUrl + "movie/\(movieId)/credits"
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
            let decodedResponse = try JSONDecoder().decode(ActorsResponse.self, from: data)
            actorResponse = decodedResponse

        } catch {
            errorMessage = "Veri çekilemedi: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
}
