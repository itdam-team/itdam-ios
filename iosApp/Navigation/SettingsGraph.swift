//
//  SettingsGraph.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SwiftUI

/// 05-03 건강 카드 공개 설정과 06 설정 묶음의 화면 이동
struct SettingsGraph: View {
    let route: ItdamRoute

    var body: some View {
        PlaceholderScreen(route: route, actions: actions)
    }

    private var actions: [PlaceholderAction] {
        switch route {
        case .healthCardSharing:
            [
                PlaceholderAction(ButtonText.agree, to: .home, condition: Condition.fromHealthCard) {
                    $0.navigateToHome(healthCardExpanded: true)
                },
                PlaceholderAction(ButtonText.agree, to: .more, condition: Condition.fromMore),
            ]
        case .more:
            [
                PlaceholderAction(ButtonText.editBasicInfo, to: .basicInfoEdit),
                PlaceholderAction(ButtonText.healthCardSharing, to: .healthCardSharing),
                PlaceholderAction(ButtonText.notificationSettings, to: .notificationSettings),
            ]
        case .basicInfoEdit:
            [
                PlaceholderAction(ButtonText.logout, to: .login) { $0.stack.navigateClearingAll(.login) },
                PlaceholderAction(ButtonText.withdraw, to: .login) { $0.stack.navigateClearingAll(.login) },
                PlaceholderAction(ButtonText.save, to: .more),
            ]
        case .notifications:
            [
                PlaceholderAction(ButtonText.notificationItem, to: .home) { $0.navigateToHome() },
                PlaceholderAction(ButtonText.rejectToSettings, to: .notificationSettings),
            ]
        default: []
        }
    }
}

private enum ButtonText {
    static let agree = "동의하고 계속"
    static let editBasicInfo = "기본 정보 수정"
    static let healthCardSharing = "건강 카드 공개 설정"
    static let notificationSettings = "알림 설정"
    static let logout = "로그아웃"
    static let withdraw = "탈퇴하기"
    static let save = "저장하기"
    static let notificationItem = "알림 항목"
    static let rejectToSettings = "수신 거부 : 환경설정"
}

private enum Condition {
    static let fromHealthCard = "동의 전 · 건강 카드에서 들어왔을 때"
    static let fromMore = "동의 전 · 더보기에서 들어왔을 때"
}
