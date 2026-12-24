//
//  SignupGraph.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SharedLogic
import SwiftUI

/// 01 가입 · 문진 묶음의 화면 이동
struct SignupGraph: View {
    let route: ItdamRoute
    @Environment(ItdamNavigator.self) private var navigator

    var body: some View {
        switch route {
        case .serviceConsent:
            ServiceConsentScreen(
                onSaved: { navigator.stack.navigateOrReturn(.basicInfoInput) },
                onBack: { navigator.stack.back() }
            )
        case .basicInfoInput:
            BasicInfoScreen(
                onSaved: { navigator.stack.navigateToQuestionnaireChecklist() },
                onBack: { navigator.stack.back() }
            )
        default: PlaceholderScreen(route: route, actions: actions)
        }
    }

    private var actions: [PlaceholderAction] {
        switch route {
        case .login: loginActions
        case .questionnaireChecklist: checklistActions
        case .diagnosedDisease(let editing):
            [PlaceholderAction(ButtonText.goNext, to: .diseaseRecord(editing: editing), condition: Condition.hasDisease)]
                + finishActions(.diagnosedDisease, editing: editing, condition: Condition.noDisease)
                + skipActions(to: [.drugReaction, .surgeryHospitalization, .currentMedication])
        case .diseaseRecord(let editing):
            [yearPickerAction(ButtonText.diagnosedYear)] + finishActions(.diagnosedDisease, editing: editing)
        case .drugReaction(let editing):
            finishActions(.drugReaction, editing: editing) + skipActions(to: [.surgeryHospitalization, .currentMedication])
        case .surgery(let editing):
            [yearPickerAction(ButtonText.surgeryYear), PlaceholderAction(ButtonText.goNext, to: .hospitalization(editing: editing))]
                + skipActions(to: [.currentMedication])
        case .hospitalization(let editing):
            [yearPickerAction(ButtonText.hospitalizationYear), PlaceholderAction(ButtonText.goNext, to: .medicalDevice(editing: editing))]
                + skipActions(to: [.currentMedication])
        case .medicalDevice(let editing):
            [yearPickerAction(ButtonText.deviceYear)] + finishActions(.surgeryHospitalization, editing: editing)
                + skipActions(to: [.currentMedication])
        case .currentMedication(let editing):
            [
                PlaceholderAction(ButtonText.addMedication, to: .medicationRegister),
                PlaceholderAction(ButtonText.editMedication, to: .medicationConfirm(editingBundleId: PlaceholderSample.bundleId)),
            ] + finishActions(.currentMedication, editing: editing) + skipActions(to: [])
        case .questionnaireStepDone(let item): stepDoneActions(finished: item)
        default: []
        }
    }

    private var loginActions: [PlaceholderAction] {
        [
            PlaceholderAction(ButtonText.login, to: .serviceConsent, condition: Condition.consentPending) {
                $0.stack.navigateAfterLogin(.consentPending)
            },
            PlaceholderAction(ButtonText.login, to: .basicInfoInput, condition: Condition.basicInfoPending) {
                $0.stack.navigateAfterLogin(.basicInfoPending)
            },
            PlaceholderAction(ButtonText.login, to: .home, condition: Condition.signupCompleted) { $0.navigateToHome() },
        ]
    }

    /// 홈이 쌓여 있으면 가입을 마친 뒤 05-01 건강 카드에서 들어온 것이라 시트가 펼쳐진 홈으로 이동
    private var checklistActions: [PlaceholderAction] {
        let isAfterSignup = navigator.stack.isHomeInStack
        return questionnaireItems.map { PlaceholderAction($0.text, to: questionnaireItemRoute($0.item, editing: false)) }
            + questionnaireItems.map {
                PlaceholderAction($0.text, to: questionnaireItemRoute($0.item, editing: true), condition: Condition.answered)
            }
            + [
                PlaceholderAction(ButtonText.home, to: .home, condition: isAfterSignup ? Condition.fromHealthCard : Condition.duringSignup)
                {
                    $0.navigateToHome(healthCardExpanded: isAfterSignup)
                }
            ]
    }

