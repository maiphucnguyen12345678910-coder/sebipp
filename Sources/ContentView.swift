import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: ConfigStore

    @State private var showPicker = false
    @State private var showHelp = false
    @State private var manualURL = ""
    @State private var blockedURL: URL?
    @State private var reloadToken = 0

    var body: some View {
        NavigationStack {
            Group {
                if let config = store.config {
                    browser(config)
                } else {
                    startScreen
                }
            }
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showHelp = true
                    } label: {
                        Image(systemName: "questionmark.circle")
                    }
                }

                if store.config != nil {
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        Button {
                            reloadToken += 1
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }

                        Button("Kết thúc") {
                            store.closeConfig()
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showPicker) {
            DocumentPicker { url in
                store.load(url: url)
            }
        }
        .sheet(isPresented: $showHelp) {
            HelpView()
        }
        .alert("Chặn truy cập", isPresented: blockedBinding) {
            Button("OK", role: .cancel) { blockedURL = nil }
        } message: {
            Text("URL nằm ngoài phạm vi cho phép:\n\(blockedURL?.absoluteString ?? "")")
        }
        .alert("Không mở được", isPresented: errorBinding) {
            Button("OK", role: .cancel) { store.errorMessage = nil }
        } message: {
            Text(store.errorMessage ?? "")
        }
    }

    private var navigationTitle: String {
        if store.config != nil {
            return store.lastFileName ?? "Kỳ thi"
        }
        return "SEB Lite"
    }

    private var blockedBinding: Binding<Bool> {
        Binding(
            get: { blockedURL != nil },
            set: { newValue in if !newValue { blockedURL = nil } }
        )
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { store.errorMessage != nil },
            set: { newValue in if !newValue { store.errorMessage = nil } }
        )
    }

    private var startScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("SEB Lite")
                        .font(.largeTitle.bold())
                    Text("Trình duyệt thi tối giản cho iPhone và iPad, đọc cấu hình .seb và chỉ cho phép các URL được khai báo.")
                        .foregroundStyle(.secondary)
                }

                Button {
                    showPicker = true
                } label: {
                    Label("Chọn tệp .seb", systemImage: "doc.badge.plus")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                Divider()

                VStack(alignment: .leading, spacing: 10) {
                    Text("Hoặc mở nhanh một URL")
                        .font(.headline)

                    TextField("https://example.com", text: $manualURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                        .textFieldStyle(.roundedBorder)

                    Button("Mở URL") {
                        store.startManual(manualURL)
                    }
                    .buttonStyle(.bordered)
                }

                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    Label("Chế độ thi", systemImage: "lock.shield")
                        .font(.headline)
                    Text("iOS không cho app tự khoá máy. Để khoá thiết bị, hãy bật Guided Access trong Cài đặt > Trợ năng > Guided Access, sau đó nhấn ba lần nút bên hông khi đang thi.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(24)
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }

    private func browser(_ config: SEBConfig) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                Image(systemName: config.filterEnabled ? "lock.shield.fill" : "globe")
                Text(config.filterEnabled ? "Đang lọc URL theo cấu hình" : "Không lọc URL")
                Spacer()
                Text(config.startURL.host ?? "")
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(uiColor: .secondarySystemBackground))

            WebView(
                url: config.startURL,
                isAllowed: config.isAllowed,
                reloadToken: reloadToken
            ) { url in
                blockedURL = url
            }
        }
    }
}

private struct HelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Cách dùng")
                        .font(.headline)

                    Text("1. Tạo tệp cấu hình .seb bằng SEB Config Tool hoặc do trường cung cấp.\n2. Chuyển tệp vào iPhone (AirDrop, Files, iCloud Drive).\n3. Mở SEB Lite và chọn tệp .seb.\n4. Bài thi mở trong trình duyệt, chỉ các URL được cho phép mới truy cập được.")

                    Text("Khoá thiết bị khi thi")
                        .font(.headline)

                    Text("Bật Cài đặt > Trợ năng > Guided Access. Khi vào bài thi, nhấn ba lần nút bên hông (hoặc nút Home) và bật Guided Access. Thoát bằng cách nhấn ba lần và nhập mật khẩu.")

                    Text("Giới hạn của bản này")
                        .font(.headline)

                    Text("• Không dùng được Assessment Mode (ASAM) vì cần entitlement do Apple cấp.\n• Không chặn được chuyển app, chụp màn hình hay bàn phím hệ thống.\n• Chưa hỗ trợ tệp .seb nén gzip hoặc mã hoá.\n• Đây là bản cá nhân, không phải SEB chính thức.")

                    Spacer(minLength: 0)
                }
                .padding(20)
            }
            .navigationTitle("Trợ giúp")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Đóng") { dismiss() }
                }
            }
        }
    }
}
