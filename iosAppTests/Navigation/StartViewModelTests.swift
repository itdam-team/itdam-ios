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

    @Test(arguments: StageLoadFailure.allCases)
    func failure_showsLoadFailed(failure: StageLoadFailure) async {
        let viewModel = StartViewModel(authRepository: StubAuthRepository(results: [failure.result]))

        #expect(await viewModel.loadStage() == nil)
        #expect(viewModel.isLoadFailed)
    }

    @Test func retryAfterFailure_returnsStageAndHidesFailure() async {
        let viewModel = StartViewModel(authRepository: StubAuthRepository(results: [StageLoadFailure.networkError.result, success]))

        #expect(await viewModel.loadStage() == nil)
        #expect(await viewModel.loadStage() == .completed)
        #expect(!viewModel.isLoadFailed)
    }

    @Test func retryAfterFailure_failsAgain_keepsLoadFailed() async {
        let viewModel = StartViewModel(
            authRepository: StubAuthRepository(results: [StageLoadFailure.networkError.result, StageLoadFailure.networkError.result])
        )

        #expect(await viewModel.loadStage() == nil)
        #expect(await viewModel.loadStage() == nil)
        #expect(viewModel.isLoadFailed)
    }
}

/// 정해 둔 결과를 조회할 때마다 차례로 돌려주는 저장소
private final class StubAuthRepository: NSObject, AuthRepository {
    private var results: [ApiResult]

    init(results: [ApiResult]) {
        self.results = results
    }

    func currentStage() async throws -> ApiResult {
        results.removeFirst()
    }

    func login(provider: LoginProvider) async throws -> ApiResult {
        results.removeFirst()
    }

    func logout() async throws -> ApiResult {
        results.removeFirst()
    }

    func withdraw() async throws -> ApiResult {
        results.removeFirst()
    }
}

/// 조회 실패 종류, Swift Testing이 공유 로직 객체를 인자로 받으면 멈춰 enum으로 전달
enum StageLoadFailure: CaseIterable {
    case serverError
    case networkError
    case unknownError

    /// 종류에 맞는 가상 실패 결과
    fileprivate var result: ApiResult {
        switch self {
        case .serverError:
            ApiResultServerError(
                error: ApiError(code: "INTERNAL_ERROR", message: "가상 서버 오류", fields: [:], details: [:]),
                httpStatus: 500
            )
        case .networkError: ApiResultNetworkError(cause: KotlinThrowable(message: "가상 연결 실패"))
        case .unknownError: ApiResultUnknownError(cause: KotlinThrowable(message: "가상 오류"))
        }
    }
}
