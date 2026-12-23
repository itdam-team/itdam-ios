//
//  SharedContainer+Environment.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SharedLogic
import SwiftUI

extension View {
    /// 아래 화면들이 꺼내 쓸 공유 로직 창구 전달, 앱을 시작할 때 만든 하나를 전달
    func sharedContainer(_ container: SharedContainer) -> some View {
        environment(\.providedContainer, container)
    }

    /// Preview 전용 창구 전달, 빌드 설정과 상관없이 mock 저장소 사용
    func previewContainer() -> some View {
        sharedContainer(SharedContainer(config: AppConfig(baseUrl: "", useMock: true, enableNetworkLog: false)))
    }
}

extension EnvironmentValues {
    /// 저장소를 꺼내는 공유 로직 창구
    var sharedContainer: SharedContainer {
        // 대신 쓸 창구를 만들면 화면마다 데이터가 달라져도 알 수 없어 앱을 멈춤
        guard let providedContainer else { preconditionFailure(ContainerMessage.missing) }
        return providedContainer
    }

    // SwiftUI가 값을 넣을 때도 먼저 읽어 비어 있어도 읽을 수 있는 값으로 따로 보관
    @Entry fileprivate var providedContainer: SharedContainer?
}

private enum ContainerMessage {
    static let missing = "공유 로직 창구를 전달하지 않음, sharedContainer(_:)로 전달 필요"
}
