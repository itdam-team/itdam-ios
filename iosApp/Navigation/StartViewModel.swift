//
//  StartViewModel.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import Observation
import SharedLogic

/// 시작 화면의 가입 단계 조회와 실패 여부
@MainActor
@Observable
final class StartViewModel {
    private(set) var isLoadFailed = false

    private let authRepository: AuthRepository

    init(authRepository: AuthRepository) {
        self.authRepository = authRepository
    }

    /// 지금 가입 단계 조회, 조회하지 못하면 실패로 표시하고 nil
    func loadStage() async -> SignupStage? {
        isLoadFailed = false
        do {
            return try await authRepository.currentStage().toResult(SignupStage.self).get()
        } catch {
            isLoadFailed = true
            return nil
        }
    }
}
