// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Practice",
    platforms: [.macOS(.v14), .iOS(.v17)],
    products: [.library(name: "InterviewKit", targets: ["InterviewKit"])],
    targets: [
        .target(name: "InterviewKit"),
        .testTarget(name: "PracticeTests", dependencies: ["InterviewKit"])
    ]
)
