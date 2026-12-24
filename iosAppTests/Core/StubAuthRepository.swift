//
//  StubAuthRepository.swift
//  iosApp
//
//  Created by CHOI on 12/24/26.
//

import SharedLogic

/// 정해 둔 결과를 부를 때마다 차례로 돌려주고 고른 로그인 수단을 기록하는 로그인 저장소
@MainActor
final class StubAuthRepository: NSObject, AuthRepository {
    /// 로그인하는 도중에 할 일, 처리 중 상태를 확인할 때 사용
    var duringLogin: () async -> Void = {}
    private(set) var loginProviders: [LoginProvider] = []
    private var results: [ApiResult]

    init(results: [ApiResult]) {
        self.results = results
    }

    func currentStage() async throws -> ApiResult { results.removeFirst() }

    func login(provider: LoginProvider) async throws -> ApiResult {
        loginProviders.append(provider)
        await duringLogin()
        return results.removeFirst()
    }

    func logout() async throws -> ApiResult { results.removeFirst() }

    func withdraw() async throws -> ApiResult { results.removeFirst() }
}

/// 로그인 저장소의 실패 종류, Swift Testing이 공유 로직 객체를 인자로 받으면 멈춰 enum으로 전달
enum StubAuthFailure: CaseIterable {
    case serverError
    case networkError
    case unknownError

    /// 종류에 맞는 가상 실패 결과
    var result: ApiResult {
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
