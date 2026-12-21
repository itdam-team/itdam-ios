// swift-tools-version: 6.0
import PackageDescription

// itdam-android의 GitHub Release(shared-x.y.z) 본문에 있는 두 줄, 버전을 올릴 때 함께 교체
let version = "0.3.0"
let checksum = "1f4c8a18d856f280eaff3f5959f34a53881433a96e104cad01573a39845341e7"

// 병합 전 공유 로직을 시험할 때만 true, local 폴더의 XCFramework 사용 (커밋하지 않음)
let useLocal = false

let frameworkName = "SharedLogic"
let releaseURL = "https://github.com/itdam-team/itdam-android/releases/download/shared-\(version)"

let sharedLogic: Target =
    useLocal
    ? .binaryTarget(name: frameworkName, path: "local/\(frameworkName).xcframework")
    : .binaryTarget(
        name: frameworkName,
        url: "\(releaseURL)/\(frameworkName).xcframework.zip",
        checksum: checksum
    )

let package = Package(
    name: frameworkName,
    products: [
        .library(name: frameworkName, targets: [frameworkName])
    ],
    targets: [sharedLogic]
)
