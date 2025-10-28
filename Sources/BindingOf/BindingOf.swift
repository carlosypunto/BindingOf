import SwiftUI

@freestanding(expression)
public macro bindingOf<T>(_ value: T) -> Binding<T> = #externalMacro(module: "BindingOfMacros", type: "BindingOfMacro")
