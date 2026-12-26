//
//  HomeGraph.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SharedLogic
import SwiftUI

/// 02 홈 묶음의 화면 이동, 홈 아래에는 건강 카드 바와 [+]
///
/// 02-02 추가 메뉴, 05-01 건강 카드 시트, 시트 위의 03-03 진료 확인 팝업은 홈 위에 겹치는 상태
struct HomeGraph: View {
    @Environment(ItdamNavigator.self) private var navigator

    var body: some View {
        PlaceholderScreen(route: .home, actions: actions)
            .accessibilityElement(children: .contain)
            .accessibilityHidden(navigator.homeOverlay.isAddMenuOpen)
            .overlay { addMenuScrim }
            .safeAreaInset(edge: .bottom, spacing: 0) { bottomBar.accessibilityElement(children: .contain) }
            .overlay { healthCardSheet }
            .itdamDialog(isPresented: isVisitConfirmPresented) {
                PlaceholderDialog(sheet: visitConfirmDialog, onAction: run) { navigator.homeOverlay.closePopupOnSheet() }
            }
    }

    private var bottomBar: some View {
        HomeBottomBar(
            // 임시 - 홈 화면을 만들 때 기본 정보의 이름으로 교체
            userName: nil,
            isAddButtonVisible: navigator.homeOverlay.isAddButtonVisible,
            isAddMenuOpen: navigator.homeOverlay.isAddMenuOpen,
            addMenuItems: [
                AddMenuItem(text: ButtonText.registerSchedule, icon: .icCalendarMenu) { openFromAddMenu(.visitScheduleInput()) },
                AddMenuItem(text: ButtonText.addMedication, icon: .icPillMenu) { openFromAddMenu(.medicationRegister) },
            ],
            onAddClick: { navigator.homeOverlay.openAddMenu() },
            onCloseAddMenu: { navigator.homeOverlay.closeAddMenu() },
            onOpenHealthCard: { navigator.homeOverlay.openFromHealthCardBar() }
        )
    }

    /// 추가 메뉴가 열린 동안 뒤 화면을 어둡게 덮고, 누르면 메뉴만 닫기
    @ViewBuilder private var addMenuScrim: some View {
        if navigator.homeOverlay.isAddMenuOpen {
            HomeOverlayStyle.scrimColor
                .ignoresSafeArea()
                .onTapGesture { navigator.homeOverlay.closeAddMenu() }
                .accessibilityHidden(true)
        }
    }

    @ViewBuilder private var healthCardSheet: some View {
        if navigator.homeOverlay.isHealthCardExpanded {
            HealthCardSheet {
                navigator.homeOverlay.collapseHealthCard()
            } content: {
                PlaceholderActionList(actions: healthCardActions, onAction: run)
            }
        }
    }

    private var isVisitConfirmPresented: Binding<Bool> {
        Binding(
            get: { navigator.homeOverlay.isPopupOnSheetOpen },
            set: { if !$0 { navigator.homeOverlay.closePopupOnSheet() } }
        )
    }

    private func run(_ action: PlaceholderAction) {
        navigator.homeOverlay.closePopupOnSheet()
        action.onClick(navigator)
    }

    private func openFromAddMenu(_ route: ItdamRoute) {
        navigator.homeOverlay.closeAddMenu()
        navigator.stack.navigateOrReturn(route)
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

    /// 05-01 건강 카드 시트의 버튼, 이 시트에서 간 화면에서 뒤로 돌아오면 시트가 펼쳐진 홈
    private var healthCardActions: [PlaceholderAction] {
        [
            PlaceholderAction(ButtonText.editHealthCard, to: .questionnaireChecklist) { $0.stack.navigateToQuestionnaireChecklist() },
            PlaceholderAction(ButtonText.sharingSettings, to: .healthCardSharing),
            PlaceholderAction(ButtonText.askInVisit, condition: Condition.hasVisitToday, sheet: visitConfirmDialog) {
                $0.homeOverlay.openPopupOnSheet()
            },
            PlaceholderAction(ButtonText.askInVisit, to: .visitSelect, condition: Condition.noVisitToday),
        ]
            + QuestionnaireItem.entries.map {
                PlaceholderAction(
                    ButtonText.completeHealthCard, to: questionnaireItemRoute($0, editing: false), condition: Condition.firstUnanswered
                )
            }
    }

    private var visitConfirmDialog: PlaceholderSheet {
        PlaceholderSheet(
            info: .visitConfirmDialog,
            isDialog: true,
            actions: [
                PlaceholderAction(ButtonText.notThisVisit, to: .visitSelect),
                PlaceholderAction(
                    ButtonText.correctVisit, to: .cheatSheet(visitId: PlaceholderSample.visitId, isWritingAhead: false)),
            ]
        )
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
    static let registerSchedule = "일정 등록"
    static let addMedication = "먹는 약 추가"
    static let editHealthCard = "편집"
    static let sharingSettings = "공개 설정"
    static let askInVisit = "현재 진료중이신가요?"
    static let completeHealthCard = "건강 카드를 완성해 주세요"
    static let notThisVisit = "이 진료가 아니에요"
    static let correctVisit = "맞아요"
    static let checkByTime = "시간대별 체크"
    static let checkByBundle = "약 묶음 별 체크"
}

private enum Condition {
    static let noUpcomingVisit = "예정된 진료가 없을 때"
    static let noMedication = "등록된 약이 없을 때"
    static let hasVisitToday = "오늘 진료가 있을 때"
    static let noVisitToday = "오늘 진료가 없을 때"
    static let firstUnanswered = "첫 미응답 항목일 때"
    static let hasAsNeeded = "필요할 때 먹는 약이 들어 있을 때"
}
