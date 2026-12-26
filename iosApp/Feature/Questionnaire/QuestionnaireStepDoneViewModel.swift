//
//  QuestionnaireStepDoneViewModel.swift
//  iosApp
//
//  Created by CHOI on 12/26/26.
//

import Observation
import SharedLogic

/// 01-13에 보여 줄 문진 진행 상황
struct QuestionnaireProgress: Equatable {
    /// 입력을 마친 항목 수, 건너뛴 항목도 포함
    let answeredCount: Int
    /// 이어서 작성할 미응답 항목, 모두 답했으면 nil
    let nextItem: QuestionnaireItem?
}

/// 01-13 단계 완료, 항목 상태를 조회해 입력 완료 수와 다음 미응답 항목 결정
@MainActor
@Observable
final class QuestionnaireStepDoneViewModel {
    private(set) var state = LoadState<QuestionnaireProgress>.loading
    let finishedItem: QuestionnaireItem

    private let statusLoader: QuestionnaireStatusLoader

    init(statusLoader: QuestionnaireStatusLoader, finishedItem: QuestionnaireItem) {
        self.statusLoader = statusLoader
        self.finishedItem = finishedItem
    }

    /// `finishedItem`을 마친 뒤의 항목 상태 조회, 다음 항목은 뒤 번호의 미응답 항목부터 탐색
    func load() async {
        if state.value == nil { state = .loading }
        do {
            let statuses = try await statusLoader.load().toResult([QuestionnaireItem: QuestionnaireItemStatus].self).get()
            state = .loaded(
                QuestionnaireProgress(
                    answeredCount: Int(QuestionnaireRulesKt.countAnsweredItems(statuses: statuses)),
                    nextItem: QuestionnaireRulesKt.findNextUnansweredItem(statuses: statuses, item: finishedItem)
                )
            )
        } catch {
            state = .failed
        }
    }
}
