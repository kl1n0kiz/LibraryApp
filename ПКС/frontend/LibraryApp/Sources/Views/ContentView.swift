import SwiftUI

struct ContentView: View {
    @StateObject private var booksViewModel = BooksViewModel()
    
    var body: some View {
        NavigationStack {
            BooksListView(viewModel: booksViewModel)
                .navigationTitle("Библиотека")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Menu {
                            Button {
                                // Navigation handled in views
                            } label: {
                                Label("Авторы", systemImage: "person.2")
                            }
                            
                            Button {
                                // Navigation handled in views
                            } label: {
                                Label("Жанры", systemImage: "books.vertical")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
        }
        .task {
            await booksViewModel.loadData()
        }
    }
}
