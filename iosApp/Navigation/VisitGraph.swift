//
//  VisitGraph.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SwiftUI

/// 03 진료 묶음의 화면 이동
struct VisitGraph: View {
    let route: ItdamRoute

    var body: some View {
        PlaceholderScreen(route: route, actions: actions)
    }

    private var actions: [PlaceholderAction] {
        switch route {
        case .visitList: visitListActions
        case .visitScheduleInput(let editingVisitId, let fromVisitSelect):
            scheduleInputActions(isEditing: editingVisitId != nil, fromVisitSelect: fromVisitSelect)
        case .visitScheduleDone, .visitDone: [homeAction(ButtonText.home)]
        case .visitSelect: visitSelectActions
        case .cheatSheet(let visitId, let isWritingAhead): cheatSheetActions(visitId: visitId, isWritingAhead: isWritingAhead)
        case .visitSummary(_, let fromPastVisit): summaryActions(fromPastVisit: fromPastVisit)
        default: []
        }
    }

    private var visitListActions: [PlaceholderAction] {
        let visitId = PlaceholderSample.visitId
        return [
            PlaceholderAction(ButtonText.addSchedule, to: .visitScheduleInput()),
            PlaceholderAction(ButtonText.upcomingVisit, to: .cheatSheet(visitId: visitId, isWritingAhead: true)),
            PlaceholderAction(ButtonText.editSchedule, to: .visitScheduleInput(editingVisitId: visitId)),
            PlaceholderAction(ButtonText.pastSummary, to: .visitSummary(visitId: visitId, fromPastVisit: true)),
            homeAction(ButtonText.close),
        ]
    }

    /// 새 일정을 저장하면 완료 화면이 일정 입력을 대신해, 뒤로 가면 일정 입력을 연 화면으로 이동
    ///
    /// 임시 - 화면정의서에 이 경로의 뒤로 규칙이 나오면 교체, 03-04에서 들어왔으면 03-05가 일정 입력을 대신해 뒤로 가면 03-04
    private func scheduleInputActions(isEditing: Bool, fromVisitSelect: Bool) -> [PlaceholderAction] {
        let visitId = PlaceholderSample.visitId
        if isEditing {
            return [PlaceholderAction(ButtonText.saveOrDeleteSchedule, to: .visitList)]
        }
        if fromVisitSelect {
            return [
                replaceAction(
                    ButtonText.saveSchedule, to: .cheatSheet(visitId: visitId, isWritingAhead: false), condition: Condition.todayVisit),
                replaceAction(
                    ButtonText.saveSchedule, to: .cheatSheet(visitId: visitId, isWritingAhead: true), condition: Condition.otherDayVisit),
            ]
        }
        return [replaceAction(ButtonText.saveSchedule, to: .visitScheduleDone(visitId: visitId))]
    }

    private var visitSelectActions: [PlaceholderAction] {
        let visitId = PlaceholderSample.visitId
        return [
            PlaceholderAction(
                ButtonText.visitCard, to: .cheatSheet(visitId: visitId, isWritingAhead: false), condition: Condition.todayVisit),
            PlaceholderAction(
                ButtonText.visitCard, to: .cheatSheet(visitId: visitId, isWritingAhead: true), condition: Condition.otherDayVisit),
            PlaceholderAction(ButtonText.addIfNotInList, to: .visitScheduleInput(fromVisitSelect: true)),
            homeAction(ButtonText.close),
        ]
    }

    private func cheatSheetActions(visitId: String, isWritingAhead: Bool) -> [PlaceholderAction] {
        let qrSheet = PlaceholderSheet(
            info: .qrShortcutSheet,
            actions: [PlaceholderAction(ButtonText.sharingSettings, to: .healthCardSharing, condition: Condition.beforeConsent)]
        )
        let finish =
            isWritingAhead
            ? homeAction(ButtonText.saveMemo) : PlaceholderAction(ButtonText.visitFinished, to: .visitSummary(visitId: visitId))
        return [PlaceholderAction(ButtonText.qrShortcut, sheet: qrSheet), finish, homeAction(ButtonText.close)]
    }

    private func summaryActions(fromPastVisit: Bool) -> [PlaceholderAction] {
        let deleteAction = PlaceholderAction(ButtonText.deleteRecord, to: .visitList)
        return [
            PlaceholderAction(ButtonText.registerMedication, to: .medicationRegister),
            PlaceholderAction(ButtonText.saveSummary, to: .visitDone) { $0.navigateToVisitDone() },
        ] + (fromPastVisit ? [deleteAction] : []) + [homeAction(ButtonText.close)]
    }

    private func replaceAction(_ text: String, to route: ItdamRoute, condition: String? = nil) -> PlaceholderAction {
        PlaceholderAction(text, to: route, condition: condition) { $0.stack.replaceCurrent(route) }
    }

    private func homeAction(_ text: String) -> PlaceholderAction {
        PlaceholderAction(text, to: .home) { $0.navigateToHome() }
    }
}

private enum ButtonText {
    static let addSchedule = "일정 추가"
    static let upcomingVisit = "다가오는 진료 카드 버튼"
    static let editSchedule = "수정"
    static let pastSummary = "요약 보기 · 요약 작성"
    static let saveSchedule = "일정 저장"
    static let saveOrDeleteSchedule = "일정 저장 · 일정 삭제"
    static let visitCard = "진료 카드"
    static let addIfNotInList = "진료 일정을 추가해보세요"
    static let qrShortcut = "QR 바로가기"
    static let sharingSettings = "공개 설정"
    static let visitFinished = "진료 끝났어요"
    static let saveMemo = "저장하기"
    static let registerMedication = "받은 약봉투 등록하기"
    static let saveSummary = "저장하기"
    static let deleteRecord = "이 진료 기록 삭제"
    static let home = "홈으로"
    static let close = "×"
}

private enum Condition {
    static let todayVisit = "오늘 진료 · 진료 중 상태로 열림"
    static let otherDayVisit = "오늘이 아닌 진료 · 미리 적는 상태로 열림"
    static let beforeConsent = "열람 동의 전"
}
