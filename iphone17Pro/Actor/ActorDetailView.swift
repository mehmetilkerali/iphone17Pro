import SwiftUI
import SwiftData
import SwiftUI
import AVKit
import PhotosUI
import AVFoundation
import Photos
import MapKit

struct ActorDetailView: View {
    
    let actor: Actor
    @Environment(\.dismiss) var dismiss
    @State private var isLiked: Bool = false
    @StateObject private var viewModel = ActorDetailViewModel()
    
    var body: some View {
        
        ZStack(alignment: .top){
            AsyncImage(url: actor.posterURL) { image in
                image
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity,maxHeight: 500)
                    .clipped()
            } placeholder: {
                
            }.blur(radius: 40)
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack{
                    
                    ToolBar(title: actor.name ?? "",isLiked: $isLiked).skeleton(viewModel.isLoading == true)
                    
                    ZStack(alignment: .topTrailing){
                        AsyncImage(url: actor.posterURL) { image in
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
                    
                    OverviewText(title: "Oyuncu Hakkında",content: viewModel.actorDetail?.biography ?? "").skeleton(viewModel.isLoading == true)
                    HorizontalListMovieOrTVShow(movies: viewModel.personResponse?.cast.map{$0.asMovie} ?? [], title: "Öne Çıkan Filmler").skeleton(viewModel.isLoading == true)
                    
                    HorizontalListMovieOrTVShow(movies: viewModel.personResponse?.crew.map{$0.asMovie} ?? [],title: "Crew").skeleton(viewModel.isLoading == true)
                    
                }
            }.padding(.top,-30)
        }
        .ignoresSafeArea()
        .enableSwipeBack()
        .navigationBarBackButtonHidden()
        .frame(maxWidth: .infinity,maxHeight: .infinity)
        .background(AppColors.primaryDark)
        .task {
            await viewModel.fetchActorMoviesResult(personId: String(actor.id))
            await viewModel.fetchActorDetailResult(personId: String(actor.id))
        }
    }
}

#Preview {
    ActorDetailView(actor: Actor(id: 287, name: "Brad Pit", originalName: "Brad Pit", gender: 0, knownForDepartment: "", profilePath: "/hwNtEmmugU5Yd7hpfprNWI0DGIn.jpg", creditId: "123", department: "", character: "", job: "", overview: "", backdrop_path: "", release_date: "", adult: true, popularity: 0.0,original_title: "Titanic"))
}
