import SwiftUI

struct HomeView: View {
    @State private var query = ""

    private let cols = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var filtered: [Tool] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if q.isEmpty { return Registry.all }
        return Registry.all.filter {
            $0.name.lowercased().contains(q)
                || $0.id.lowercased().contains(q)
                || $0.nameZh.contains(q)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                searchBox
                HStack {
                    SectionTitle(text: query.isEmpty ? L.t("常用", "All tools") : L.t("搜索结果", "Results"))
                    Spacer()
                    Text("\(filtered.count) / \(Registry.all.count)")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.gunmuSub)
                }
                .padding(.top, 2)

                LazyVGrid(columns: cols, spacing: 12) {
                    ForEach(filtered) { tool in
                        NavigationLink {
                            ToolDetailView(tool: tool)
                        } label: {
                            ToolCard(tool: tool)
                        }
                        .buttonStyle(.plain)
                    }
                }

                if filtered.isEmpty {
                    Text(L.t("没找到，换个关键词试试", "Nothing found — try another keyword"))
                        .font(.footnote)
                        .foregroundStyle(Color.gunmuSub)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 40)
                }

                Text(L.t("纯本地处理 · 无账号 · 无网络请求", "On-device only · no account · no network"))
                    .font(.system(size: 11))
                    .foregroundStyle(Color.gunmuSub)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 18)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
        .background(GunmuBackground())
        .navigationTitle(L.t("Wave 工具箱", "Wave"))
        .navigationBarTitleDisplayMode(.large)
    }

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(Color.gunmuPrimary.opacity(0.14))
                Image(systemName: "leaf.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(Color.gunmuPrimary)
            }
            .frame(width: 50, height: 50)

            VStack(alignment: .leading, spacing: 3) {
                Text(L.t("常用的小工具，都在这里", "All the little tools you need"))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.gunmuText)
                Text("iOS · \(Registry.version)")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.gunmuSub)
            }
            Spacer()
        }
        .padding(.top, 4)
    }

    private var searchBox: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color.gunmuSub)
            TextField(L.t("搜索工具名称…", "Search tools…"), text: $query)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .foregroundStyle(Color.gunmuText)
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.gunmuSub)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .gunmuGlass(corner: 16)
    }
}

struct ToolCard: View {
    let tool: Tool

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle().fill(Color.gunmuPrimary.opacity(0.12))
                Image(systemName: tool.icon)
                    .font(.system(size: 19, weight: .regular))
                    .foregroundStyle(Color.gunmuPrimary)
            }
            .frame(width: 42, height: 42)

            Text(tool.name)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.gunmuText)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
                .frame(height: 34, alignment: .top)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .gunmuGlass(corner: 20)
    }
}