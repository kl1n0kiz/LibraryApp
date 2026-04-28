import SwiftUI

struct AuthorsView: View {
    @StateObject private var viewModel = AuthorsViewModel()
    @State private var showingAddAuthor = false
    @State private var selectedAuthor: Author?
    @State private var authorToDelete: Author?
    @State private var showDeleteAlert = false
    
    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let errorMessage = viewModel.errorMessage {
                errorView(message: errorMessage)
            } else {
                authorsList
            }
        }
        .navigationTitle("Авторы")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    selectedAuthor = nil
                    showingAddAuthor = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddAuthor) {
            AuthorEditView(author: selectedAuthor, viewModel: viewModel)
        }
        .alert("Удаление автора", isPresented: $showDeleteAlert) {
            Button("Отмена", role: .cancel) { }
            Button("Удалить", role: .destructive) {
                if let author = authorToDelete {
                    Task {
                        _ = await viewModel.deleteAuthor(id: author.id)
                    }
                }
            }
        } message: {
            Text("Вы уверены, что хотите удалить автора \"\(authorToDelete?.fullName ?? "")\"?")
        }
        .task {
            await viewModel.loadAuthors()
        }
    }
    
    private var authorsList: some View {
        List {
            ForEach(viewModel.authors) { author in
                HStack {
                    VStack(alignment: .leading) {
                        Text(author.fullName)
                            .font(.headline)
                        
                        if let country = author.country, !country.isEmpty {
                            Text(country)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        if let birthDate = author.birthDate {
                            Text("Родился: \(birthDate, style: .date)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text("\(author.booksCount)")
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
                    selectedAuthor = author
                    showingAddAuthor = true
                }
            }
            .onDelete { indexSet in
                for index in indexSet {
                    authorToDelete = viewModel.authors[index]
                    showDeleteAlert = true
                }
            }
        }
        .listStyle(.plain)
        .refreshable {
            await viewModel.loadAuthors()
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
                    await viewModel.loadAuthors()
                }
            }
        }
        .padding()
    }
}

struct AuthorEditView: View {
    let author: Author?
    @ObservedObject var viewModel: AuthorsViewModel
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var firstName: String = ""
    @State private var lastName: String = ""
    @State private var country: String = ""
    @State private var birthDate: Date = Date()
    @State private var hasBirthDate = false
    @State private var isSaving = false
    @State private var showingError = false
    @State private var errorMessage = ""
    
    private var isEditing: Bool { author != nil }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Информация об авторе") {
                    TextField("Имя", text: $firstName)
                    TextField("Фамилия", text: $lastName)
                    TextField("Страна", text: $country)
                }
                
                Section("Дата рождения") {
                    Toggle("Указать дату рождения", isOn: $hasBirthDate)
                    if hasBirthDate {
                        DatePicker("Дата рождения", selection: $birthDate, displayedComponents: .date)
                    }
                }
            }
            .navigationTitle(isEditing ? "Редактирование автора" : "Новый автор")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        saveAuthor()
                    }
                    .disabled(firstName.isEmpty || lastName.isEmpty || isSaving)
                }
            }
            .alert("Ошибка", isPresented: $showingError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
            .onAppear {
                if let author = author {
                    firstName = author.firstName
                    lastName = author.lastName
                    country = author.country ?? ""
                    if let bd = author.birthDate {
                        hasBirthDate = true
                        birthDate = bd
                    }
                }
            }
        }
    }
    
    private func saveAuthor() {
        isSaving = true
        
        Task {
            var success = false
            
            if let author = author {
                let updateAuthor = UpdateAuthor(
                    firstName: firstName,
                    lastName: lastName,
                    birthDate: hasBirthDate ? birthDate : nil,
                    country: country.isEmpty ? nil : country
                )
                success = await viewModel.updateAuthor(id: author.id, updateAuthor)
            } else {
                let createAuthor = CreateAuthor(
                    firstName: firstName,
                    lastName: lastName,
                    birthDate: hasBirthDate ? birthDate : nil,
                    country: country.isEmpty ? nil : country
                )
                success = await viewModel.createAuthor(createAuthor)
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
