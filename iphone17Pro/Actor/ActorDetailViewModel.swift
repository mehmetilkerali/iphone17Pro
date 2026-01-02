
import SwiftUI
import Combine
import Foundation

@MainActor
class ActorDetailViewModel: ObservableObject {
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var personResponse: ActorsResponse? = nil
    @Published var actorDetail: ActorDetail? = nil
    
    
    func fetchActorMoviesResult(personId: String) async {
        isLoading = true
        errorMessage = nil

        let urlString = Api.BaseUrl + "person/\(personId)/movie_credits"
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
            personResponse = decodedResponse

        } catch {
            errorMessage = "Veri çekilemedi: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func fetchActorDetailResult(personId: String) async {
        isLoading = true
        errorMessage = nil

        let urlString = Api.BaseUrl + "person/\(personId)"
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
            let decodedResponse = try JSONDecoder().decode(ActorDetail.self, from: data)
            actorDetail = decodedResponse

        } catch {
            errorMessage = "Veri çekilemedi: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
}
