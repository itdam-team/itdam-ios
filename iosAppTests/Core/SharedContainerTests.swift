//
//  SharedContainerTests.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SharedLogic
import Testing

@testable import Itdam

/// 창구에서 꺼낸 저장소가 가짜 계정과 이어지는지 확인하는 단위 테스트
@MainActor
struct SharedContainerTests {
    @Test func newContainer_startsNotLoggedIn() async throws {
        #expect(try await currentStage(of: makeContainer(useMock: true)) == .notLoggedIn)
    }

    @Test(arguments: [SignupStage.consentPending, .basicInfoPending, .completed])
    func changedFakeAccount_isReturnedByAuthRepository(stage: SignupStage) async throws {
        let container = makeContainer(useMock: true)

        container.fakeAccount?.changeStage(stage: stage)

        #expect(try await currentStage(of: container) == stage)
    }

    @Test func twoContainers_doNotShareAccount() async throws {
        let changed = makeContainer(useMock: true)
        let untouched = makeContainer(useMock: true)

        changed.fakeAccount?.changeStage(stage: .completed)

        #expect(try await currentStage(of: untouched) == .notLoggedIn)
    }

    @Test func withoutMock_hasNoFakeAccount() {
        #expect(makeContainer(useMock: false).fakeAccount == nil)
    }

    private func makeContainer(useMock: Bool) -> SharedContainer {
        SharedContainer(config: AppConfig(baseUrl: "", useMock: useMock, enableNetworkLog: false))
    }

    private func currentStage(of container: SharedContainer) async throws -> SignupStage {
        try await container.authRepository.currentStage().toResult(SignupStage.self).get()
    }
}
