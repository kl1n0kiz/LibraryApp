import Foundation

struct Genre: Identifiable, Codable, Hashable {
    var id: Int
    var name: String
    var description: String?
    var booksCount: Int
}

struct CreateGenre: Codable {
    var name: String
    var description: String?
}

struct UpdateGenre: Codable {
    var name: String
    var description: String?
}
