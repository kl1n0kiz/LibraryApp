import SwiftUI

struct BooksListView: View {
    @ObservedObject var viewModel: BooksViewModel
    @State private var showingAddBook = false
    @State private var showingAuthors = false
    @State private var showingGenres = false
    @State private var bookToDelete: Book?
    @State private var bookToEdit: Book?
    @State private var showDeleteAlert = false
    
    var body: some View {
        VStack(spacing: 0) {
            filterBar
            
            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let errorMessage = viewModel.errorMessage {
                errorView(message: errorMessage)
            } else {
                booksList
            }
        }
        .navigationDestination(for: Int.self) { bookId in
            if let book = viewModel.books.first(where: { $0.id == bookId }) {
                BookEditView(
                    book: book,
                    authors: viewModel.authors,
                    genres: viewModel.genres,
                    viewModel: viewModel
                )
            }
        }
        .navigationDestination(for: String.self) { destination in
            if destination == "authors" {
                AuthorsView()
            } else if destination == "genres" {
                GenresView()
            }
        }
        .sheet(isPresented: $showingAddBook) {
            BookEditView(
                book: nil,
                authors: viewModel.authors,
                genres: viewModel.genres,
                viewModel: viewModel
            )
        }
        .sheet(item: $bookToEdit) { book in
            BookEditView(
                book: book,
                authors: viewModel.authors,
                genres: viewModel.genres,
                viewModel: viewModel
            )
        }
        .sheet(isPresented: $showingAuthors) {
            AuthorsView()
        }
        .sheet(isPresented: $showingGenres) {
            GenresView()
        }
        .alert("Удаление книги", isPresented: $showDeleteAlert) {
            Button("Отмена", role: .cancel) { }
            Button("Удалить", role: .destructive) {
                if let book = bookToDelete {
                    Task {
                        _ = await viewModel.deleteBook(id: book.id)
                    }
                }
            }
        } message: {
            Text("Вы уверены, что хотите удалить книгу \"\(bookToDelete?.title ?? "")\"?")
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button {
                        showingAuthors = true
                    } label: {
                        Label("Авторы", systemImage: "person.2")
                    }
                    
                    Button {
                        showingGenres = true
                    } label: {
                        Label("Жанры", systemImage: "books.vertical")
                    }
                    
                    Button {
                        showingAddBook = true
                    } label: {
                        Label("Добавить книгу", systemImage: "plus")
                    }
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
    }
    
    private var filterBar: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Поиск по названию", text: $viewModel.searchText)
                    .textFieldStyle(.plain)
                    .onSubmit {
                        Task {
                            await viewModel.loadBooks()
                        }
                    }
                
                if !viewModel.searchText.isEmpty {
                    Button {
                        viewModel.searchText = ""
                        Task {
                            await viewModel.loadBooks()
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(8)
            .background(Color(nsColor: .controlBackgroundColor))
            .cornerRadius(8)
            
            HStack {
                Picker("Автор", selection: $viewModel.selectedAuthorId) {
                    Text("Все авторы").tag(nil as Int?)
                    ForEach(viewModel.authors) { author in
                        Text(author.fullName).tag(author.id as Int?)
                    }
                }
                .pickerStyle(.menu)
                
                Picker("Жанр", selection: $viewModel.selectedGenreId) {
                    Text("Все жанры").tag(nil as Int?)
                    ForEach(viewModel.genres) { genre in
                        Text(genre.name).tag(genre.id as Int?)
                    }
                }
                .pickerStyle(.menu)
                
                Button("Фильтр") {
                    Task {
                        await viewModel.loadBooks()
                    }
                }
            }
            
            HStack {
                Text("Всего книг в наличии: \(viewModel.totalBooksInStock)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
            }
        }
        .padding()
    }
    
    private var booksList: some View {
        List {
            ForEach(viewModel.books) { book in
                HStack {
                    BookRowView(book: book)
                    Spacer()
                    Button("Ред.") {
                        bookToEdit = book
                    }
                    .buttonStyle(.borderless)
                    Button("X") {
                        bookToDelete = book
                        showDeleteAlert = true
                    }
                    .buttonStyle(.borderless)
                    .foregroundColor(.red)
                }
                .onTapGesture {
                    bookToEdit = book
                }
            }
        }
        .listStyle(.plain)
        .refreshable {
            await viewModel.loadData()
        }
    }
    
    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundColor(.orange)
            Text(message)
                .multilineTextAlignment(.center)
            Button("Повторить") {
                Task {
                    await viewModel.loadData()
                }
            }
        }
        .padding()
    }
}

struct BookRowView: View {
    let book: Book
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(book.title)
                .font(.headline)
            
            HStack {
                Text(book.authorName)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text(book.genreName)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(4)
            }
            
            HStack {
                if let year = book.publishYear {
                    Text("\(year)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                if let isbn = book.isbn, !isbn.isEmpty {
                    Text("ISBN: \(isbn)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Text("В наличии: \(book.quantityInStock)")
                    .font(.caption)
                    .foregroundColor(book.quantityInStock > 0 ? .green : .red)
            }
        }
        .padding(.vertical, 4)
    }
}
