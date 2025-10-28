// swift-tools-version: 6.1

import PackageDescription
import CompilerPluginSupport

let package = Package(
    name: "BindingOf",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6), .macCatalyst(.v13)],
    products: [
        .library(
            name: "BindingOf",
            targets: ["BindingOf"]
        ),
        .executable(
            name: "BindingOfClient",
            targets: ["BindingOfClient"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-syntax.git", from: "600.0.0-latest"),
    ],
    targets: [
        .macro(
            name: "BindingOfMacros",
            dependencies: [
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax")
            ]
        ),
        .target(name: "BindingOf", dependencies: ["BindingOfMacros"]),
        .executableTarget(name: "BindingOfClient", dependencies: ["BindingOf"]),
        .testTarget(
            name: "BindingOfTests",
            dependencies: [
                "BindingOfMacros",
                .product(name: "SwiftSyntaxMacrosTestSupport", package: "swift-syntax"),
            ]
        ),
    ]
)
