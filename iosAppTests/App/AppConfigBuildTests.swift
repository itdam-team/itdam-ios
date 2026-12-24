//
//  AppConfigBuildTests.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SharedLogic
import Testing

@testable import Itdam

/// 빌드 설정의 mock 저장소 사용 여부를 맞게 읽는지 확인하는 단위 테스트
struct AppConfigBuildTests {
    @Test func yes_usesMock() {
        #expect(AppConfig.parseUseMock("YES") == true)
    }

    @Test func no_usesServer() {
        #expect(AppConfig.parseUseMock("NO") == false)
    }

    @Test(arguments: [nil, "", "true", "yes", "$(ITDAM_USE_MOCK)"])
    func otherValue_isRejected(value: String?) {
        #expect(AppConfig.parseUseMock(value) == nil)
    }
}
