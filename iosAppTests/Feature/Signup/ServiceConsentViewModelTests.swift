//
//  ServiceConsentViewModelTests.swift
//  iosApp
//
//  Created by CHOI on 12/24/26.
//

import SharedLogic
import Testing

@testable import Itdam

/// 서비스 이용 동의의 체크와 저장, 시트 닫기를 확인하는 단위 테스트
@MainActor
struct ServiceConsentViewModelTests {
    private let repository = StubSignupRepository()

    @Test func uncheckedTerm_cannotSubmit() async {
        let viewModel = makeViewModel(agreed: Array(ConsentTerm.allCases.dropLast()))

        #expect(!viewModel.canSubmit)
        #expect(await viewModel.submit() == nil)
        #expect(repository.savedConsents.isEmpty)
    }

    @Test func everyTermChecked_checksAgreeAll() {
        let viewModel = makeViewModel(agreed: ConsentTerm.allCases)

        #expect(viewModel.isAllAgreed)
        #expect(viewModel.canSubmit)
    }

    @Test func toggleAll_checksRemainingTermsThenClears() {
        let viewModel = makeViewModel(agreed: [.termsOfService])

        viewModel.toggleAll()
        #expect(viewModel.agreedTerms == Set(ConsentTerm.allCases))

        viewModel.toggleAll()
        #expect(viewModel.agreedTerms.isEmpty)
    }

    @Test func toggleTermAgain_unchecksIt() {
        let viewModel = makeViewModel(agreed: [.privacyPolicy, .privacyPolicy])

        #expect(viewModel.agreedTerms.isEmpty)
    }

    @Test func closeSheet_keepsCheckedTermsWithoutSaving() {
        let viewModel = makeViewModel(agreed: [.healthInformation])

        viewModel.closeConsentSheet()

        #expect(!viewModel.isConsentSheetOpen)
        #expect(viewModel.agreedTerms == [.healthInformation])
        #expect(repository.savedConsents.isEmpty)
    }

    @Test func submitSucceeds_savesConsentAndClosesSheet() async {
        let viewModel = makeViewModel(agreed: ConsentTerm.allCases)

        #expect(await viewModel.submit() == true)
        #expect(repository.savedConsents.map(\.isAllRequiredAgreed) == [true])
        #expect(!viewModel.isConsentSheetOpen)
        #expect(!viewModel.isSaving)
    }

    @Test func submitFails_keepsSheetAndAllowsRetry() async {
        let viewModel = makeViewModel(agreed: ConsentTerm.allCases)

        repository.result = StubSignupRepository.networkError
        #expect(await viewModel.submit() == false)
        #expect(viewModel.isConsentSheetOpen)
        #expect(viewModel.canSubmit)

        repository.result = StubSignupRepository.success
        #expect(await viewModel.submit() == true)
    }

    @Test func whileSaving_ignoresCloseAndSecondSubmit() async {
        let viewModel = makeViewModel(agreed: ConsentTerm.allCases)
        repository.duringSave = {
            viewModel.closeConsentSheet()
            #expect(viewModel.isConsentSheetOpen)
            #expect(!viewModel.canSubmit)
            #expect(await viewModel.submit() == nil)
        }

        #expect(await viewModel.submit() == true)
        #expect(repository.savedConsents.count == 1)
    }

    /// 동의 시트를 열고 `agreed`를 차례로 누른 상태
    private func makeViewModel(agreed: [ConsentTerm]) -> ServiceConsentViewModel {
        let viewModel = ServiceConsentViewModel(signupRepository: repository)
        viewModel.openConsentSheet()
        agreed.forEach(viewModel.toggleTerm)
        return viewModel
    }
}
