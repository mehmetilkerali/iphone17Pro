import SwiftUI
import SwiftData
import SwiftUI
import AVKit
import PhotosUI
import AVFoundation
import Photos
import MapKit

struct MovieDetailView: View {
    
    let movie: Movie
    @State private var isLiked: Bool = false
    @StateObject private var viewModel = MovieDetailViewModel()
    
    var body: some View {
        
        ZStack(alignment: .top){
            AsyncImage(url: movie.posterURL) { image in
                image
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity,maxHeight: 500)
                    .clipped()
            } placeholder: {
                
            }.blur(radius: 40)
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack{
                    
                    ToolBar(title: movie.originalTitle ?? "",isLiked: $isLiked).skeleton(viewModel.isLoading == true)
                    
                    ZStack(alignment: .topTrailing){
                        AsyncImage(url: movie.posterURL) { image in
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 205,height: 287)
                                .clipped()
                        } placeholder: {
                            Color.gray
                        }
                    }
                    .frame(width: 205,height: 287)
                    .background(Color.gray)
                    .cornerRadius(8)
                    .padding(.vertical,20).skeleton(viewModel.isLoading == true)
                    
                    
                        
                    
                    HStack(spacing: 4){
                        HStack{
                            Image(systemName: "star.fill")
                                .foregroundColor(AppColors.white)
                            
                            Text(String(movie.voteAverage ?? 0.0))
                                .lineLimit(3)
                                .font(.system(size: 16))
                                .foregroundColor(AppColors.textWhiteGrey)
                                .bold()
                                .font(Font.title2.bold())
                        }.padding(.horizontal,15).padding(.vertical,6)
                            .background(AppColors.orange.cornerRadius(10).shadow(radius: 2))
                        
                        HStack{
                            Image(systemName: "calendar")
                                .foregroundColor(AppColors.white)
                            
                            Text(String(movie.releaseDate ?? ""))
                                .lineLimit(3)
                                .font(.system(size: 16))
                                .foregroundColor(AppColors.textWhiteGrey)
                                .bold()
                                .font(Font.title2.bold())
                        }.padding(.horizontal,15).padding(.vertical,6)
                            .background(AppColors.primaryAccent.cornerRadius(10).shadow(radius: 2))
                        
                        HStack{
                            Image(systemName: "flame.fill")
                                .foregroundColor(AppColors.white)
                            
                            Text(String(movie.popularity ?? 0.0))
                                .lineLimit(3)
                                .font(.system(size: 16))
                                .foregroundColor(AppColors.textWhiteGrey)
                                .bold()
                                .font(Font.title2.bold())
                        }.padding(.horizontal,15).padding(.vertical,6)
                            .background(AppColors.red.cornerRadius(10).shadow(radius: 2))
                    }.padding(.bottom,20).skeleton(viewModel.isLoading == true)
                    
                                        
                    OverviewText(title: "Hikaye Akışı",content: movie.overview ?? "").skeleton(viewModel.isLoading == true)
                    
                    HorizontalListActors(actors: viewModel.actorResponse?.cast ?? [],title: "Öne Çıkan Oyuncular").skeleton(viewModel.isLoading == true)
                    
                    HorizontalListActors(actors: viewModel.actorResponse?.crew ?? [],title: "Crew").skeleton(viewModel.isLoading == true)
                }
            }.padding(.top,-30)
        }
        .ignoresSafeArea()
        .navigationBarBackButtonHidden()
        .enableSwipeBack()
        .frame(maxWidth: .infinity,maxHeight: .infinity)
        .background(AppColors.primaryDark)
        .task {
            await viewModel.fetchMovieActorsResult(movieId:String(movie.id ?? 0))
        }
    }
}

struct EnableSwipeBackModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .onAppear {
                DispatchQueue.main.async {
                    if let navController = findNavigationController() {
                        navController.interactivePopGestureRecognizer?.isEnabled = true
                        navController.interactivePopGestureRecognizer?.delegate = nil
                    }
                }
            }
        
    }
    
    private func findNavigationController() -> UINavigationController? {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = scene.windows.first,
              let rootVC = window.rootViewController else {
            return nil
        }
        return findNavigationController(in: rootVC)
    }
    
    private func findNavigationController(in viewController: UIViewController?) -> UINavigationController? {
        if let nav = viewController as? UINavigationController {
            return nav
        }
        for child in viewController?.children ?? [] {
            if let nav = findNavigationController(in: child) {
                return nav
            }
        }
        return nil
    }
}

