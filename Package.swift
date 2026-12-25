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
        .library(name: "Keychain Local Authentication", targets: ["Keychain Local Authentication"]),
        .library(name: "Keychain Process", targets: ["Keychain Process"]),
    ],
    traits: [
        .trait(name: "Process")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/process", branch: "main")
    ],
    targets: [
        .target(name: "Keychain"),
        .target(name: "Keychain Security", dependencies: [.target(name: "Keychain")]),
        .target(
            name: "Keychain Local Authentication",
            dependencies: [.target(name: "Keychain"), .target(name: "Keychain Security")]
        ),
        .target(
            name: "Keychain Process",
            dependencies: [
                .target(name: "Keychain"),
                .product(name: "Process", package: "process", condition: .when(platforms: [.macOS], traits: ["Process"])),
            ]
        ),
        .testTarget(name: "Keychain Tests", dependencies: [.target(name: "Keychain")]),
        .testTarget(name: "Keychain Security Tests", dependencies: [.target(name: "Keychain Security")]),
        .testTarget(name: "Keychain Local Authentication Tests", dependencies: [.target(name: "Keychain Local Authentication")]),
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
