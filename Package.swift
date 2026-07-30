// swift-tools-version:6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "neo-swift-sdk",
    platforms: [
        .macOS(.v10_15),
        .iOS(.v13),
        .tvOS(.v13),
        .watchOS(.v6)
    ],
    products: [
        .library(name: "NeoSwiftSDK",
                 targets: ["NeoSwiftSDK"]),
    ],
    dependencies: [
        .package(url: "https://github.com/krzyzanowskim/CryptoSwift", "1.8.0"..<"2.0.0"),
    ],
    targets: [
        .target(
            name: "NeoSDKBigInt",
            path: "Vendor/NeoSDKBigInt/Sources/NeoSDKBigInt",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "ASN1",
            dependencies: ["NeoSDKBigInt"],
            path: "Vendor/ASN1/Sources/ASN1",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "SwiftECC",
            dependencies: ["ASN1", "NeoSDKBigInt"],
            path: "Vendor/SwiftECC/Sources/SwiftECC",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "libscrypt",
            path: "Vendor/SwiftScrypt/Sources/libscrypt",
            sources: [
                "libscrypt/crypto_scrypt-nosse.c",
                "libscrypt/sha256.c",
                "libscrypt/slowequals.c",
            ]
        ),
        .target(
            name: "Scrypt",
            dependencies: ["libscrypt"],
            path: "Vendor/SwiftScrypt/Sources/Scrypt",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "NeoSwiftSDK",
            dependencies: [
                "ASN1",
                "NeoSDKBigInt",
                "CryptoSwift",
                "SwiftECC",
                "Scrypt",
            ]
        ),
        .testTarget(
            name: "NeoSwiftSDKTests",
            dependencies: ["NeoSwiftSDK"]
        ),
    ]
)
