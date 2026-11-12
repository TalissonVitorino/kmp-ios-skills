import Foundation
import Shared

/// Bridges the shared view model's `StateFlow<ItemListState>` into SwiftUI.
@MainActor
final class ItemListObserver: ObservableObject {
    @Published private(set) var state: ItemListState
    private let viewModel: ItemListViewModel
    private var collection: Task<Void, Never>?

    init(viewModel: ItemListViewModel) {
        self.viewModel = viewModel
        // Seed with the current value; the collector below takes over from here.
        // swiftlint:disable:next force_cast
        state = viewModel.state.value as! ItemListState
        let collector = StateCollector { [weak self] newState in
            Task { @MainActor in self?.state = newState }
        }
        collection = Task { try? await viewModel.state.collect(collector: collector) }
    }

    func retry() { viewModel.retry() }

    deinit {
        collection?.cancel()
        viewModel.clear()
    }
}

private final class StateCollector: Kotlinx_coroutines_coreFlowCollector {
    private let onState: (ItemListState) -> Void

    init(onState: @escaping (ItemListState) -> Void) { self.onState = onState }

    func emit(value: Any?, completionHandler: @escaping ((any Error)?) -> Void) {
        if let state = value as? ItemListState { onState(state) }
        completionHandler(nil)
    }
}
