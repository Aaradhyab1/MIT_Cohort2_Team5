// Foundation: Apple's base library of common types and utilities.
import Foundation

// Loading, loaded or failed, for the Progress screens.
enum ProgressLoadState<Value: Hashable>: Hashable {
    case loading
    case loaded(Value)
    case failed(String)

    var value: Value? {
        if case .loaded(let value) = self { return value }
        return nil
    }
}
