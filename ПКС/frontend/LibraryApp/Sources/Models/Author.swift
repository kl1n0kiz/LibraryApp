import Foundation

struct Author: Identifiable, Codable, Hashable {
    var id: Int
    var firstName: String
    var lastName: String
    var birthDate: Date?
    var country: String?
    var booksCount: Int
    
    var fullName: String {
        "\(firstName) \(lastName)"
    }
}

struct CreateAuthor: Codable {
    var firstName: String
    var lastName: String
    var birthDate: Date?
    var country: String?
}

struct UpdateAuthor: Codable {
    var firstName: String
    var lastName: String
    var birthDate: Date?
    var country: String?
}
