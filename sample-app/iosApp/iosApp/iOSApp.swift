import SwiftUI
import Shared

@main
struct IOSApp: App {
    @StateObject private var observer = ItemListObserver(
        viewModel: SampleGraph.shared.itemListViewModel(
            driverFactory: DriverFactory(),
            baseUrl: "https://sample.kmpskills.dev/api"
        )
    )

    var body: some Scene {
        WindowGroup {
            ItemListView(state: observer.state, onRetry: observer.retry)
        }
    }
}
