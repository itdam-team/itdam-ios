//
//  LoginScreen.swift
//  iosApp
//
//  Created by CHOI on 12/24/26.
//

import SharedLogic
import SwiftUI

/// 01-01 로그인, 카카오 · Apple 계정으로 시작하고 로그인하면 계정의 가입 단계로 `onLoggedIn` 호출
struct LoginScreen: View {
    let onLoggedIn: (SignupStage) -> Void
    @Environment(\.sharedContainer) private var container

    var body: some View {
        LoginContent(viewModel: LoginViewModel(authRepository: container.authRepository), onLoggedIn: onLoggedIn)
    }
}

private struct LoginContent: View {
    let onLoggedIn: (SignupStage) -> Void
    @State private var viewModel: LoginViewModel
    @State private var toast = ItdamToastState()

    init(viewModel: LoginViewModel, onLoggedIn: @escaping (SignupStage) -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onLoggedIn = onLoggedIn
    }

    var body: some View {
        // 로고 묶음을 남는 높이의 가운데에 두되, 글자가 커서 넘치면 화면 전체를 스크롤
        GeometryReader { area in
            ScrollView {
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    BrandBlock()
                    Spacer(minLength: 0)
                    SocialLoginButtons(onLogin: login)
                    TermsLinks { viewModel.openedTerm = $0 }
                        .padding(.top, ItdamTheme.spacing.sm)
                }
                .padding(ItdamTheme.spacing.xl)
                .frame(maxWidth: .infinity, minHeight: area.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .overlay(alignment: .bottom) { ItdamToastHost(state: toast) }
        .background { LoginBackground() }
        .sheet(item: $viewModel.openedTerm) { TermsFullTextSheet(term: $0) }
    }

    private func login(_ provider: LoginProvider) {
        Task {
            switch await viewModel.login(provider) {
            case .loggedIn(let stage): onLoggedIn(stage)
            case .noConnection: toast.show(LoginText.noConnection)
            case .failed: toast.show(LoginText.loginFailed)
            case nil: break
            }
        }
    }
}

/// 상태 표시줄 뒤까지 채우는 그라데이션 배경
private struct LoginBackground: View {
    var body: some View {
        LinearGradient(
            colors: [LoginValue.gradientStartColor, LoginValue.gradientEndColor],
            startPoint: LoginValue.gradientStart,
            endPoint: LoginValue.gradientEnd
        )
        .ignoresSafeArea()
    }
}

/// 로고와 그 아래 문구, 로고는 화면 읽기의 제목으로 "잇담"이라 읽힘
private struct BrandBlock: View {
    var body: some View {
        VStack(spacing: ItdamTheme.spacing.md) {
            Image(.icLogoItdam)
                .accessibilityLabel(LoginText.logoDescription)
                .accessibilityAddTraits(.isHeader)
            Text(LoginText.slogan)
                .itdamTextStyle(ItdamTheme.typography.semiBold20)
                .foregroundStyle(ItdamTheme.colors.textOnColor)
                .multilineTextAlignment(.center)
        }
    }
}

/// 카카오 · Apple 로그인 버튼, 바탕색과 로고는 각 사 로그인 버튼 가이드 기준
private struct SocialLoginButtons: View {
    let onLogin: (LoginProvider) -> Void

    var body: some View {
        VStack(spacing: ItdamTheme.spacing.lg) {
            SocialLoginButton(
                text: LoginText.kakaoButton,
                icon: Image(.icKakao),
                containerColor: LoginValue.kakaoContainerColor,
                contentColor: LoginValue.kakaoLabelColor,
                onClick: { onLogin(.kakao) }
            )
            SocialLoginButton(
                text: LoginText.appleButton,
                icon: Image(systemName: LoginValue.appleSymbol),
                containerColor: LoginValue.appleContainerColor,
                contentColor: LoginValue.appleLabelColor,
                onClick: { onLogin(.apple) }
            )
        }
    }
}

/// 로그인 버튼 하나, 로그인 처리 중에도 모양을 바꾸지 않고 다시 누르면 무시
private struct SocialLoginButton: View {
    let text: String
    let icon: Image
    let containerColor: Color
    let contentColor: Color
    let onClick: () -> Void

    var body: some View {
        Button(action: onClick) {
            HStack(spacing: ItdamTheme.spacing.sm) {
                icon
                    .resizable()
                    .scaledToFit()
                    .frame(width: LoginValue.socialIconSize, height: LoginValue.socialIconSize)
                    .accessibilityHidden(true)
                Text(text)
                    .itdamTextStyle(ItdamTheme.typography.semiBold16)
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(contentColor)
            .padding(.horizontal, ItdamTheme.spacing.lg)
            .padding(.vertical, ItdamTheme.spacing.sm)
            .frame(maxWidth: .infinity, minHeight: ComponentDefaults.minTouchSize)
            .background(containerColor, in: RoundedRectangle(cornerRadius: ItdamTheme.radius.sm))
            .contentShape(Rectangle())
        }
        .dimsWhenPressed()
    }
}

/// 버튼 아래 약관 링크 두 개, 누르면 01-02와 같은 전문 시트 열기
private struct TermsLinks: View {
    let onOpenFullText: (ConsentTerm) -> Void

    var body: some View {
        HStack(spacing: 0) {
            link(LoginText.termsOfServiceLink, term: .termsOfService)
            Text(LoginText.linkSeparator)
                .itdamTextStyle(ItdamTheme.typography.medium12)
                .accessibilityHidden(true)
            link(LoginText.privacyPolicyLink, term: .privacyPolicy)
        }
        .foregroundStyle(ItdamTheme.colors.textOnColor)
    }

    private func link(_ text: String, term: ConsentTerm) -> some View {
        Button {
            onOpenFullText(term)
        } label: {
            Text(text)
                .itdamTextStyle(ItdamTheme.typography.medium12)
                .multilineTextAlignment(.center)
                .padding(.horizontal, ItdamTheme.spacing.xs)
                .minTouchArea()
        }
        .dimsWhenPressed()
    }
}

private enum LoginText {
    static let logoDescription = "잇담"
    static let slogan = "모두의 진료를 잇다"
    static let kakaoButton = "카카오로 계속하기"
    static let appleButton = "Apple로 계속하기"
    static let termsOfServiceLink = "서비스 이용약관"
    static let privacyPolicyLink = "개인정보 처리방침"
    static let linkSeparator = "·"
    static let loginFailed = "로그인하지 못했어요. 다시 시도해 주세요"
    // 임시 - 문구 확정되면 교체, 화면정의서 01-01의 예시 문구
    static let noConnection = "인터넷 연결을 확인해 주세요"
}

private enum LoginValue {
    // 로그인 화면에만 쓰는 High fi 색, 디자인 시스템 팔레트에 없어 그대로 사용
    static let gradientStartColor = Color(hex: 0x006AFF)
    static let gradientEndColor = Color(hex: 0x49B9FF)
    // 피그마 좌표 (348.5, 0) → (-256.6, 379.2)를 프레임 크기 402 × 874로 나눈 값
    static let gradientStart = UnitPoint(x: 0.867, y: 0)
    static let gradientEnd = UnitPoint(x: -0.638, y: 0.434)
    // 카카오 로그인 버튼 가이드의 바탕색과 글자색(검정 85%)
    static let kakaoContainerColor = Color(hex: 0xFEE500)
    static let kakaoLabelColor = Color.black.opacity(0.85)
    // Apple 로그인 버튼 가이드의 흰색 버튼, 로고와 글자는 검정
    static let appleContainerColor = Color.white
    static let appleLabelColor = Color.black
    static let appleSymbol = "apple.logo"
    static let socialIconSize: CGFloat = 18
}

#Preview {
    LoginScreen(onLoggedIn: { _ in })
        .previewContainer()
}

#Preview("글자 최대") {
    LoginScreen(onLoggedIn: { _ in })
        .previewContainer()
        .dynamicTypeSize(.accessibility5)
}
