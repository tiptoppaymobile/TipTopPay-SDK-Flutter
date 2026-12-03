// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

// Swift Package Manager manifest of the tiptoppay_sdk plugin. CocoaPods support is kept in
// ../tiptoppay_sdk.podspec, which builds the same sources.
//
// There is deliberately no dependency on the FlutterFramework package: it exists only since
// Flutter 3.44, and requiring it would break apps on Flutter 3.32-3.43 that enabled Swift Package
// Manager. Flutter's own plugins (url_launcher_ios and others) follow the same approach.

import PackageDescription

let package = Package(
    name: "tiptoppay_sdk",
    platforms: [
        .iOS("13.0")
    ],
    products: [
        .library(name: "tiptoppay-sdk", targets: ["tiptoppay_sdk"])
    ],
    dependencies: [],
    targets: [
        .target(
            name: "tiptoppay_sdk",
            dependencies: []
        )
    ]
)
