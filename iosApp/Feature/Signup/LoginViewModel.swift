//
//  LoginViewModel.swift
//  iosApp
//
//  Created by CHOI on 12/24/26.
//

import Observation
import SharedLogic

/// 로그인을 마친 결과, 화면은 결과에 따라 이동하거나 토스트 표시
enum LoginOutcome: Equatable {
    /// 로그인한 계정의 가입 단계
    case loggedIn(SignupStage)
    /// 서버에 연결하지 못한 경우
    case noConnection
    /// 서버 오류 등 그 밖의 실패
    case failed
}

/// 01-01 로그인, 고른 계정으로 로그인해 가입 단계를 돌려주고 약관 전문 시트 관리
@MainActor
@Observable
final class LoginViewModel {
    private(set) var isLoggingIn = false
    /// 전문 시트를 연 약관, 닫으면 nil
    var openedTerm: ConsentTerm?

    private let authRepository: AuthRepository

    init(authRepository: AuthRepository) {
        self.authRepository = authRepository
    }

    /// [카카오로 계속하기] · [Apple로 계속하기], 이미 처리 중이면 로그인하지 않고 nil
    func login(_ provider: LoginProvider) async -> LoginOutcome? {
        guard !isLoggingIn else { return nil }
        isLoggingIn = true
        defer { isLoggingIn = false }
        do {
            let stage = try await authRepository.login(provider: provider).toResult(SignupStage.self).get()
            // 처리 중에 연 전문 시트가 다음 화면 위에 남지 않도록 닫기
            openedTerm = nil
            return .loggedIn(stage)
        } catch ApiFailure.networkError {
            return .noConnection
        } catch {
            return .failed
        }
    }
}
