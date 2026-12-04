// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "keychain",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Keychain", targets: ["Keychain"]),
        .library(name: "Keychain Security", targets: ["Keychain Security"]),
    ],
    targets: [
        .target(name: "Keychain"),
        .target(name: "Keychain Security", dependencies: [.target(name: "Keychain")]),
        .testTarget(name: "Keychain Tests", dependencies: [.target(name: "Keychain")]),
        .testTarget(name: "Keychain Security Tests", dependencies: [.target(name: "Keychain Security")]),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
