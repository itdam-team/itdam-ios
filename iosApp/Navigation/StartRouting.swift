//
//  StartRouting.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SharedLogic

/// 가입 단계별 첫 화면, 가입을 끝내지 못한 계정은 마지막으로 작성하던 단계에서 이어서 시작
func startRoute(for stage: SignupStage) -> ItdamRoute {
    switch stage {
    case .consentPending: .serviceConsent
    case .basicInfoPending: .basicInfoInput
    case .completed: .home
    default: .login
    }
}
