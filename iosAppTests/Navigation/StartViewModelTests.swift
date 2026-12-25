//
//  StartViewModelTests.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SharedLogic
import Testing

@testable import Itdam

/// 시작 화면의 가입 단계 조회와 실패 표시, 다시 시도를 확인하는 단위 테스트
@MainActor
struct StartViewModelTests {
    private let success: ApiResult = ApiResultSuccess<SignupStage>(data: .completed)

    @Test func success_returnsStage() async {
        let viewModel = StartViewModel(authRepository: StubAuthRepository(results: [success]))

        #expect(await viewModel.loadStage() == .completed)
        #expect(!viewModel.isLoadFailed)
    }

    @Test(arguments: StubAuthFailure.allCases)
    func failure_showsLoadFailed(failure: StubAuthFailure) async {
        let viewModel = StartViewModel(authRepository: StubAuthRepository(results: [failure.result]))

        #expect(await viewModel.loadStage() == nil)
        #expect(viewModel.isLoadFailed)
    }

    @Test func retryAfterFailure_returnsStageAndHidesFailure() async {
        let viewModel = StartViewModel(authRepository: StubAuthRepository(results: [StubAuthFailure.networkError.result, success]))

        #expect(await viewModel.loadStage() == nil)
        #expect(await viewModel.loadStage() == .completed)
        #expect(!viewModel.isLoadFailed)
    }

    @Test func retryAfterFailure_failsAgain_keepsLoadFailed() async {
        let viewModel = StartViewModel(
            authRepository: StubAuthRepository(results: [StubAuthFailure.networkError.result, StubAuthFailure.networkError.result])
        )

        #expect(await viewModel.loadStage() == nil)
        #expect(await viewModel.loadStage() == nil)
        #expect(viewModel.isLoadFailed)
    }
}
