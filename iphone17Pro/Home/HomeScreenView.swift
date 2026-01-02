import SwiftUI
import SwiftData
import SwiftUI
import AVKit
import PhotosUI
import AVFoundation
import Photos
import MapKit

struct HomeScreenView: View {
    
    @StateObject private var viewModel = HomeViewModel()
    
    var body: some View {
        
        NavigationStack{
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .center) {
                
                    if viewModel.searchText.isEmpty{
                        UserView().skeleton(viewModel.isLoading == true)
                    }
                    
                    SearchView { text in
                        viewModel.searchText = text
                        Task {
                            await viewModel.fetchSearchResult(query: text)
                        }
                    }
                    if viewModel.searchText.count > 0 {
                        if viewModel.searchResult.count > 0{
                            VerticalSearchListMovieOrTVShow(movies: viewModel.searchResult,title: "SearchResult")
                        }
                        else{
                            VStack(spacing: 8){
                                Image("search_no_result")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 76, height: 76)
                                
                                Text("we are sorry, we can not find the movie :(")
                                    .bold()
                                    .foregroundColor(AppColors.white)
                                    .font(Font.system(size: 20, weight: .semibold))
                                    .frame(maxWidth: .infinity,alignment: .center)
                                
                                Text("Find your movie by Type title, categories, years, etc")
                                    .foregroundColor(AppColors.textGrey)
                                    .font(Font.system(size: 13, weight: .light))
                                    .frame(maxWidth: .infinity,alignment: .center)
                            }.padding(.top,240).skeleton(viewModel.isLoading == true)
                        }
                    }else{
                        SliderView(movies: viewModel.upComingMovie).skeleton(viewModel.isLoading == true)
                        HorizontalListMovieOrTVShow(movies: viewModel.popularMovie,title: "Populer Filmler").skeleton(viewModel.isLoading == true)
                        HorizontalListMovieOrTVShow(movies: viewModel.topRatedMovie,title: "Top 250 Filmler").skeleton(viewModel.isLoading == true)
                        HorizontalListActors(actors: viewModel.popularPersonResult?.results ?? [], title: "Popüler Oyuncular").skeleton(viewModel.isLoading == true)
                    }
                }.frame(maxWidth: .infinity,maxHeight: .infinity)
                    .background(AppColors.primaryDark)
                    .task {
                        await viewModel.fetchAllMovies()
                    }
            }.background(AppColors.primaryDark)
        }
    }
}

struct UserView : View {
    var body: some View {
    
        HStack{
            Image(systemName: "person.fill")
                .font(.system(size: 28, weight: .semibold))
                .foregroundColor(.white)
                .padding(10)
                .background(
                    AppColors.primarySoft
                        .opacity(0.8)
                        .cornerRadius(16)
                )
            
            VStack(alignment: .leading){
                
                Text("Mehmet Ali İlker")
                    .bold()
                    .foregroundColor(AppColors.white)
                    .font(Font.system(size: 20, weight: .semibold))
                    .frame(maxWidth: .infinity,alignment: .leading)
                
                
                Text("Let’s stream your favorite movie")
                    .foregroundColor(AppColors.textGrey)
                    .font(Font.system(size: 13, weight: .light))
                    .frame(maxWidth: .infinity,alignment: .leading)
            }
            
            Image(systemName: "heart.fill")
                .font(.system(size: 28, weight: .semibold))
                .foregroundColor(.red)
                .padding(10)
                .background(
                    AppColors.primarySoft
                        .opacity(0.8)
                        .cornerRadius(16)
                )
            
        }.padding(.horizontal,16)
            .padding(.bottom,16)
    }
}

