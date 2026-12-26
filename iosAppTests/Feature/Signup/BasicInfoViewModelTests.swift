//
//  BasicInfoViewModelTests.swift
//  iosApp
//
//  Created by CHOI on 12/24/26.
//

import Foundation
import SharedLogic
import Testing

@testable import Itdam

/// 기본 정보의 필수 칸, 날짜 제한, 나가기 확인, 저장을 확인하는 단위 테스트
@MainActor
struct BasicInfoViewModelTests {
    private let repository = StubSignupRepository()

    @Test func requiredFieldsFilled_canSubmitWithoutBloodType() {
        #expect(makeFilledViewModel().canSubmit)
    }

    @Test(arguments: ["", "   "])
    func blankName_cannotSubmit(name: String) async {
        let viewModel = makeFilledViewModel()
        viewModel.name = name

        #expect(!viewModel.canSubmit)
        #expect(await viewModel.submit() == nil)
        #expect(repository.savedInfos.isEmpty)
    }

    @Test func missingBirthDateOrGender_cannotSubmit() {
        let withoutBirthDate = makeViewModel()
        withoutBirthDate.name = Sample.name
        withoutBirthDate.selectGender(.female)
        let withoutGender = makeViewModel()
        withoutGender.name = Sample.name
        withoutGender.selectBirthDate(Sample.birthDate)

        #expect(!withoutBirthDate.canSubmit)
        #expect(!withoutGender.canSubmit)
    }

    @Test func dateAfterToday_isIgnoredAndTodayIsAccepted() {
        let viewModel = makeViewModel()
        viewModel.isCalendarOpen = true

        viewModel.selectBirthDate(.from(tomorrow(of: viewModel.today)))
        #expect(viewModel.form.birthDate == nil)
        #expect(viewModel.isCalendarOpen)

        viewModel.selectBirthDate(viewModel.today)
        #expect(viewModel.form.birthDate == viewModel.today)
        #expect(!viewModel.isCalendarOpen)
    }

    @Test func bloodTypeSelectedAgain_isCleared() {
        let viewModel = makeViewModel()

        viewModel.toggleAboBloodType(.o)
        viewModel.toggleRhType(.positive)
        #expect(viewModel.form.aboBloodType == .o)
        #expect(viewModel.form.rhType == .positive)

        viewModel.toggleAboBloodType(.o)
        viewModel.toggleRhType(.positive)
        #expect(viewModel.form.aboBloodType == nil)
        #expect(viewModel.form.rhType == nil)
    }

    @Test func leaveWithoutInput_doesNotAsk() {
        let viewModel = makeViewModel()

        #expect(!viewModel.requestLeave())
        #expect(!viewModel.isLeaveDialogOpen)
    }

    @Test func leaveWithInput_asksBeforeLeaving() {
        let viewModel = makeViewModel()
        viewModel.toggleRhType(.negative)

        #expect(viewModel.requestLeave())
        #expect(viewModel.isLeaveDialogOpen)
    }

    @Test func submitSucceeds_savesTrimmedNameAndChoices() async throws {
        let viewModel = makeFilledViewModel()
        viewModel.name = " \(Sample.name) "
        viewModel.toggleAboBloodType(.ab)

        #expect(await viewModel.submit() == true)
        let saved = try #require(repository.savedInfos.first)
        #expect(saved.name == Sample.name)
        #expect(saved.birthDate == Sample.birthDate)
        #expect(saved.gender == .female)
        #expect(saved.aboBloodType == .ab)
        #expect(saved.rhType == nil)
    }

    @Test func submitFails_keepsInputAndAllowsRetry() async {
        let viewModel = makeFilledViewModel()

        repository.result = StubSignupRepository.networkError
        #expect(await viewModel.submit() == false)
        #expect(viewModel.name == Sample.name)
        #expect(viewModel.canSubmit)

        repository.result = StubSignupRepository.success
        #expect(await viewModel.submit() == true)
    }

