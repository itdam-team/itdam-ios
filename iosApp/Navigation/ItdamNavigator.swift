//
//  ItdamNavigator.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import Observation
import SharedLogic
import SwiftUI

/// 화면 이동 상태, 쌓인 화면과 홈 위에 겹치는 상태를 함께 관리
@MainActor
@Observable
final class ItdamNavigator {
    var stack = RouteStack(root: .start)
    var homeOverlay = HomeOverlayState()

    /// 다시 시작한 횟수, 바뀌면 NavigationStack을 새로 생성
    private(set) var restartCount = 0

    /// 시작 화면에서 가입 단계에 맞는 첫 화면으로 이동
    func navigateFromStart(_ stage: SignupStage) {
        homeOverlay.arriveFromOtherScreen()
        withoutAnimation { stack.navigateFromStart(startRoute(for: stage)) }
    }

    /// 앱을 새로 연 것처럼 시작 화면부터 다시 시작
    ///
    /// 쓰던 NavigationStack에서 바로 이어 01-02 · 01-03을 쌓으면 빈 화면이나 01-01에 멈춰, NavigationStack을 새로 생성
    func restartFromStart() {
        homeOverlay = HomeOverlayState()
        stack = RouteStack(root: .start)
        restartCount += 1
    }

    /// 버튼을 눌러 홈으로 이동, 건강 카드 시트는 접힌 상태이고 `healthCardExpanded`면 펼친 상태
    ///
    /// 뒤로 가서 홈에 닿을 때는 거치지 않아, 시트에서 떠났으면 펼친 시트 유지
    func navigateToHome(healthCardExpanded: Bool = false) {
        guard stack.current != .home else { return }
        homeOverlay.arriveFromOtherScreen()
        if healthCardExpanded { homeOverlay.expandHealthCard() }
        stack.navigateToHome()
    }

    /// 03-10 완료로 이동, 뒤로 가면 홈이라 홈 위에 겹친 시트도 미리 접기
    func navigateToVisitDone() {
        homeOverlay.arriveFromOtherScreen()
        stack.navigateToVisitDone()
    }

    /// 한 페이지 안의 두 탭인 04-01 복약 기록과 04-02 먹는 약을 움직임 없이 교체
    func switchMedicationTab(_ route: ItdamRoute) {
        withoutAnimation { stack.replaceCurrent(route) }
    }

    private func withoutAnimation(_ change: () -> Void) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction, change)
    }
}
