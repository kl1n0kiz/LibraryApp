import Foundation
import SwiftUI

@MainActor
class BooksViewModel: ObservableObject {
    @Published var books: [Book] = []
    @Published var authors: [Author] = []
    @Published var genres: [Genre] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    @Published var searchText = ""
    @Published var selectedAuthorId: Int?
    @Published var selectedGenreId: Int?
    
    private let apiService = APIService.shared
    
    var filteredBooks: [Book] {
        books
    }
    
    var totalBooksInStock: Int {
        books.reduce(0) { $0 + $1.quantityInStock }
    }
    
    func loadData() async {
        isLoading = true
        errorMessage = nil
        
        do {
            async let booksTask = apiService.fetchBooks(
                search: searchText.isEmpty ? nil : searchText,
                authorId: selectedAuthorId,
                genreId: selectedGenreId
            )
            async let authorsTask = apiService.fetchAuthors()
            async let genresTask = apiService.fetchGenres()
            
            let (fetchedBooks, fetchedAuthors, fetchedGenres) = try await (booksTask, authorsTask, genresTask)
            
            books = fetchedBooks
            authors = fetchedAuthors
            genres = fetchedGenres
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func loadBooks() async {
        isLoading = true
        errorMessage = nil
        
        do {
            books = try await apiService.fetchBooks(
                search: searchText.isEmpty ? nil : searchText,
                authorId: selectedAuthorId,
                genreId: selectedGenreId
            )
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func createBook(_ createBook: CreateBook) async -> Bool {
        do {
            _ = try await apiService.createBook(createBook)
            await loadBooks()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
    
    func updateBook(id: Int, _ updateBook: UpdateBook) async -> Bool {
        do {
            try await apiService.updateBook(id: id, updateBook)
            await loadBooks()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
    
    func deleteBook(id: Int) async -> Bool {
        do {
            try await apiService.deleteBook(id: id)
            await loadBooks()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
