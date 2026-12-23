//
//  DebugSignupStageScreen.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

#if DEBUG
    import SharedLogic
    import SwiftUI

    /// debug 빌드이면서 mock 저장소일 때만 쓰는 가입 단계 바꾸기 화면, 단계를 고르면 시작 화면부터 다시 시작해 첫 화면 분기 확인
    struct DebugSignupStageScreen: View {
        @Environment(ItdamNavigator.self) private var navigator
        @Environment(\.sharedContainer) private var container

        var body: some View {
            VStack(spacing: 0) {
                ItdamTopBar(title: DebugText.title, onBack: { navigator.stack.back() })
                ScrollView {
                    VStack(spacing: ItdamTheme.spacing.md) {
                        Text(DebugText.description)
                            .itdamTextStyle(ItdamTheme.typography.regular14)
                            .foregroundStyle(ItdamTheme.colors.textSecondary)
                            .multilineTextAlignment(.center)
                        ForEach(DebugText.stages, id: \.label) { stage, label in
                            let isCurrent = stage == container.fakeAccount?.currentStage
                            ItdamButton(text: label, type: isCurrent ? .primary : .secondary, fillsWidth: true) {
                                container.fakeAccount?.changeStage(stage: stage)
                                navigator.stack.navigateClearingAll(.start)
                            }
                        }
                    }
                    .padding(ItdamTheme.spacing.xl)
                }
            }
            .background(ItdamTheme.colors.bgSurface)
        }
    }

    /// 임시 화면 맨 아래에 두어 가입 단계 바꾸기 화면을 여는 debug 버튼, 바꿀 가짜 계정이 있는 mock 저장소일 때만 표시
    struct DebugSignupStageButton: View {
        @Environment(ItdamNavigator.self) private var navigator
        @Environment(\.sharedContainer) private var container

        var body: some View {
            if container.fakeAccount != nil {
                ItdamButton(text: DebugText.title, type: .inverse, fillsWidth: true) {
                    navigator.stack.navigateOrReturn(.debugSignupStage)
                }
            }
        }
    }

    private enum DebugText {
        static let title = "DEBUG · 가입 단계 바꾸기"
        static let description = "단계를 고르면 시작 화면부터 다시 시작해요. 지금 단계는 파랑으로 표시돼요."
        static let stages: [(stage: SignupStage, label: String)] = [
            (.notLoggedIn, "로그인 전"),
            (.consentPending, "동의 전"),
            (.basicInfoPending, "기본 정보 전"),
            (.completed, "가입 완료"),
        ]
    }

    #Preview {
        DebugSignupStageScreen()
            .environment(ItdamNavigator())
            .previewContainer()
    }
#endif