struct SearchView: View {
    @State private var searchText = ""
    let onTextChange: (String) -> Void
    var body: some View {
        
        HStack{
            ZStack(alignment: .trailing){
                if searchText.isEmpty {
                    Text("Search movies...")
                        .foregroundColor(AppColors.textGrey)
                        .padding(.leading, 16)
                        .frame(maxWidth: .infinity,alignment: .leading)
                }
                TextField("", text: $searchText)
                    .padding(16)
                    .foregroundColor(AppColors.white)
                    .frame(maxWidth: .infinity,alignment: .leading)
                    .onChange(of: searchText) { _, newValue in
                        onTextChange(newValue)
                    }
                
                if searchText.isEmpty == false{
                    Button{
                        searchText.removeAll()
                    }label: {
                        Text("İptal")
                            .foregroundColor(AppColors.white)
                            .padding(.trailing,16)
                    }
                }
                    
            }.background(AppColors.primarySoft)
                .cornerRadius(24)
                .padding(.horizontal, 16)
            
        }
    }
}

struct SliderView: View {
    var movies: [Movie]
    
    var body: some View {
        TabView {
            ForEach(movies) { movie in
                NavigationLink {MovieDetailView(movie: movie)
                } label: {
                    ZStack(alignment: .bottom){
                        AsyncImage(url: movie.backdropURL) { image in
                            image.resizable()
                                .scaledToFill()
                        } placeholder: {
                            Color.gray
                        }
                        .frame(height: 200)
                        .cornerRadius(12)
                        .padding(.horizontal, 16)
                        
                        VStack(alignment: .leading){
                            Text(movie.title ?? "-")
                                .lineLimit(1)
                                .padding(.horizontal,26)
                                .foregroundColor(AppColors.textWhiteGrey)
                                .font(Font.title2.bold())
                            Text(movie.overview ?? "-")
                                .lineLimit(3)
                                .font(.system(size: 10))
                                .foregroundColor(AppColors.textWhiteGrey)
                                .font(Font.subheadline.bold())
                                .padding(.horizontal,26)
                        }.frame(maxWidth: .infinity).padding(.bottom,24)
                    }.shadow(radius: 3)
                }
            }
        }
        .frame(height: 220)
        .tabViewStyle(.page)
        .indexViewStyle(.page(backgroundDisplayMode: .never))
    }
}

struct VerticalSearchListMovieOrTVShow: View {
    var movies: [Media]
    var title : String
    var body: some View {
        
        VStack(alignment: .leading,spacing: 5){
            ScrollView(.vertical){
                VStack(spacing: 12){
                    
                    if movies.filter({$0.mediaType == MediaType.person}).isEmpty == false{
                        
                        let persons: [Actor] = movies
                            .filter { $0.mediaType == .person }
                            .map { movie in
                                Actor(
                                    id: movie.id,
                                    name: movie.name ?? "",
                                    originalName: movie.originalName ?? "",
                                    gender: movie.gender ?? 0,
                                    knownForDepartment: movie.knownForDepartment ?? "",
                                    profilePath: movie.knownFor?.first?.backdropPath,
                                    creditId:  "",
                                    department: "",
                                    character: "",
                                    job: "",
                                    overview: "",
                                    backdrop_path: "",
                                    release_date: "",
                                    adult: false,
                                    popularity: 0.0,
                                    original_title: ""
                                )
                            }
                        
                        HorizontalListActors(actors: persons, title: "Actors")
                        
                    }
                    
                    if movies.filter({$0.mediaType == MediaType.tv}).isEmpty == false{
                        let tvShow = movies.map { $0.asMovie }
                        HorizontalListMovieOrTVShow(movies: tvShow, title: "TV Show")
                    }
                    
                    let filterMovies = movies.filter{$0.mediaType == MediaType.movie}
                    if filterMovies.isEmpty == false{
                        VStack{
                            Text("Movies")
                                .font(.system(size: 24))
                                .foregroundColor(AppColors.textWhiteGrey)
                                .bold()
                                .padding(.top,10)
                                .frame(maxWidth: .infinity,alignment: .leading)
                                .padding(.leading,16)
                            
                            ForEach(filterMovies) { movie in
                                NavigationLink {
                                    MovieDetailView(movie: movie.asMovie)
                                } label: {
                                    HStack(spacing: 0){
                                        ZStack(alignment: .topTrailing){
                                            AsyncImage(url: movie.posterURL) { image in
                                                image
                                                    .resizable()
                                                    .scaledToFill()
                                                    .frame(width: 100, height: 160)
                                                    .clipped()
                                            } placeholder: {
                                                Color.gray
                                                    .frame(width: 100, height: 160)
                                            }
                                        }.frame(width: 100, height: 160)
                                        
                                        VStack(alignment: .leading,spacing: 4){
                                            Text("Free")
                                                .lineLimit(3)
                                                .font(.system(size: 14))
                                                .foregroundColor(AppColors.textWhiteGrey)
                                                .padding(.horizontal,15).padding(.vertical,6)
                                                .background(AppColors.primaryAccent.cornerRadius(10).shadow(radius: 2))
                                                .font(Font.title2.bold())
                                            
                                            Text(movie.title ?? "")
                                                .lineLimit(3)
                                                .font(.system(size: 16))
                                                .bold()
                                                .foregroundColor(AppColors.white)
                                                .font(Font.title3.bold())
                                                .multilineTextAlignment(.center)
                                            
                                            Text(String(movie.voteAverage ?? 0.0))
                                                .lineLimit(3)
                                                .font(.system(size: 14))
                                                .foregroundColor(AppColors.textWhiteGrey)
                                                .padding(.horizontal,15).padding(.vertical,6)
                                                .background(AppColors.orange.cornerRadius(10).shadow(radius: 2))
                                                .font(Font.title2.bold())
                                                .bold()
                                            
                                            Text(String(movie.releaseDate ?? ""))
                                                .lineLimit(3)
                                                .font(.system(size: 16))
                                                .foregroundColor(AppColors.textGrey)
                                                .font(Font.title2.bold())
                                            
                                        }.frame(maxWidth: .infinity,alignment: .leading).padding(.leading,10)
                                    }.padding(.horizontal,16)
                                }
                            }
                        }
                    }
                }
            }.scrollIndicators(.hidden)
        }
    }
}

