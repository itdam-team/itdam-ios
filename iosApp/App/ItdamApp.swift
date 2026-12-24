import SharedLogic
import SwiftUI

@main
struct ItdamApp: App {
    // 만들 때마다 저장소와 mock 데이터가 따로 생겨 앱 전체에서 하나만 사용
    private let container = SharedContainer(config: .forCurrentBuild())

    var body: some Scene {
        WindowGroup {
            ItdamNavHost()
                .sharedContainer(container)
        }
    }
}
