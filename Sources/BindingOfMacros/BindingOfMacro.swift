import SwiftSyntax
import SwiftSyntaxMacros

public struct BindingOfMacro: ExpressionMacro {
    public static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) throws(BindingOfMacroError) -> ExprSyntax {
        guard node.arguments.count == 1, let argument = node.arguments.first?.expression else {
            throw BindingOfMacroError.requireAnArgument
        }

        try checkAssignability(for: argument)

        if let member = argument.as(MemberAccessExprSyntax.self), member.base == nil {
            throw .withoutBase
        }

        if isDollarBinding(argument) {
            throw .hasDollarBinding
        }

        return ExprSyntax("""
            Binding(
                get: {
                    \(argument)
                },
                set: { newValue in
                    \(argument) = newValue
                }
            )
            """)
    }

    // MARK: - Assingability error

    private static func checkAssignability(for expr: ExprSyntax) throws(BindingOfMacroError) {
        if expr.is(DeclReferenceExprSyntax.self) || expr.is(MemberAccessExprSyntax.self) || expr.is(SubscriptCallExprSyntax.self) {
            return
        }

        if expr.is(FunctionCallExprSyntax.self) {
            throw .callExpression
        }

        if expr.is(TupleExprSyntax.self) {
            throw .tuple
        }

        if expr.is(IntegerLiteralExprSyntax.self)
            || expr.is(StringLiteralExprSyntax.self)
            || expr.is(BooleanLiteralExprSyntax.self)
            || expr.is(FloatLiteralExprSyntax.self) {
            throw .literal
        }

        throw .notAssignable
    }

    private static func isDollarBinding(_ expr: ExprSyntax) -> Bool {
        if let ident = expr.as(DeclReferenceExprSyntax.self) {
            return ident.baseName.text.hasPrefix("$")
        }
        if let member = expr.as(MemberAccessExprSyntax.self) {
            if let base = member.base, startsWithDollar(base) { return true }
        }
        if let sub = expr.as(SubscriptCallExprSyntax.self) {
            if startsWithDollar(sub.calledExpression) { return true }
        }
        return false
    }

    private static func startsWithDollar(_ expr: ExprSyntax) -> Bool {
        if let ident = expr.as(DeclReferenceExprSyntax.self) {
            return ident.baseName.text.hasPrefix("$")
        }
        if let member = expr.as(MemberAccessExprSyntax.self) {
            if let base = member.base {
                return startsWithDollar(base)
            } else {
                return false
            }
        }
        if let sub = expr.as(SubscriptCallExprSyntax.self) {
            return startsWithDollar(sub.calledExpression)
        }
        return false
    }
}

public enum BindingOfMacroError: Error, CustomStringConvertible {
    case requireAnArgument
    case withoutBase
    case notAssignable
    case callExpression
    case literal
    case tuple
    case hasDollarBinding

    public var description: String {
        switch self {
        case .requireAnArgument: "#bindingOf macro requires an argument"
        case .withoutBase: "Member access without base"
        case .notAssignable: "The expression is not assignable. Pass a variable, property, or subscript."
        case .callExpression: "You cannot pass a function call. Pass a variable or property instead."
        case .literal: "You cannot pass a literal. Pass a variable or property."
        case .tuple: "You cannot pass a tuple as an expression. Use individual variables or properties."
        case .hasDollarBinding: "Do not pass a Binding ($value). Pass the base variable: #bindingOf(value)."
        }
    }
}
