import SwiftUI

struct BookEditView: View {
    let book: Book?
    let authors: [Author]
    let genres: [Genre]
    @ObservedObject var viewModel: BooksViewModel
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var title: String = ""
    @State private var selectedAuthorId: Int = 0
    @State private var selectedGenreId: Int = 0
    @State private var publishYear: String = ""
    @State private var isbn: String = ""
    @State private var quantityInStock: String = "1"
    @State private var isSaving = false
    @State private var showingError = false
    @State private var errorMessage = ""
    @State private var showingAddAuthor = false
    @State private var showingAddGenre = false
    @State private var newAuthorFirstName = ""
    @State private var newAuthorLastName = ""
    @State private var newAuthorCountry = ""
    @State private var newGenreName = ""
    @State private var newGenreDescription = ""
    @State private var authorToDelete: Author?
    @State private var genreToDelete: Genre?
    @State private var showDeleteAuthorAlert = false
    @State private var showDeleteGenreAlert = false
    
    private var isEditing: Bool { book != nil }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Информация о книге") {
                    TextField("Название", text: $title)
                    
                    TextField("Год издания", text: $publishYear)
                    
                    TextField("ISBN", text: $isbn)
                    
                    TextField("Количество", text: $quantityInStock)
                }
                
                Section("Автор") {
                    if authors.isEmpty {
                        Text("Нет авторов")
                            .foregroundColor(.secondary)
                    } else {
                        Picker("Автор", selection: $selectedAuthorId) {
                            Text("Выберите автора").tag(0)
                            ForEach(authors) { author in
                                Text(author.fullName).tag(author.id)
                            }
                        }
                    }
                    HStack {
                        Button("+ Добавить автора") {
                            showingAddAuthor = true
                        }
                        Spacer()
                        if selectedAuthorId > 0 {
                            Button("Удалить автора") {
                                if let author = authors.first(where: { $0.id == selectedAuthorId }) {
                                    authorToDelete = author
                                    showDeleteAuthorAlert = true
                                }
                            }
                            .foregroundColor(.red)
                        }
                    }
                }
                
                Section("Жанр") {
                    if genres.isEmpty {
                        Text("Нет жанров")
                            .foregroundColor(.secondary)
                    } else {
                        Picker("Жанр", selection: $selectedGenreId) {
                            Text("Выберите жанр").tag(0)
                            ForEach(genres) { genre in
                                Text(genre.name).tag(genre.id)
                            }
                        }
                    }
                    HStack {
                        Button("+ Добавить жанр") {
                            showingAddGenre = true
                        }
                        Spacer()
                        if selectedGenreId > 0 {
                            Button("Удалить жанр") {
                                if let genre = genres.first(where: { $0.id == selectedGenreId }) {
                                    genreToDelete = genre
                                    showDeleteGenreAlert = true
                                }
                            }
                            .foregroundColor(.red)
                        }
                    }
                }
            }
            .navigationTitle(isEditing ? "Редактирование книги" : "Новая книга")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        saveBook()
                    }
                    .disabled(title.isEmpty || selectedAuthorId == 0 || selectedGenreId == 0 || isSaving)
                }
            }
            .alert("Ошибка", isPresented: $showingError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
            .sheet(isPresented: $showingAddAuthor) {
                NavigationStack {
                    Form {
                        Section("Новый автор") {
                            TextField("Имя", text: $newAuthorFirstName)
                            TextField("Фамилия", text: $newAuthorLastName)
                            TextField("Страна", text: $newAuthorCountry)
                        }
                    }
                    .navigationTitle("Добавить автора")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Отмена") {
                                showingAddAuthor = false
                            }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Добавить") {
                                Task {
                                    let newAuthor = CreateAuthor(
                                        firstName: newAuthorFirstName,
                                        lastName: newAuthorLastName,
                                        birthDate: nil,
                                        country: newAuthorCountry.isEmpty ? nil : newAuthorCountry
                                    )
                                    _ = try? await APIService.shared.createAuthor(newAuthor)
                                    await viewModel.loadData()
                                    showingAddAuthor = false
                                }
                            }
                            .disabled(newAuthorFirstName.isEmpty || newAuthorLastName.isEmpty)
                        }
                    }
                }
            }
            .sheet(isPresented: $showingAddGenre) {
                NavigationStack {
                    Form {
                        Section("Новый жанр") {
                            TextField("Название", text: $newGenreName)
                            TextField("Описание", text: $newGenreDescription)
                        }
                    }
                    .navigationTitle("Добавить жанр")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Отмена") {
                                showingAddGenre = false
                            }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Добавить") {
                                Task {
                                    let newGenre = CreateGenre(
                                        name: newGenreName,
                                        description: newGenreDescription.isEmpty ? nil : newGenreDescription
                                    )
                                    _ = try? await APIService.shared.createGenre(newGenre)
                                    await viewModel.loadData()
                                    showingAddGenre = false
                                }
                            }
                            .disabled(newGenreName.isEmpty)
                        }
                    }
                }
            }
            .alert("Удаление автора", isPresented: $showDeleteAuthorAlert) {
                Button("Отмена", role: .cancel) { }
                Button("Удалить", role: .destructive) {
                    if let author = authorToDelete {
                        Task {
                            _ = try? await APIService.shared.deleteAuthor(id: author.id)
                            await viewModel.loadData()
                            selectedAuthorId = 0
                        }
                    }
                }
            } message: {
                Text("Вы уверены, что хотите удалить автора \"\(authorToDelete?.fullName ?? "")\"? Все его книги также будут удалены.")
            }
            .alert("Удаление жанра", isPresented: $showDeleteGenreAlert) {
                Button("Отмена", role: .cancel) { }
                Button("Удалить", role: .destructive) {
                    if let genre = genreToDelete {
                        Task {
                            _ = try? await APIService.shared.deleteGenre(id: genre.id)
                            await viewModel.loadData()
                            selectedGenreId = 0
                        }
                    }
                }
            } message: {
                Text("Вы уверены, что хотите удалить жанр \"\(genreToDelete?.name ?? "")\"?")
            }
            .onAppear {
                if let book = book {
                    title = book.title
                    selectedAuthorId = book.authorId
                    selectedGenreId = book.genreId
                    publishYear = book.publishYear.map { String($0) } ?? ""
                    isbn = book.isbn ?? ""
                    quantityInStock = String(book.quantityInStock)
                } else if let firstAuthor = authors.first {
                    selectedAuthorId = firstAuthor.id
                } else if let firstGenre = genres.first {
                    selectedGenreId = firstGenre.id
                }
            }
        }
    }
    
    private func saveBook() {
        isSaving = true
        
        let year = Int(publishYear)
        let quantity = Int(quantityInStock) ?? 1
        
        Task {
            var success = false
            
            if let book = book {
                let updateBook = UpdateBook(
                    title: title,
                    authorId: selectedAuthorId,
                    publishYear: year,
                    isbn: isbn.isEmpty ? nil : isbn,
                    genreId: selectedGenreId,
                    quantityInStock: quantity
                )
                success = await viewModel.updateBook(id: book.id, updateBook)
            } else {
                let createBook = CreateBook(
                    title: title,
                    authorId: selectedAuthorId,
                    publishYear: year,
                    isbn: isbn.isEmpty ? nil : isbn,
                    genreId: selectedGenreId,
                    quantityInStock: quantity
                )
                success = await viewModel.createBook(createBook)
            }
            
            isSaving = false
            
            if success {
                dismiss()
            } else {
                errorMessage = viewModel.errorMessage ?? "Неизвестная ошибка"
                showingError = true
            }
        }
    }
}
