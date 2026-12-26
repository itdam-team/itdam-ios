//
//  QuestionnaireChecklistViewModel.swift
//  iosApp
//
//  Created by CHOI on 12/26/26.
//

import Observation
import SharedLogic

/// 01-04에 보여 줄 문진 항목과 상태, 상태를 받지 못한 항목은 미응답
struct QuestionnaireChecklist: Equatable {
    let items: [QuestionnaireItem]
    let statuses: [QuestionnaireItem: QuestionnaireItemStatus]

    /// 보여 주는 항목 가운데 미응답이 있는지 여부, 없으면 아래 버튼이 [홈으로]
    var hasUnanswered: Bool { items.contains { status(of: $0) == .unanswered } }

    func status(of item: QuestionnaireItem) -> QuestionnaireItemStatus { statuses[item] ?? .unanswered }
}

/// 01-04 문진 체크리스트, 문진 항목의 상태 조회
///
/// `isAfterSignup`이면 지금 먹는 약을 제외, 가입 뒤에 먹는 약은 04-02에서 수정
@MainActor
@Observable
final class QuestionnaireChecklistViewModel {
    private(set) var state = LoadState<QuestionnaireChecklist>.loading
    let isAfterSignup: Bool

    private let statusLoader: QuestionnaireStatusLoader

    init(statusLoader: QuestionnaireStatusLoader, isAfterSignup: Bool) {
        self.statusLoader = statusLoader
        self.isAfterSignup = isAfterSignup
    }

    /// 항목 상태 조회, 항목 화면에서 돌아왔을 때도 반영되도록 화면에 들어올 때마다 호출
    ///
    /// 이미 불러온 목록이 있으면 다시 조회하는 동안과 조회에 실패했을 때도 그대로 유지
    func load() async {
        if state.value == nil { state = .loading }
        do {
            let statuses = try await statusLoader.load().toResult([QuestionnaireItem: QuestionnaireItemStatus].self).get()
            // 화면을 떠나 취소돼도 공유 로직의 조회는 끝까지 진행되므로, 늦게 온 결과가 새 상태를 덮지 않도록 버림
            guard !Task.isCancelled else { return }
            state = .loaded(QuestionnaireChecklist(items: items, statuses: statuses))
        } catch {
            guard !Task.isCancelled, state.value == nil else { return }
            state = .failed
        }
    }

    private var items: [QuestionnaireItem] {
        QuestionnaireItem.entries.filter { !(isAfterSignup && $0 == .currentMedication) }
    }
}
