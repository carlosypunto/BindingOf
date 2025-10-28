import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct BindingOfPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        BindingOfMacro.self,
    ]
}
