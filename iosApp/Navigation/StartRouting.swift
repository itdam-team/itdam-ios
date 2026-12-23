//
//  StartRouting.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import Observation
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

/// 임시 - 저장소를 연결하면 가입 단계 조회로 교체, 앱이 떠 있는 동안만 메모리에 두는 가입 단계
@MainActor
@Observable
final class SignupStageHolder {
    var stage = SignupStage.notLoggedIn
}