struct HorizontalListMovieOrTVShow: View {
    var movies: [Movie]
    var title : String
    @State private var navigate = false
    @State private var selectedMovie: Movie? = nil
    var body: some View {
        
        VStack(alignment: .leading,spacing: 5){
            if(movies.count > 0){
                Text(title)
                    .font(.system(size: 24))
                    .foregroundColor(AppColors.textWhiteGrey)
                    .bold()
                    .padding(.leading,16)
                    .padding(.top,10)
               
                ScrollView(.horizontal){
                    HStack(spacing: 12){
                        ForEach(movies) { movie in
                            NavigationLink {MovieDetailView(movie: movie)
                            } label: {
                                CoverImageMovieOrTVShow(movie: movie)
                                    .padding(.vertical, 16)
                            }
                        }
                    }.padding(.horizontal, 16)
                }.scrollIndicators(.hidden)
            }
        }
    }
}

struct CoverImageMovieOrTVShow: View {
    var movie: Movie
    var body: some View {
        
        VStack(spacing: 0) {
            ZStack(alignment: .topTrailing){
                AsyncImage(url: movie.posterURL) { image in
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: 135, height: 200)
                        .clipped()
                } placeholder: {
                    Color.gray
                        .frame(width: 135, height: 200)
                }
                
                Text(String(format: "%.1f", movie.voteAverage ?? 0.0))
                        .lineLimit(1)
                        .padding(6)
                        .background(.ultraThinMaterial)
                        .cornerRadius(8)
                        .padding(8)
                        .foregroundColor(AppColors.orange)
                
            }.frame(width: 135, height: 200)
            
            // Metin alanı
            VStack(alignment: .leading, spacing: 2) {
                Text(movie.title ?? "-")
                    .lineLimit(1)
                    .foregroundColor(AppColors.textWhiteGrey)
                Text(movie.overview ?? "-")
                    .lineLimit(2)
                    .font(.system(size: 10))
                    .foregroundColor(AppColors.textGrey)
            }
            .padding(5)
            .frame(width: 135,height: 60,alignment: .leading)
            .background(AppColors.primarySoft)
        }
        .frame(width: 135)
        .cornerRadius(8)
        .shadow(radius: 3)
    }
}

#Preview {
    HomeScreenView()
}
