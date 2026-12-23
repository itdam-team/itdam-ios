//
//  RouteStackTests.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SharedLogic
import Testing

@testable import Itdam

/// 화면을 옮길 때 쌓인 화면과 뒤로 가면 닿는 화면이 맞는지 확인하는 단위 테스트
struct RouteStackTests {
    @Test func fromStart_consentPending_putsLoginBelow() {
        var stack = RouteStack(root: .start)
        stack.navigateFromStart(.serviceConsent)

        #expect(stack.root == .login)
        #expect(stack.path == [.serviceConsent])
        stack.back()
        #expect(stack.current == .login)
    }

    @Test func fromStart_basicInfoPending_putsLoginBelow() {
        var stack = RouteStack(root: .start)
        stack.navigateFromStart(.basicInfoInput)

        #expect(stack.root == .login)
        #expect(stack.path == [.basicInfoInput])
    }

    @Test func fromStart_completed_leavesOnlyHome() {
        var stack = RouteStack(root: .start)
        stack.navigateFromStart(.home)

        #expect(stack == RouteStack(root: .home))
    }

    @Test func afterLogin_completed_clearsAllAndGoesHome() {
        var stack = RouteStack(root: .login)
        stack.navigateAfterLogin(.completed)

        #expect(stack == RouteStack(root: .home))
    }

    @Test func afterLogin_consentPending_stacksOnLogin() {
        var stack = RouteStack(root: .login)
        stack.navigateAfterLogin(.consentPending)

        #expect(stack == RouteStack(root: .login, path: [.serviceConsent]))
    }

    @Test func back_onRoot_staysSame() {
        var stack = RouteStack(root: .home)
        stack.back()

        #expect(stack == RouteStack(root: .home))
    }

    @Test func navigateOrReturn_newScreen_isPushed() {
        var stack = RouteStack(root: .home)
        stack.navigateOrReturn(.more)

        #expect(stack.path == [.more])
    }

    @Test func navigateOrReturn_screenInStack_returnsToIt() {
        var stack = RouteStack(root: .home, path: [.more, .basicInfoEdit])
        stack.navigateOrReturn(.more)

        #expect(stack.path == [.more])
    }

    @Test func navigateOrReturn_sameScreenWithOtherValues_returnsToIt() {
        var stack = RouteStack(root: .home, path: [.visitSummary(visitId: Sample.visitId), .medicationRegister])
        stack.navigateOrReturn(.visitSummary(visitId: Sample.otherVisitId))

        #expect(stack.path == [.visitSummary(visitId: Sample.visitId)])
    }

    @Test func navigateOrReturn_unnumberedScreenInStack_returnsToIt() {
        var stack = RouteStack(root: .home, path: [.envelopeCapture(bundleName: Sample.bundleName), .medicationConfirm()])
        stack.navigateOrReturn(.envelopeCapture(bundleName: Sample.bundleName, isRetake: true))

        #expect(stack.path == [.envelopeCapture(bundleName: Sample.bundleName)])
    }

    @Test func clearingAll_leavesOnlyNewScreen() {
        var stack = RouteStack(root: .home, path: [.more, .basicInfoEdit])
        stack.navigateClearingAll(.login)

        #expect(stack == RouteStack(root: .login))
    }

    @Test func toHome_whenHomeInStack_returnsToHome() {
        var stack = RouteStack(root: .home, path: [.visitList, .visitScheduleInput()])
        stack.navigateToHome()

        #expect(stack == RouteStack(root: .home))
    }

    @Test func toHome_afterSignup_clearsAll() {
        var stack = RouteStack(root: .login, path: [.basicInfoInput, .questionnaireChecklist])
        stack.navigateToHome()

        #expect(stack == RouteStack(root: .home))
    }

    @Test func isHomeInStack_onlyAfterSignup() {
        #expect(RouteStack(root: .home, path: [.questionnaireChecklist]).isHomeInStack)
        #expect(!RouteStack(root: .login, path: [.questionnaireChecklist]).isHomeInStack)
    }

    @Test func toChecklist_whenInStack_returnsToIt() {
        var stack = RouteStack(root: .login, path: [.basicInfoInput, .questionnaireChecklist, .surgery(), .hospitalization()])
        stack.navigateToQuestionnaireChecklist()

        #expect(stack.path == [.basicInfoInput, .questionnaireChecklist])
    }

