//
//  StartRoutingTests.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SharedLogic
import Testing

@testable import Itdam

/// 가입 단계별 첫 화면이 맞는지 확인하는 단위 테스트
struct StartRoutingTests {
    @Test func notLoggedIn_goesToLogin() {
        #expect(startRoute(for: .notLoggedIn) == .login)
    }

    @Test func consentPending_goesToServiceConsent() {
        #expect(startRoute(for: .consentPending) == .serviceConsent)
    }

    @Test func basicInfoPending_goesToBasicInfoInput() {
        #expect(startRoute(for: .basicInfoPending) == .basicInfoInput)
    }

    @Test func completed_goesToHome() {
        #expect(startRoute(for: .completed) == .home)
    }
}
