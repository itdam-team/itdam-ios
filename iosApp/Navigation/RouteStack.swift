//
//  RouteStack.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SharedLogic

// 끝 밀기와 뒤로 버튼은 모두 맨 위 화면 하나만 걷어 내므로, 돌아갈 곳이 따로 정해진 화면은 열 때 아래에 쌓인 화면을 미리 정리
// 임시 - 화면정의서에 나머지 뒤로 규칙이 나오면 교체, 정해지지 않은 화면은 아래 규칙 사용
// - 시작 화면 → 첫 화면, 로그인 · 가입 완료 → 홈, 로그아웃 · 탈퇴 → 로그인은 쌓인 화면을 모두 제거
// - 가려는 화면이 이미 쌓여 있으면 새로 쌓지 않고 그 화면까지 되돌아가기
// - 01-13은 01-04 바로 위에, 03-10은 홈 바로 위에 쌓아 뒤로 가면 01-04 · 홈
// - 그 밖은 들어온 화면으로 이동

/// 쌓인 화면 목록과 이동 규칙, `path`는 끝 밀기로도 줄어들어 NavigationStack과 함께 사용
struct RouteStack: Equatable {
    private(set) var root: ItdamRoute
    var path: [ItdamRoute] = []

    /// 지금 보이는 화면
    var current: ItdamRoute { path.last ?? root }

    /// 홈이 쌓여 있는지 여부, 01-04 문진 체크리스트를 가입을 마친 뒤 연 것인지 구분할 때 사용
    var isHomeInStack: Bool { contains(.home) }

    /// 맨 위 화면 하나를 걷어 내고 바로 아래 화면으로 이동
    mutating func back() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    /// 쌓인 화면을 모두 지우고 `route`로 이동, 뒤로 돌아올 곳 없음
    mutating func navigateClearingAll(_ route: ItdamRoute) {
        root = route
        path = []
    }

    /// 시작 화면에서 첫 화면으로 이동, 01-02 · 01-03이면 뒤로 가서 01-01에 닿도록 아래에 01-01 배치
    mutating func navigateFromStart(_ route: ItdamRoute) {
        if route == .serviceConsent || route == .basicInfoInput {
            navigateClearingAll(.login)
            path = [route]
        } else {
            navigateClearingAll(route)
        }
    }

    /// 01-01 로그인을 마친 뒤 가입 단계에 맞는 화면으로 이동
    ///
    /// 가입을 마친 계정은 쌓인 화면을 모두 지우고 홈으로, 그 밖은 01-01 위에 01-02 · 01-03을 추가
    mutating func navigateAfterLogin(_ stage: SignupStage) {
        if stage == .completed {
            navigateToHome()
        } else {
            navigateOrReturn(startRoute(for: stage))
        }
    }

    /// 같은 화면이 이미 쌓여 있으면 전달하는 값과 관계없이 그 화면까지 되돌아가고, 없으면 새로 추가
    mutating func navigateOrReturn(_ route: ItdamRoute) {
        if !popTo(route) { path.append(route) }
    }

    /// 홈이 쌓여 있으면 홈까지 되돌아가고, 가입을 막 마쳐 홈이 없으면 쌓인 화면을 모두 지우고 홈으로 이동
    mutating func navigateToHome() {
        if !popTo(.home) { navigateClearingAll(.home) }
    }

    /// 01-04 문진 체크리스트로 이동
    ///
    /// 05-01에서 문진 항목으로 바로 들어와 01-04가 없으면 문진 항목 · 01-13을 지우고 01-04를 추가, 뒤로 가면 문진을 연 화면으로 이동
    mutating func navigateToQuestionnaireChecklist() {
        if popTo(.questionnaireChecklist) { return }
        while path.last?.isQuestionnaire == true { path.removeLast() }
        path.append(.questionnaireChecklist)
    }

    /// 01-13 [이어서 작성] · [건너뛰기]로 다음 문진 항목을 01-04 바로 위에 추가, 뒤로 가면 01-04
    mutating func navigateToQuestionnaireItemFromChecklist(_ route: ItdamRoute) {
        navigateToQuestionnaireChecklist()
        path.append(route)
    }

    /// 01-13 단계 완료로 이동, 저장을 마친 문진 항목으로 돌아가지 않도록 01-04 바로 위에 추가
    mutating func navigateToStepDone(_ item: QuestionnaireItem) {
        navigateToQuestionnaireItemFromChecklist(.questionnaireStepDone(item: item))
    }

    /// 03-10 완료로 이동, 저장을 마친 03-09로 돌아가지 않도록 홈 바로 위에 추가
    mutating func navigateToVisitDone() {
        navigateToHome()
        path.append(.visitDone)
    }

    /// 지금 화면을 `route`로 교체, 뒤로 가면 지금 화면이 들어온 화면으로 이동
    mutating func replaceCurrent(_ route: ItdamRoute) {
        if path.isEmpty {
            root = route
        } else {
            path[path.count - 1] = route
        }
    }

    /// 04-04 [다음으로], 04-07 등록 완료가 04-04를 대신해 뒤로 가면 약 등록을 연 화면으로 이동
    ///
    /// 01-12 문진에서 들어온 등록은 04-07 없이 01-12로 이동
    mutating func finishMedicationRegister() {
        let opener = path.dropLast().last ?? root
        if opener.isSameScreen(as: .currentMedication()) {
            back()
        } else {
            replaceCurrent(.medicationRegisterDone(returnsHome: opener == .home))
        }
    }

    private func contains(_ route: ItdamRoute) -> Bool {
        root.isSameScreen(as: route) || path.contains { $0.isSameScreen(as: route) }
    }

    /// 쌓여 있는 `route`까지 되돌아가기, 쌓여 있지 않으면 그대로 두고 false
    private mutating func popTo(_ route: ItdamRoute) -> Bool {
        if let index = path.lastIndex(where: { $0.isSameScreen(as: route) }) {
            path.removeSubrange((index + 1)...)
            return true
        }
        guard root.isSameScreen(as: route) else { return false }
        path = []
        return true
    }
}

extension ItdamRoute {
    /// 01-04에서 들어가는 문진 항목 화면과 01-13 단계 완료인지 여부
    fileprivate var isQuestionnaire: Bool {
        switch self {
        case .diagnosedDisease, .diseaseRecord, .drugReaction, .surgery, .hospitalization, .medicalDevice, .currentMedication,
            .questionnaireStepDone:
            true
        default: false
        }
    }
}

/// 문진 항목의 첫 화면, `editing`이면 작성 완료 항목의 수정 상태
func questionnaireItemRoute(_ item: QuestionnaireItem, editing: Bool) -> ItdamRoute {
    switch item {
    case .drugReaction: .drugReaction(editing: editing)
    case .surgeryHospitalization: .surgery(editing: editing)
    case .currentMedication: .currentMedication(editing: editing)
    default: .diagnosedDisease(editing: editing)
    }
}
