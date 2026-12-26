//
//  QuestionnaireItemText.swift
//  iosApp
//
//  Created by CHOI on 12/26/26.
//

import SharedLogic

extension QuestionnaireItem {
    /// 01-04 체크리스트의 항목 이름, 01-13 [이어서 작성] 버튼에도 사용
    var checklistName: String {
        switch self {
        case .drugReaction: "약 반응"
        case .surgeryHospitalization: "수술·입원 경험"
        case .currentMedication: "지금 먹고 있는 약"
        default: "진단받은 병"
        }
    }

    /// 01-04 항목 줄의 번호 붙은 이름, 예: "1. 진단받은 병"
    var numberedName: String { "\(Int(ordinal) + ItemNumber.first). \(checklistName)" }
}

extension QuestionnaireItemStatus {
    /// 01-04 항목 줄 아래의 상태 글
    var label: String {
        switch self {
        case .completed: "작성 완료"
        case .skipped: "건너뜀"
        default: "미응답"
        }
    }
}

private enum ItemNumber {
    static let first = 1
}
