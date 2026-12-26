//
//  QuestionnaireChecklistViewModelTests.swift
//  iosApp
//
//  Created by CHOI on 12/26/26.
//

import SharedLogic
import Testing

@testable import Itdam

/// 문진 체크리스트의 항목 상태 조회와 실패, 다시 조회를 확인하는 단위 테스트
@MainActor
struct QuestionnaireChecklistViewModelTests {
    private let repository = StubQuestionnaireRepository()

    @Test func load_showsEveryItemWithStatus() async throws {
        repository.itemStatuses = StubQuestionnaireRepository.success([.diagnosedDisease: .completed, .drugReaction: .skipped])
        let viewModel = makeViewModel()

        await viewModel.load()

        let checklist = try #require(viewModel.state.value)
        #expect(checklist.items == [.diagnosedDisease, .drugReaction, .surgeryHospitalization, .currentMedication])
        #expect(checklist.status(of: .diagnosedDisease) == .completed)
        #expect(checklist.status(of: .drugReaction) == .skipped)
        #expect(checklist.status(of: .surgeryHospitalization) == .unanswered)
        #expect(checklist.hasUnanswered)
    }

    @Test func everyItemAnswered_hasNoUnanswered() async throws {
        repository.itemStatuses = StubQuestionnaireRepository.success([
            .diagnosedDisease: .completed, .drugReaction: .skipped, .surgeryHospitalization: .completed, .currentMedication: .skipped,
        ])
        let viewModel = makeViewModel()

        await viewModel.load()

        #expect(try #require(viewModel.state.value).hasUnanswered == false)
    }

    @Test func afterSignup_excludesCurrentMedication() async throws {
        repository.itemStatuses = StubQuestionnaireRepository.success([
            .diagnosedDisease: .completed, .drugReaction: .completed, .surgeryHospitalization: .completed,
        ])
        let viewModel = makeViewModel(isAfterSignup: true)

        await viewModel.load()

        let checklist = try #require(viewModel.state.value)
        #expect(!checklist.items.contains(.currentMedication))
        #expect(!checklist.hasUnanswered)
    }

    @Test func loadFails_showsFailureThenRetrySucceeds() async {
        repository.itemStatuses = StubQuestionnaireRepository.networkError
        let viewModel = makeViewModel()

        await viewModel.load()
        #expect(viewModel.state == .failed)

        repository.itemStatuses = StubQuestionnaireRepository.success([:])
        repository.duringLoad = { #expect(viewModel.state == .loading) }
        await viewModel.load()
        #expect(viewModel.state.value != nil)
    }

    @Test func loadAgain_keepsListUntilNewStatusArrives() async throws {
        let viewModel = makeViewModel()
        await viewModel.load()

        repository.itemStatuses = StubQuestionnaireRepository.success([.drugReaction: .completed])
        repository.duringLoad = { #expect(viewModel.state.value?.status(of: .drugReaction) == .unanswered) }
        await viewModel.load()

        #expect(try #require(viewModel.state.value).status(of: .drugReaction) == .completed)
    }

    @Test func reloadFails_keepsLoadedList() async throws {
        repository.itemStatuses = StubQuestionnaireRepository.success([.drugReaction: .completed])
        let viewModel = makeViewModel()
        await viewModel.load()

        repository.itemStatuses = StubQuestionnaireRepository.networkError
        await viewModel.load()

        #expect(try #require(viewModel.state.value).status(of: .drugReaction) == .completed)
    }

    @Test func cancelledLoad_doesNotOverwriteList() async throws {
        let viewModel = makeViewModel()
        await viewModel.load()

        repository.itemStatuses = StubQuestionnaireRepository.success([.drugReaction: .completed])
        await loadCancelledMidway(viewModel)

        #expect(try #require(viewModel.state.value).status(of: .drugReaction) == .unanswered)
    }

    @Test func cancelledFirstLoadFails_doesNotShowFailure() async {
        repository.itemStatuses = StubQuestionnaireRepository.networkError
        let viewModel = makeViewModel()

        await loadCancelledMidway(viewModel)

        #expect(viewModel.state == .loading)
    }

    /// 조회하는 도중에 화면을 떠난 상황, 조회는 취소되지만 결과는 뒤늦게 도착
    private func loadCancelledMidway(_ viewModel: QuestionnaireChecklistViewModel) async {
        let loading = Task { await viewModel.load() }
        repository.duringLoad = { loading.cancel() }
        await loading.value
    }

    private func makeViewModel(isAfterSignup: Bool = false) -> QuestionnaireChecklistViewModel {
        QuestionnaireChecklistViewModel(statusLoader: .stub(repository), isAfterSignup: isAfterSignup)
    }
}
