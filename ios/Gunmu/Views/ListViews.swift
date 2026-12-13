import SwiftUI

// MARK: - 数据

struct TodoItem: Codable, Identifiable {
    var id = UUID()
    var text: String
    var done: Bool = false
}

struct DiaryEntry: Codable, Identifiable {
    var id = UUID()
    var date: Date = Date()
    var text: String
}

final class TodoStore: ObservableObject {
    @Published var items: [TodoItem] = []
    private let key = "gunmu.todo.v1"

    init() { load() }

    func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let saved = try? JSONDecoder().decode([TodoItem].self, from: data) else { return }
        items = saved
    }

    func save() {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func add(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        items.insert(TodoItem(text: trimmed), at: 0)
        save()
    }

    func toggle(_ item: TodoItem) {
        guard let i = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[i].done.toggle()
        save()
    }

    func remove(_ offsets: IndexSet) {
        items.remove(atOffsets: offsets)
        save()
    }
}

final class DiaryStore: ObservableObject {
    @Published var entries: [DiaryEntry] = []
    private let key = "gunmu.diary.v1"

    init() { load() }

    func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let saved = try? JSONDecoder().decode([DiaryEntry].self, from: data) else { return }
        entries = saved
    }

    func save() {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func add(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        entries.insert(DiaryEntry(text: trimmed), at: 0)
        save()
    }

    func remove(_ offsets: IndexSet) {
        entries.remove(atOffsets: offsets)
        save()
    }
}

// MARK: - 待办

struct TodoView: View {
    @StateObject private var store = TodoStore()
    @State private var input = ""

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                TextField(L.t("要做的事…", "What to do…"), text: $input)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color.white.opacity(0.35))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.gunmuPrimary.opacity(0.18), lineWidth: 1)
                    )
                    .onSubmit { submit() }

                Button {
                    submit()
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color.gunmuPrimary))
                }
                .buttonStyle(.plain)
            }

            if store.items.isEmpty {
                Spacer()
                Text(L.t("还没有条目，上面加一条试试", "No items yet — add one above"))
                    .font(.footnote)
                    .foregroundStyle(Color.gunmuSub)
                Spacer()
            } else {
                List {
                    ForEach(store.items) { item in
                        HStack(spacing: 10) {
                            Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(item.done ? Color.gunmuPrimary : Color.gunmuSub)
                            Text(item.text)
                                .strikethrough(item.done)
                                .foregroundStyle(item.done ? Color.gunmuSub : Color.gunmuText)
                            Spacer()
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { store.toggle(item) }
                        .listRowBackground(Color.clear)
                    }
                    .onDelete { store.remove($0) }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }

    private func submit() {
        store.add(input)
        input = ""
        hideKeyboard()
    }
}

// MARK: - 日记

struct DiaryView: View {
    @StateObject private var store = DiaryStore()
    @State private var draft = ""
    @State private var editing = false

    private let fmt: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd HH:mm"
        return f
    }()

    var body: some View {
        VStack(spacing: 12) {
            Button {
                draft = ""
                editing = true
            } label: {
                Label(L.t("写一篇", "New entry"), systemImage: "square.and.pencil")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color.gunmuPrimary)
                    )
            }
            .buttonStyle(.plain)

            if store.entries.isEmpty {
                Spacer()
                Text(L.t("还没有日记", "No entries yet"))
                    .font(.footnote)
                    .foregroundStyle(Color.gunmuSub)
                Spacer()
            } else {
                List {
                    ForEach(store.entries) { entry in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(fmt.string(from: entry.date))
                                .font(.system(size: 11))
                                .foregroundStyle(Color.gunmuSub)
                            Text(entry.text)
                                .font(.system(size: 14))
                                .foregroundStyle(Color.gunmuText)
                                .lineLimit(4)
                        }
                        .padding(.vertical, 4)
                        .listRowBackground(Color.clear)
                    }
                    .onDelete { store.remove($0) }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .sheet(isPresented: $editing) {
            NavigationStack {
                VStack {
                    TextEditor(text: $draft)
                        .font(.system(size: 15))
                        .padding(12)
                        .scrollContentBackground(.hidden)
                        .background(Color.white.opacity(0.35))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .padding(16)
                .navigationTitle(L.t("今天的日记", "Today's entry"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(L.t("取消", "Cancel")) { editing = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button(L.t("保存", "Save")) {
                            store.add(draft)
                            editing = false
                        }
                        .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
            .presentationDetents([.large])
        }
    }
}