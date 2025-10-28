import XCTest
import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import SwiftDiagnostics
@testable import BindingOfMacros

final class BindingOfMacroTests: XCTestCase {
    private let macros: [String: Macro.Type] = [
        "bindingOf": BindingOfMacro.self
    ]

    func testIdentifierSuccess() {
        let source = """
        #bindingOf(value)
        """
        let expectedExpansion = """
        Binding(
            get: {
                value
            },
            set: { newValue in
                value = newValue
            }
        )
        """
        assertMacroExpansion(
            source,
            expandedSource: expectedExpansion,
            diagnostics: [],
            macros: macros
        )
    }

    func testMemberAccessSuccess() {
        let source = """
        #bindingOf(model.title)
        """
        let expectedExpansion = """
        Binding(
            get: {
                model.title
            },
            set: { newValue in
                model.title = newValue
            }
        )
        """
        assertMacroExpansion(
            source,
            expandedSource: expectedExpansion,
            diagnostics: [],
            macros: macros
        )
    }

    func testSubscriptSuccess() {
        let source = """
            #bindingOf(items[index])
            """
        let expectedExpansion = """
            Binding(
                get: {
                    items[index]
                },
                set: { newValue in
                    items[index] = newValue
                }
            )
            """
        assertMacroExpansion(
            source,
            expandedSource: expectedExpansion,
            diagnostics: [],
            macros: macros
        )
    }

    func testSelfMemberAccessSuccess() {
        let source = """
        #bindingOf(self.value)
        """
        let expectedExpansion = """
        Binding(
            get: {
                self.value
            },
            set: { newValue in
                self.value = newValue
            }
        )
        """
        assertMacroExpansion(source, expandedSource: expectedExpansion, diagnostics: [], macros: macros)
    }

    func testInvalidArgumentCount() {
        let source = """
            #bindingOf()
            """
        assertMacroExpansion(
            source,
            expandedSource: source,
            diagnostics: [
                DiagnosticSpec(
                    id: .thrownErrorDiagnostic,
                    message: BindingOfMacroError.requireAnArgument.description,
                    line: 1,
                    column: 1
                )
            ],
            macros: macros
        )
    }

    func testMemberAccessWithoutBase() {
        let source = """
            #bindingOf(.count)
            """
        assertMacroExpansion(
            source,
            expandedSource: source,
            diagnostics: [
                DiagnosticSpec(
                    id: .thrownErrorDiagnostic,
                    message: BindingOfMacroError.withoutBase.description,
                    line: 1,
                    column: 1
                )
            ],
            macros: macros
        )
    }

    func testFunctionNotAssignable() {
        let source = """
            #bindingOf(nil)
            """
        assertMacroExpansion(
            source,
            expandedSource: source,
            diagnostics: [
                DiagnosticSpec(
                    id: .thrownErrorDiagnostic,
                    message: BindingOfMacroError.notAssignable.description,
                    line: 1,
                    column: 1
                )
            ],
            macros: macros
        )
    }

    func testFunctionCallUnsupported() {
        let source = """
            func makeValue() -> Int { 0 }
            #bindingOf(makeValue())
            """
        assertMacroExpansion(
            source,
            expandedSource: source,
            diagnostics: [
                DiagnosticSpec(
                    id: .thrownErrorDiagnostic,
                    message: BindingOfMacroError.callExpression.description,
                    line: 2,
                    column: 1
                )
            ],
            macros: macros
        )
    }

    func testLiteralUnsupported() {
        let source = """
            #bindingOf(42)
            """
        assertMacroExpansion(
            source,
            expandedSource: source,
            diagnostics: [
                DiagnosticSpec(
                    id: .thrownErrorDiagnostic,
                    message: BindingOfMacroError.literal.description,
                    line: 1,
                    column: 1
                )
            ],
            macros: macros
        )
    }

    func testTupleUnsupported() {
        let source = """
            let a = 1
            let b = 2
            #bindingOf((a, b))
            """
        assertMacroExpansion(
            source,
            expandedSource: source,
            diagnostics: [
                DiagnosticSpec(
                    id: .thrownErrorDiagnostic,
                    message: BindingOfMacroError.tuple.description,
                    line: 3,
                    column: 1
                )
            ],
            macros: macros
        )
    }

    func testDollarValueRejected() {
        let source = """
        #bindingOf($value)
        """
        assertMacroExpansion(
            source,
            expandedSource: source,
            diagnostics: [
                DiagnosticSpec(
                    id: .thrownErrorDiagnostic,
                    message: BindingOfMacroError.hasDollarBinding.description,
                    line: 1,
                    column: 1

                )
            ],
            macros: macros
        )
    }
}

private extension MessageID {
    static let thrownErrorDiagnostic: MessageID = .init(domain: "SwiftSyntaxMacros", id: "ThrownErrorDiagnostic")
}
