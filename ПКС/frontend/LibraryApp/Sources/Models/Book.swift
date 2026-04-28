import Foundation

struct Book: Identifiable, Codable, Hashable {
    var id: Int
    var title: String
    var authorId: Int
    var authorName: String
    var publishYear: Int?
    var isbn: String?
    var genreId: Int
    var genreName: String
    var quantityInStock: Int
    
    enum CodingKeys: String, CodingKey {
        case id, title
        case authorId = "authorId"
        case authorName = "authorName"
        case publishYear = "publishYear"
        case isbn = "ISBN"
        case genreId = "genreId"
        case genreName = "genreName"
        case quantityInStock = "quantityInStock"
    }
}

struct CreateBook: Codable {
    var title: String
    var authorId: Int
    var publishYear: Int?
    var isbn: String?
    var genreId: Int
    var quantityInStock: Int
    
    enum CodingKeys: String, CodingKey {
        case title
        case authorId = "authorId"
        case publishYear = "publishYear"
        case isbn = "ISBN"
        case genreId = "genreId"
        case quantityInStock = "quantityInStock"
    }
}

struct UpdateBook: Codable {
    var title: String
    var authorId: Int
    var publishYear: Int?
    var isbn: String?
    var genreId: Int
    var quantityInStock: Int
    
    enum CodingKeys: String, CodingKey {
        case title
        case authorId = "authorId"
        case publishYear = "publishYear"
        case isbn = "ISBN"
        case genreId = "genreId"
        case quantityInStock = "quantityInStock"
    }
}
