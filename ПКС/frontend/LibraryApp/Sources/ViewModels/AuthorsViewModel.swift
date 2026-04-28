import Foundation
import SwiftUI

@MainActor
class AuthorsViewModel: ObservableObject {
    @Published var authors: [Author] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let apiService = APIService.shared
    
    func loadAuthors() async {
        isLoading = true
        errorMessage = nil
        
        do {
            authors = try await apiService.fetchAuthors()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func createAuthor(_ createAuthor: CreateAuthor) async -> Bool {
        do {
            _ = try await apiService.createAuthor(createAuthor)
            await loadAuthors()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
    
    func updateAuthor(id: Int, _ updateAuthor: UpdateAuthor) async -> Bool {
        do {
            try await apiService.updateAuthor(id: id, updateAuthor)
            await loadAuthors()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
    
    func deleteAuthor(id: Int) async -> Bool {
        do {
            try await apiService.deleteAuthor(id: id)
            await loadAuthors()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
