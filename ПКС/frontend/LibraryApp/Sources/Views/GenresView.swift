import SwiftUI

struct GenresView: View {
    @StateObject private var viewModel = GenresViewModel()
    @State private var showingAddGenre = false
    @State private var selectedGenre: Genre?
    @State private var genreToDelete: Genre?
    @State private var showDeleteAlert = false
    
    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let errorMessage = viewModel.errorMessage {
                errorView(message: errorMessage)
            } else {
                genresList
            }
        }
        .navigationTitle("Жанры")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    selectedGenre = nil
                    showingAddGenre = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddGenre) {
            GenreEditView(genre: selectedGenre, viewModel: viewModel)
        }
        .alert("Удаление жанра", isPresented: $showDeleteAlert) {
            Button("Отмена", role: .cancel) { }
            Button("Удалить", role: .destructive) {
                if let genre = genreToDelete {
                    Task {
                        _ = await viewModel.deleteGenre(id: genre.id)
                    }
                }
            }
        } message: {
            Text("Вы уверены, что хотите удалить жанр \"\(genreToDelete?.name ?? "")\"?")
        }
        .task {
            await viewModel.loadGenres()
        }
    }
    
    private var genresList: some View {
        List {
            ForEach(viewModel.genres) { genre in
                HStack {
                    VStack(alignment: .leading) {
                        Text(genre.name)
                            .font(.headline)
                        
                        if let description = genre.description, !description.isEmpty {
                            Text(description)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text("\(genre.booksCount)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                        Text("книг")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedGenre = genre
                    showingAddGenre = true
                }
            }
            .onDelete { indexSet in
                for index in indexSet {
                    genreToDelete = viewModel.genres[index]
                    showDeleteAlert = true
                }
            }
        }
        .listStyle(.plain)
        .refreshable {
            await viewModel.loadGenres()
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
                    await viewModel.loadGenres()
                }
            }
        }
        .padding()
    }
}

struct GenreEditView: View {
    let genre: Genre?
    @ObservedObject var viewModel: GenresViewModel
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String = ""
    @State private var description: String = ""
    @State private var isSaving = false
    @State private var showingError = false
    @State private var errorMessage = ""
    
    private var isEditing: Bool { genre != nil }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Информация о жанре") {
                    TextField("Название", text: $name)
                    TextField("Описание", text: $description)
                }
            }
            .navigationTitle(isEditing ? "Редактирование жанра" : "Новый жанр")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        saveGenre()
                    }
                    .disabled(name.isEmpty || isSaving)
                }
            }
            .alert("Ошибка", isPresented: $showingError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
            .onAppear {
                if let genre = genre {
                    name = genre.name
                    description = genre.description ?? ""
                }
            }
        }
    }
    
    private func saveGenre() {
        isSaving = true
        
        Task {
            var success = false
            
            if let genre = genre {
                let updateGenre = UpdateGenre(
                    name: name,
                    description: description.isEmpty ? nil : description
                )
                success = await viewModel.updateGenre(id: genre.id, updateGenre)
            } else {
                let createGenre = CreateGenre(
                    name: name,
                    description: description.isEmpty ? nil : description
                )
                success = await viewModel.createGenre(createGenre)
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