extension View {
    func enableSwipeBack() -> some View {
        modifier(EnableSwipeBackModifier())
    }
}


struct ToolBar: View {
    let title : String
    @Binding var isLiked: Bool
    @Environment(\.dismiss) var dismiss
    var body: some View {
        
        HStack{
            Button {
                dismiss()
            } label:{
                Image(systemName: "chevron.left")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(10)
                    .glassEffect(.regular
                        .tint(.black)
                        .interactive()
                    )
            }
            
        
            
            Text(title)
                .font(.title3)
                .foregroundStyle(AppColors.white)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
            
            Button {
                isLiked = !isLiked
            } label:{
                Image(systemName: "heart.fill")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(isLiked == true ? .red : .white)
                    .padding(10)
                    .glassEffect(.regular
                        .tint(.black)
                        .interactive()
                    )
            }
        
        }.padding(.horizontal,16).padding(.top,100)
    }
}

struct OverviewText: View {
    let title: String
    let content: String
    
    @State private var isExpanded = false
    private let lineLimit = 3
    
    var body: some View {
        if content.isEmpty == false{
            VStack(spacing: 8) {
                
                Text(title)
                    .foregroundColor(AppColors.white)
                    .font(.title2)
                    .bold()
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Text(content)
                    .foregroundColor(AppColors.white)
                    .font(.subheadline)
                    .lineLimit(isExpanded ? nil : lineLimit)
                    .animation(.easeInOut, value: isExpanded)
                
                if content.count > 150 {
                    Button {
                        withAnimation {
                            isExpanded.toggle()
                        }
                    } label: {
                        Text(isExpanded ? "Daha Az Göster" : "Devamını Oku")
                            .font(.footnote)
                            .foregroundColor(AppColors.orange)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                
            }
            .padding(.horizontal, 16)
        }
    }
}


struct HorizontalListActors: View {
    var actors: [Actor]
    var title: String
    @State private var navigate = false
    @State private var selectedMovie: Movie? = nil
    var body: some View {
        
        VStack(alignment: .leading,spacing: 5){
            Text(title)
                .font(.system(size: 24))
                .foregroundColor(AppColors.textWhiteGrey)
                .bold()
                .padding(.leading,16)
                .padding(.top,10)
            ScrollView(.horizontal){
                HStack(spacing: 12){
                    ForEach(actors) { actor in
                        NavigationLink {
                            ActorDetailView(actor: actor)
                        } label: {
                            ActorView(actor: actor)
                                .padding(.vertical, 16)
                        }
                    }
                }.padding(.horizontal, 16)
            }.scrollIndicators(.hidden)
        }
    }
}

struct ActorView: View {
    var actor: Actor
    var body: some View {
        
        VStack(spacing: 0) {
            ZStack(alignment: .topTrailing){
                AsyncImage(url: actor.posterURL) { image in
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: 135, height: 200)
                        .clipped()
                } placeholder: {
                    Color.gray
                        .frame(width: 135, height: 200)
                }
                
                Text(String(format: "%.1f", actor.popularity ?? 0.0))
                        .lineLimit(1)
                        .padding(6)
                        .background(.ultraThinMaterial)
                        .cornerRadius(8)
                        .padding(8)
                        .foregroundColor(AppColors.orange)
                
            }.frame(width: 135, height: 200)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(actor.name ?? "")
                    .lineLimit(1)
                    .foregroundColor(AppColors.textWhiteGrey)
                
                Text(actor.character ?? "-")
                    .lineLimit(2)
                    .font(.system(size: 10))
                    .foregroundColor(AppColors.textGrey)
            }
            .padding(5)
            .frame(width: 135,height: 60)
            .background(AppColors.primarySoft)
        }
        .frame(width: 135)
        .cornerRadius(8)
        .shadow(radius: 3)
    }
}


#Preview {
    MovieDetailView(movie: Movie(id: 1168190, title: "the lord of the rings", originalTitle: "the lord of the rings fllow ship 2", originalLanguage: "tr", overview: "spiderman", popularity: 4.5, posterPath: "/3VIZRakftZZFys2ee9S7ufNNNyR.jpg", backdropPath: "image.jpg", releaseDate: "12.12.12", adult: true, video: true, voteAverage: 4.4, voteCount: 1234, genreIDs: [], media_type: "movie"))
}
