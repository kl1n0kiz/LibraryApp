import Foundation
import SwiftUI

@MainActor
class GenresViewModel: ObservableObject {
    @Published var genres: [Genre] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let apiService = APIService.shared
    
    func loadGenres() async {
        isLoading = true
        errorMessage = nil
        
        do {
            genres = try await apiService.fetchGenres()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func createGenre(_ createGenre: CreateGenre) async -> Bool {
        do {
            _ = try await apiService.createGenre(createGenre)
            await loadGenres()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
    
    func updateGenre(id: Int, _ updateGenre: UpdateGenre) async -> Bool {
        do {
            try await apiService.updateGenre(id: id, updateGenre)
            await loadGenres()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
    
    func deleteGenre(id: Int) async -> Bool {
        do {
            try await apiService.deleteGenre(id: id)
            await loadGenres()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
