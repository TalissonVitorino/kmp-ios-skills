import XCTest
import SwiftUI
import ViewInspector
import Shared
@testable import iosApp

final class ItemListViewTests: XCTestCase {
    private let items = [
        Item(id: "1", title: "Buy milk", done: false),
        Item(id: "2", title: "Walk dog", done: true),
    ]

    func testLoadingStateShowsLoadingIndicator() throws {
        let view = ItemListView(state: ItemListState(items: [], isLoading: true, error: nil), onRetry: {})

        XCTAssertNoThrow(try view.inspect().find(viewWithAccessibilityLabel: "Loading items"))
    }

    func testErrorStateShowsMessageAndRetryInvokesCallback() throws {
        var retries = 0
        let view = ItemListView(
            state: ItemListState(items: [], isLoading: false, error: "No connection"),
            onRetry: { retries += 1 }
        )

        XCTAssertNoThrow(try view.inspect().find(text: "No connection"))
        try view.inspect().find(button: "Retry").tap()
        XCTAssertEqual(retries, 1)
    }

    func testSuccessStateExposesPairedAccessibilityLabelPerItem() throws {
        let view = ItemListView(state: ItemListState(items: items, isLoading: false, error: nil), onRetry: {})

        XCTAssertNoThrow(try view.inspect().find(viewWithAccessibilityLabel: "Buy milk, not done"))
        XCTAssertNoThrow(try view.inspect().find(viewWithAccessibilityLabel: "Walk dog, done"))
    }
}