    @Test func toChecklist_whenItemOpenedFromHealthCard_replacesItems() {
        var stack = RouteStack(root: .home, path: [.surgery(), .hospitalization()])
        stack.navigateToQuestionnaireChecklist()

        #expect(stack.path == [.questionnaireChecklist])
    }

    @Test func toStepDone_backGoesToChecklist() {
        var stack = RouteStack(root: .login, path: [.questionnaireChecklist, .diagnosedDisease(), .diseaseRecord()])
        stack.navigateToStepDone(.diagnosedDisease)

        #expect(stack.path == [.questionnaireChecklist, .questionnaireStepDone(item: .diagnosedDisease)])
        stack.back()
        #expect(stack.current == .questionnaireChecklist)
    }

    @Test func toStepDone_whenItemOpenedFromHealthCard_putsChecklistBelow() {
        var stack = RouteStack(root: .home, path: [.drugReaction()])
        stack.navigateToStepDone(.drugReaction)

        #expect(stack.path == [.questionnaireChecklist, .questionnaireStepDone(item: .drugReaction)])
    }

    @Test func toNextItem_isPutRightAboveChecklist() {
        var stack = RouteStack(root: .login, path: [.questionnaireChecklist, .questionnaireStepDone(item: .diagnosedDisease)])
        stack.navigateToQuestionnaireItemFromChecklist(.drugReaction())

        #expect(stack.path == [.questionnaireChecklist, .drugReaction()])
    }

    @Test func toVisitDone_backGoesHome() {
        var stack = RouteStack(root: .home, path: [.visitList, .visitSummary(visitId: Sample.visitId)])
        stack.navigateToVisitDone()

        #expect(stack.path == [.visitDone])
        stack.back()
        #expect(stack.current == .home)
    }

    @Test func replaceCurrent_backGoesToOpener() {
        var stack = RouteStack(root: .home, path: [.visitSelect, .visitScheduleInput(fromVisitSelect: true)])
        stack.replaceCurrent(.cheatSheet(visitId: Sample.visitId, isWritingAhead: false))

        #expect(stack.path == [.visitSelect, .cheatSheet(visitId: Sample.visitId, isWritingAhead: false)])
        stack.back()
        #expect(stack.current == .visitSelect)
    }

    @Test func replaceCurrent_onRoot_replacesRoot() {
        var stack = RouteStack(root: .login)
        stack.replaceCurrent(.home)

        #expect(stack == RouteStack(root: .home))
    }

    @Test func finishMedicationRegister_fromHome_returnsHome() {
        var stack = RouteStack(root: .home, path: [.medicationRegister])
        stack.finishMedicationRegister()

        #expect(stack.path == [.medicationRegisterDone(returnsHome: true)])
    }

    @Test func finishMedicationRegister_fromVisitSummary_returnsToIt() {
        let summary = ItdamRoute.visitSummary(visitId: Sample.visitId)
        var stack = RouteStack(root: .home, path: [summary, .medicationRegister])
        stack.finishMedicationRegister()

        #expect(stack.path == [summary, .medicationRegisterDone(returnsHome: false)])
        stack.back()
        #expect(stack.current == summary)
    }

    @Test func finishMedicationRegister_fromQuestionnaire_returnsWithoutDoneScreen() {
        var stack = RouteStack(root: .login, path: [.questionnaireChecklist, .currentMedication(editing: true), .medicationRegister])
        stack.finishMedicationRegister()

        #expect(stack.path == [.questionnaireChecklist, .currentMedication(editing: true)])
    }

    @Test func questionnaireItem_opensItsFirstScreen() {
        #expect(questionnaireItemRoute(.diagnosedDisease, editing: false) == .diagnosedDisease())
        #expect(questionnaireItemRoute(.drugReaction, editing: true) == .drugReaction(editing: true))
        #expect(questionnaireItemRoute(.surgeryHospitalization, editing: false) == .surgery())
        #expect(questionnaireItemRoute(.currentMedication, editing: true) == .currentMedication(editing: true))
    }
}

private enum Sample {
    static let visitId = "sample-visit"
    static let otherVisitId = "other-visit"
    static let bundleName = "가상 묶음"
}
