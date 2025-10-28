#if canImport(SwiftUI)

import SwiftUI
import BindingOf

final class ViewModel: ObservableObject {
    var title = "Sample Book Title"
    var isAvailable = true
}

var viewModel = ViewModel()
let ss = #bindingOf(viewModel.title)

#endif
