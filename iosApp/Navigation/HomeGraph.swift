//
//  HomeGraph.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SwiftUI

/// 02 홈 묶음의 화면 이동
struct HomeGraph: View {
    var body: some View {
        PlaceholderScreen(route: .home, actions: actions)
    }

    private var actions: [PlaceholderAction] {
        let visitId = PlaceholderSample.visitId
        return [
            PlaceholderAction(ButtonText.more, to: .more),
            PlaceholderAction(ButtonText.notifications, to: .notifications),
            PlaceholderAction(ButtonText.allSchedules, to: .visitList),
            PlaceholderAction(ButtonText.writeMemo, to: .cheatSheet(visitId: visitId, isWritingAhead: true)),
            PlaceholderAction(ButtonText.startVisit, to: .cheatSheet(visitId: visitId, isWritingAhead: false)),
            PlaceholderAction(ButtonText.writeSummary, to: .visitSummary(visitId: visitId)),
            PlaceholderAction(ButtonText.addSchedule, to: .visitScheduleInput(), condition: Condition.noUpcomingVisit),
            PlaceholderAction(ButtonText.allMedications, to: .medicationList),
            PlaceholderAction(ButtonText.registerMedication, to: .medicationRegister, condition: Condition.noMedication),
        ] + medicationCheckActions
    }
}

/// 시간대별 체크와 묶음별 체크, 필요할 때 먹는 약이 있으면 02-03 확인 팝업 표시 (02-01 홈과 04-01 공통)
@MainActor
let medicationCheckActions: [PlaceholderAction] = [ButtonText.checkByTime, ButtonText.checkByBundle].map {
    PlaceholderAction(
        $0,
        condition: Condition.hasAsNeeded,
        sheet: PlaceholderSheet(info: .asNeededMedicationDialog, isDialog: true)
    )
}

private enum ButtonText {
    static let more = "더보기"
    static let notifications = "알림"
    static let allSchedules = "전체 일정 보기"
    static let writeMemo = "진료 준비 메모 작성 · 메모 추가"
    static let startVisit = "진료 시작"
    static let writeSummary = "진료 요약 작성"
    static let addSchedule = "진료 일정 추가하기"
    static let allMedications = "먹는 약 전체 보기"
    static let registerMedication = "약 등록"
    static let checkByTime = "시간대별 체크"
    static let checkByBundle = "약 묶음 별 체크"
}

private enum Condition {
    static let noUpcomingVisit = "예정된 진료가 없을 때"
    static let noMedication = "등록된 약이 없을 때"
    static let hasAsNeeded = "필요할 때 먹는 약이 들어 있을 때"
}
