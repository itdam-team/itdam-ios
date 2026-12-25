//
//  LoginViewModelTests.swift
//  iosApp
//
//  Created by CHOI on 12/24/26.
//

import SharedLogic
import Testing

@testable import Itdam

/// 로그인 결과별 다음 동작과 처리 중 다시 누르기를 확인하는 단위 테스트
@MainActor
struct LoginViewModelTests {
    @Test(arguments: LoginStage.allCases)
    func success_returnsAccountStage(stage: LoginStage) async {
        let viewModel = LoginViewModel(authRepository: StubAuthRepository(results: [success(stage.value)]))

        #expect(await viewModel.login(.kakao) == .loggedIn(stage.value))
        #expect(!viewModel.isLoggingIn)
    }

    @Test func login_passesSelectedProvider() async {
        let repository = StubAuthRepository(results: [success(.consentPending), success(.consentPending)])
        let viewModel = LoginViewModel(authRepository: repository)

        _ = await viewModel.login(.kakao)
        _ = await viewModel.login(.apple)

        #expect(repository.loginProviders == [.kakao, .apple])
    }

    @Test(arguments: StubAuthFailure.allCases)
    func failure_distinguishesNoConnection(failure: StubAuthFailure) async {
        let viewModel = LoginViewModel(authRepository: StubAuthRepository(results: [failure.result]))

        #expect(await viewModel.login(.apple) == (failure == .networkError ? .noConnection : .failed))
        #expect(!viewModel.isLoggingIn)
    }

    @Test func retryAfterFailure_logsIn() async {
        let viewModel = LoginViewModel(
            authRepository: StubAuthRepository(results: [StubAuthFailure.networkError.result, success(.completed)])
        )

        #expect(await viewModel.login(.apple) == .noConnection)
        #expect(await viewModel.login(.apple) == .loggedIn(.completed))
    }

    @Test func whileLoggingIn_ignoresSecondLogin() async {
        let repository = StubAuthRepository(results: [success(.completed)])
        let viewModel = LoginViewModel(authRepository: repository)
        repository.duringLogin = {
            #expect(viewModel.isLoggingIn)
            #expect(await viewModel.login(.apple) == nil)
        }

        #expect(await viewModel.login(.kakao) == .loggedIn(.completed))
        #expect(repository.loginProviders == [.kakao])
    }

    @Test func success_closesTermOpenedWhileLoggingIn() async {
        let repository = StubAuthRepository(results: [success(.consentPending)])
        let viewModel = LoginViewModel(authRepository: repository)
        repository.duringLogin = { viewModel.openedTerm = .termsOfService }

        _ = await viewModel.login(.kakao)

        #expect(viewModel.openedTerm == nil)
    }

    @Test func failure_keepsOpenedTerm() async {
        let viewModel = LoginViewModel(authRepository: StubAuthRepository(results: [StubAuthFailure.serverError.result]))
        viewModel.openedTerm = .privacyPolicy

        _ = await viewModel.login(.kakao)

        #expect(viewModel.openedTerm == .privacyPolicy)
    }

    private func success(_ stage: SignupStage) -> ApiResult {
        ApiResultSuccess<SignupStage>(data: stage)
    }
}

/// 로그인한 계정의 가입 단계, Swift Testing이 공유 로직 객체를 인자로 받으면 멈춰 enum으로 전달
enum LoginStage: CaseIterable {
    case consentPending
    case basicInfoPending
    case completed

    var value: SignupStage {
        switch self {
        case .consentPending: .consentPending
        case .basicInfoPending: .basicInfoPending
        case .completed: .completed
        }
    }
}
