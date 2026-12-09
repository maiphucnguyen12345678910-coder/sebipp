import SwiftUI

@main
struct SEBLiteApp: App {
    @StateObject private var store = ConfigStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .onOpenURL { url in
                    store.load(url: url)
                }
        }
    }
}