    private func stepDoneActions(finished: QuestionnaireItem) -> [PlaceholderAction] {
        questionnaireItems.filter { $0.item != finished }.map { nextItemAction(ButtonText.continueWriting, $0.item) }
            + [
                PlaceholderAction(ButtonText.backToChecklist, to: .questionnaireChecklist) {
                    $0.stack.navigateToQuestionnaireChecklist()
                }
            ]
    }

    /// 문진 항목을 마친 뒤 이동, 처음 마쳤으면 01-13 단계 완료, 수정이면 01-04 문진 체크리스트
    private func finishActions(_ item: QuestionnaireItem, editing: Bool, condition: String? = nil) -> [PlaceholderAction] {
        if editing {
            [
                PlaceholderAction(ButtonText.goNext, to: .questionnaireChecklist, condition: condition) {
                    $0.stack.navigateToQuestionnaireChecklist()
                }
            ]
        } else {
            [
                PlaceholderAction(ButtonText.goNext, to: .questionnaireStepDone(item: item), condition: condition) {
                    $0.stack.navigateToStepDone(item)
                }
            ]
        }
    }

    /// [건너뛰기]의 경우별 이동, 뒤 번호의 미응답 항목으로 가고 남은 항목이 없으면 01-04
    private func skipActions(to laterItems: [QuestionnaireItem]) -> [PlaceholderAction] {
        laterItems.map { nextItemAction(ButtonText.skip, $0) }
            + [
                PlaceholderAction(ButtonText.skip, to: .questionnaireChecklist, condition: Condition.noUnanswered) {
                    $0.stack.navigateToQuestionnaireChecklist()
                }
            ]
    }

    private func nextItemAction(_ text: String, _ item: QuestionnaireItem) -> PlaceholderAction {
        let next = questionnaireItemRoute(item, editing: false)
        return PlaceholderAction(text, to: next, condition: Condition.nextUnanswered) {
            $0.stack.navigateToQuestionnaireItemFromChecklist(next)
        }
    }

    private func yearPickerAction(_ text: String) -> PlaceholderAction {
        PlaceholderAction(text, sheet: PlaceholderSheet(info: .yearPickerSheet))
    }
}

/// 01-04 문진 체크리스트의 네 항목, 05-01 건강 카드의 미응답 안내에도 사용
let questionnaireItems: [(item: QuestionnaireItem, text: String)] = [
    (.diagnosedDisease, ButtonText.diagnosedDisease),
    (.drugReaction, ButtonText.drugReaction),
    (.surgeryHospitalization, ButtonText.surgeryHospitalization),
    (.currentMedication, ButtonText.currentMedication),
]

private enum ButtonText {
    static let login = "Google · 카카오로 계속하기"
    static let goNext = "다음으로"
    static let skip = "건너뛰기"
    static let home = "나중에 마저 입력하기 · 홈으로"
    static let diagnosedDisease = "1. 진단받은 병"
    static let drugReaction = "2. 약 반응"
    static let surgeryHospitalization = "3. 수술·입원 경험"
    static let currentMedication = "4. 지금 먹는 약"
    static let diagnosedYear = "진단 시기"
    static let surgeryYear = "수술 연도"
    static let hospitalizationYear = "입원 연도"
    static let deviceYear = "넣은 연도"
    static let addMedication = "약 추가하기"
    static let editMedication = "약 내용 수정"
    static let continueWriting = "이어서 작성"
    static let backToChecklist = "체크리스트로 돌아가기"
}

private enum Condition {
    static let consentPending = "처음 가입 · 동의 전 계정"
    static let basicInfoPending = "기본 정보 입력 전 계정"
    static let signupCompleted = "가입을 마친 계정"
    static let answered = "작성 완료 항목을 수정할 때"
    static let duringSignup = "가입할 때"
    static let fromHealthCard = "건강 카드에서 들어왔을 때"
    static let hasDisease = "있어요 · 병을 골랐을 때"
    static let noDisease = "없어요"
    static let nextUnanswered = "다음 미응답 항목일 때"
    static let noUnanswered = "남은 미응답 항목이 없을 때"
}
