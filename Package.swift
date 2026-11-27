// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "quadcast",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "QuadCastKit"),
        .executableTarget(name: "qcs", dependencies: ["QuadCastKit"]),
        .executableTarget(name: "QuadCastMenu", dependencies: ["QuadCastKit"]),
        .testTarget(name: "QuadCastKitTests", dependencies: ["QuadCastKit"]),
    ]
)
