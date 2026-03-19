//
//  FilmListView.swift
//  GhibliApp
//
//  Created by 정홍섭 on 3/11/26.
//

import SwiftUI

struct FilmListView: View {
    
    // films: [Film]
    @State private var filmsViewModel = FilmsViewModel()
    
    var body: some View {
        NavigationStack {
            switch filmsViewModel.state {
            case .idle:
                Text("No Films yet")
            case .loading:
                ProgressView {
                    Text("Loading ...")
                }
            case .loaded(let films):
                List(films) {
                    Text($0.title)
                }
            case .error(let error):
                Text(error).foregroundStyle(.pink)
            }
            
            // List(films)
            // List(filmsViewModel.films) {
            //      Text($0.title)
            // }
            // .task {
            //      await filmsViewModel.fetchFilms()
            //      await filmsViewModel.fetch()
            // }
        }
        .task {
            await filmsViewModel.fetch()
        }
    }
}

#Preview {
    FilmListView()
}