    @Test func whileSaving_ignoresSecondSubmit() async {
        let viewModel = makeFilledViewModel()
        repository.duringSave = {
            #expect(!viewModel.canSubmit)
            #expect(await viewModel.submit() == nil)
        }

        #expect(await viewModel.submit() == true)
        #expect(repository.savedInfos.count == 1)
    }

    @Test func leaveWhileSaving_staysWithoutAsking() async {
        let viewModel = makeFilledViewModel()
        repository.duringSave = {
            #expect(viewModel.requestLeave())
            #expect(!viewModel.isLeaveDialogOpen)
        }

        #expect(await viewModel.submit() == true)
    }

    @Test func leaveAfterSaveFails_asksAgain() async {
        let viewModel = makeFilledViewModel()
        repository.result = StubSignupRepository.networkError

        #expect(await viewModel.submit() == false)
        #expect(viewModel.requestLeave())
        #expect(viewModel.isLeaveDialogOpen)
    }

    @Test func inputWhileSaving_isIgnored() async {
        let viewModel = makeFilledViewModel()
        let submitted = viewModel.form
        repository.duringSave = {
            viewModel.name = "다른 이름"
            viewModel.selectGender(.male)
            viewModel.toggleAboBloodType(.a)
            viewModel.toggleRhType(.positive)
            viewModel.selectBirthDate(viewModel.today)
            viewModel.openCalendar()
            #expect(!viewModel.isCalendarOpen)
        }

        #expect(await viewModel.submit() == true)
        #expect(viewModel.form == submitted)
    }

    @Test func inputAfterSaveFails_isAccepted() async {
        let viewModel = makeFilledViewModel()
        repository.result = StubSignupRepository.networkError

        #expect(await viewModel.submit() == false)
        viewModel.toggleAboBloodType(.a)
        viewModel.openCalendar()

        #expect(viewModel.form.aboBloodType == .a)
        #expect(viewModel.isCalendarOpen)
    }

    @Test func leaveAfterSave_asksOnlyWhenChanged() async {
        let viewModel = makeFilledViewModel()

        #expect(await viewModel.submit() == true)
        #expect(!viewModel.requestLeave())

        viewModel.toggleRhType(.positive)
        #expect(viewModel.requestLeave())
        viewModel.isLeaveDialogOpen = false

        viewModel.toggleRhType(.positive)
        #expect(!viewModel.requestLeave())
    }

    @Test func submitWhileLeaveDialogOpen_isIgnored() async {
        let viewModel = makeFilledViewModel()
        #expect(viewModel.requestLeave())

        #expect(await viewModel.submit() == nil)
        #expect(repository.savedInfos.isEmpty)

        viewModel.isLeaveDialogOpen = false
        #expect(await viewModel.submit() == true)
    }

    @Test func submitSucceeds_closesCalendarOpenedWhileSaving() async {
        let viewModel = makeFilledViewModel()
        repository.duringSave = { viewModel.isCalendarOpen = true }

        #expect(await viewModel.submit() == true)
        #expect(!viewModel.isCalendarOpen)
    }

    private func makeViewModel() -> BasicInfoViewModel {
        let container = SharedContainer(config: AppConfig(baseUrl: "", useMock: true, enableNetworkLog: false))
        return BasicInfoViewModel(signupRepository: repository, timeProvider: container.timeProvider)
    }

    private func makeFilledViewModel() -> BasicInfoViewModel {
        let viewModel = makeViewModel()
        viewModel.name = Sample.name
        viewModel.selectBirthDate(Sample.birthDate)
        viewModel.selectGender(.female)
        return viewModel
    }

    private func tomorrow(of today: LocalDate) -> Date {
        today.date.flatMap { Calendar.app.date(byAdding: .day, value: 1, to: $0) } ?? .distantFuture
    }
}

/// 테스트용 가상 값
private enum Sample {
    static let name = "홍길동"
    static let birthDate = LocalDate(year: 1958, month: 3, day: 2)
}
