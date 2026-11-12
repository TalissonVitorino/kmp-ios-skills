import SwiftUI
import Shared

/// Accessibility labels. The text is mirrored 1:1 by the Compose contentDescription values in
/// androidApp/.../ItemListScreen.kt; keep the two files in sync.
enum ItemLabel {
    static let loading = "Loading items"
    static let retry = "Retry"

    static func item(_ item: Item) -> String {
        "\(item.title), \(item.done ? "done" : "not done")"
    }
}

/// Stateless list screen: renders loading / error / success from the shared `ItemListState`.
struct ItemListView: View {
    let state: ItemListState
    let onRetry: () -> Void

    var body: some View {
        Group {
            if state.isLoading {
                ProgressView()
                    .tint(AppColor.primary)
                    .accessibilityLabel(ItemLabel.loading)
            } else if let error = state.error {
                VStack(spacing: 12) {
                    Text(error).foregroundColor(AppColor.error)
                    Button(ItemLabel.retry, action: onRetry)
                }
            } else {
                List(state.items, id: \.id) { item in
                    ItemRow(item: item)
                }
                .listStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColor.background)
    }
}

private struct ItemRow: View {
    let item: Item

    var body: some View {
        HStack {
            Text(item.title).foregroundColor(AppColor.onBackground)
            Spacer()
            Text(item.done ? "✓" : "").foregroundColor(AppColor.done)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ItemLabel.item(item))
    }
}
