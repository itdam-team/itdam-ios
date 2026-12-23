//
//  MedicationGraph.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SwiftUI

/// 04 복약 · 약 등록 묶음의 화면 이동
struct MedicationGraph: View {
    let route: ItdamRoute

    var body: some View {
        PlaceholderScreen(route: route, actions: actions)
    }

    private var actions: [PlaceholderAction] {
        switch route {
        case .medicationRecord:
            [
                PlaceholderAction(ButtonText.listTab, to: .medicationList) { $0.switchMedicationTab(.medicationList) },
                PlaceholderAction(ButtonText.add, to: .medicationRegister),
            ] + medicationCheckActions
        case .medicationList:
            [
                PlaceholderAction(ButtonText.recordTab, to: .medicationRecord) { $0.switchMedicationTab(.medicationRecord) },
                PlaceholderAction(ButtonText.edit, to: .medicationConfirm(editingBundleId: PlaceholderSample.bundleId)),
                PlaceholderAction(ButtonText.add, to: .medicationRegister),
            ]
        case .medicationRegister: registerActions
        case .envelopeCapture(let bundleName, let isRetake): captureActions(bundleName: bundleName, isRetake: isRetake)
        case .medicationConfirm(let bundleName, let editingBundleId, _):
            confirmActions(bundleName: bundleName, isEditing: editingBundleId != nil)
        case .medicationRegisterDone(let returnsHome):
            [
                returnsHome
                    ? PlaceholderAction(ButtonText.home, to: .home) { $0.navigateToHome() }
                    : PlaceholderAction(ButtonText.confirm) { $0.stack.back() }
            ]
        default: []
        }
    }

    private var registerActions: [PlaceholderAction] {
        let bundleName = PlaceholderSample.bundleName
        return [
            PlaceholderAction(ButtonText.capture, to: .envelopeCapture(bundleName: bundleName)),
            PlaceholderAction(ButtonText.enterDirectly, to: .medicationConfirm(bundleName: bundleName)),
            PlaceholderAction(ButtonText.edit, to: .medicationConfirm(editingBundleId: PlaceholderSample.bundleId)),
            PlaceholderAction(ButtonText.next) { $0.stack.finishMedicationRegister() },
        ]
    }

    /// 촬영을 마치면 04-05가 촬영 화면을 대신하고, 다시 촬영하는 중이면 고치던 04-05로 이동
    private func captureActions(bundleName: String, isRetake: Bool) -> [PlaceholderAction] {
        [
            (ButtonText.finishCapture, ItdamRoute.medicationConfirm(bundleName: bundleName, fromPhoto: true)),
            (ButtonText.enterDirectly, ItdamRoute.medicationConfirm(bundleName: bundleName)),
        ].map { text, confirm in
            PlaceholderAction(text, to: confirm) {
                if isRetake { $0.stack.back() } else { $0.stack.replaceCurrent(confirm) }
            }
        }
    }

    /// 저장하거나 지우면 04-05를 연 화면으로 이동
    private func confirmActions(bundleName: String?, isEditing: Bool) -> [PlaceholderAction] {
        let deleteAction = PlaceholderAction(ButtonText.delete) { $0.stack.back() }
        return [
            PlaceholderAction(ButtonText.editMedication, sheet: PlaceholderSheet(info: .medicationEditSheet)),
            PlaceholderAction(
                ButtonText.retake, to: .envelopeCapture(bundleName: bundleName ?? PlaceholderSample.bundleName, isRetake: true)),
            PlaceholderAction(ButtonText.save) { $0.stack.back() },
        ] + (isEditing ? [deleteAction] : [])
    }
}

private enum ButtonText {
    static let listTab = "먹는 약 탭"
    static let recordTab = "복약 기록 탭"
    static let add = "약 추가하기"
    static let edit = "약 내용 수정"
    static let capture = "약봉투 사진으로 등록"
    static let enterDirectly = "직접 입력"
    static let next = "다음으로"
    static let finishCapture = "촬영 완료"
    static let editMedication = "약 추가하기 · 수정하기"
    static let retake = "다시 촬영하기"
    static let save = "저장하기"
    static let delete = "약봉투 삭제"
    static let home = "홈으로"
    static let confirm = "확인"
}
