import Foundation
import SwiftUI

@MainActor
final class ConfigStore: ObservableObject {
    @Published var config: SEBConfig?
    @Published var errorMessage: String?
    @Published var lastFileName: String?

    func load(url: URL) {
        let didAccess = url.startAccessingSecurityScopedResource()
        defer {
            if didAccess { url.stopAccessingSecurityScopedResource() }
        }

        do {
            let data = try Data(contentsOf: url)
            config = try SEBConfig.parse(data: data)
            lastFileName = url.lastPathComponent
            errorMessage = nil
        } catch {
            config = nil
            lastFileName = nil
            errorMessage = error.localizedDescription
        }
    }

    func startManual(_ rawURL: String) {
        let trimmed = rawURL.trimmingCharacters(in: .whitespacesAndNewlines)

        guard let url = URL(string: trimmed),
              let scheme = url.scheme?.lowercased(),
              ["http", "https"].contains(scheme),
              url.host != nil else {
            errorMessage = "URL phải bắt đầu bằng http:// hoặc https://"
            return
        }

        config = SEBConfig(
            startURL: url,
            quitURL: nil,
            filterEnabled: false,
            rules: []
        )
        lastFileName = nil
        errorMessage = nil
    }

    func closeConfig() {
        config = nil
        lastFileName = nil
        errorMessage = nil
    }
}
