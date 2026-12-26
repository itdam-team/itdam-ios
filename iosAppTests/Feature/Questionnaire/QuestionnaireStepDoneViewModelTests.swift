//
//  QuestionnaireStepDoneViewModelTests.swift
//  iosApp
//
//  Created by CHOI on 12/26/26.
//

import SharedLogic
import Testing

@testable import Itdam

/// 단계 완료의 입력 완료 수와 다음 항목, 조회 실패를 확인하는 단위 테스트
@MainActor
struct QuestionnaireStepDoneViewModelTests {
    private let repository = StubQuestionnaireRepository()

    @Test func laterItemUnanswered_continuesWithNextNumber() async {
        repository.itemStatuses = StubQuestionnaireRepository.success([.drugReaction: .completed])

        #expect(await loadedState(finished: .drugReaction) == progress(answered: 1, next: .surgeryHospitalization))
    }

    @Test func onlyEarlierItemUnanswered_continuesWithEarlierItem() async {
        repository.itemStatuses = StubQuestionnaireRepository.success([
            .drugReaction: .completed, .surgeryHospitalization: .completed, .currentMedication: .skipped,
        ])

        #expect(await loadedState(finished: .surgeryHospitalization) == progress(answered: 3, next: .diagnosedDisease))
    }

    @Test func everyItemAnswered_hasNoNextItem() async {
        repository.itemStatuses = StubQuestionnaireRepository.success([
            .diagnosedDisease: .completed, .drugReaction: .skipped, .surgeryHospitalization: .completed, .currentMedication: .skipped,
        ])

        #expect(await loadedState(finished: .diagnosedDisease) == progress(answered: 4, next: nil))
    }

    @Test func loadFails_showsFailureThenRetrySucceeds() async {
        repository.itemStatuses = StubQuestionnaireRepository.networkError
        let viewModel = QuestionnaireStepDoneViewModel(statusLoader: .stub(repository), finishedItem: .diagnosedDisease)

        await viewModel.load()
        #expect(viewModel.state == .failed)

        repository.itemStatuses = StubQuestionnaireRepository.success([.diagnosedDisease: .completed])
        repository.duringLoad = { #expect(viewModel.state == .loading) }
        await viewModel.load()
        #expect(viewModel.state == progress(answered: 1, next: .drugReaction))
    }

    private func loadedState(finished item: QuestionnaireItem) async -> LoadState<QuestionnaireProgress> {
        let viewModel = QuestionnaireStepDoneViewModel(statusLoader: .stub(repository), finishedItem: item)
        await viewModel.load()
        return viewModel.state
    }

    private func progress(answered: Int, next: QuestionnaireItem?) -> LoadState<QuestionnaireProgress> {
        .loaded(QuestionnaireProgress(answeredCount: answered, nextItem: next))
    }
}
