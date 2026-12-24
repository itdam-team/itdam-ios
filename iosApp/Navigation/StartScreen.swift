//
//  StartScreen.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SharedLogic
import SwiftUI

/// 번호 없는 시작 화면, 가입 단계를 조회해 첫 화면으로 이동
struct StartScreen: View {
    @Environment(\.sharedContainer) private var container

    var body: some View {
        StartStageLoader(viewModel: StartViewModel(authRepository: container.authRepository))
    }
}

/// 가입 단계를 조회해 이동, [다시 시도]를 누르면 다시 조회
private struct StartStageLoader: View {
    @Environment(ItdamNavigator.self) private var navigator
    @State private var viewModel: StartViewModel
    @State private var attempt = 0

    init(viewModel: StartViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        StartContent(isLoadFailed: viewModel.isLoadFailed, onRetry: { attempt += 1 })
            .task(id: attempt) {
                guard let stage = await viewModel.loadStage() else { return }
                navigator.navigateFromStart(stage)
            }
    }
}

/// 조회하는 동안은 빈 배경, 실패하면 안내 문구와 [다시 시도] 표시
private struct StartContent: View {
    let isLoadFailed: Bool
    let onRetry: () -> Void

    var body: some View {
        ZStack {
            ItdamTheme.colors.bgSurface
                .ignoresSafeArea()
            if isLoadFailed {
                ItdamLoadError(onRetry: onRetry)
            }
        }
    }
}

#Preview("불러오기 실패") {
    StartContent(isLoadFailed: true, onRetry: {})
}

#Preview("불러오기 실패 · 글자 최대") {
    StartContent(isLoadFailed: true, onRetry: {})
        .dynamicTypeSize(.accessibility5)
}
