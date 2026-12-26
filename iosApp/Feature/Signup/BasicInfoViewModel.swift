//
//  BasicInfoViewModel.swift
//  iosApp
//
//  Created by CHOI on 12/24/26.
//

import Foundation
import Observation
import SharedLogic

/// 01-03의 입력 칸, 저장한 값과 견줘 고친 것이 있는지 판단할 때도 사용
struct BasicInfoForm: Equatable {
    var name = ""
    var birthDate: LocalDate?
    var gender: Gender?
    var aboBloodType: AboBloodType?
    var rhType: RhType?
}

/// 01-03 기본 정보 입력, 이름 · 생년월일 · 성별 · 혈액형 입력과 [다음으로] 저장 처리
@MainActor
@Observable
final class BasicInfoViewModel {
    private(set) var form = BasicInfoForm()
    private(set) var isSaving = false
    var isCalendarOpen = false
    /// 저장하지 않고 나갈지 묻는 팝업 표시 여부
    var isLeaveDialogOpen = false

    let today: LocalDate
    /// 마지막으로 저장한 입력, 저장하기 전에는 빈 칸
    private var savedForm = BasicInfoForm()
    private let signupRepository: SignupRepository

    init(signupRepository: SignupRepository, timeProvider: TimeProvider) {
        self.signupRepository = signupRepository
        today = TimeProviderKt.today(timeProvider)
    }

    /// 이름 칸, 저장 중에는 입력 무시
    var name: String {
        get { form.name }
        set { updateInput { $0.name = newValue } }
    }

    /// 저장하지 않은 입력이 있는지 여부, 저장한 뒤 돌아왔으면 저장한 값에서 고쳤을 때만 true
    var hasUnsavedChanges: Bool { form != savedForm }

    /// [다음으로] 활성 여부, 이름 · 생년월일 · 성별을 채웠고 저장 중이 아닐 때 (공백만 적은 이름은 제외)
    var canSubmit: Bool {
        !trimmedName.isEmpty && form.birthDate != nil && form.gender != nil && !isSaving
    }

    /// 생년월일 칸을 눌러 달력 열기, 저장 중에는 무시
    func openCalendar() {
        guard !isSaving else { return }
        isCalendarOpen = true
    }

    /// 달력의 [선택 완료], 오늘 뒤 날짜와 저장 중에는 무시
    func selectBirthDate(_ date: LocalDate) {
        guard !isSaving, date.compareTo(other: today) <= 0 else { return }
        form.birthDate = date
        isCalendarOpen = false
    }

    /// 성별 칩, 남 · 여 중 하나
    func selectGender(_ gender: Gender) {
        updateInput { $0.gender = gender }
    }

    /// ABO 칩, 고른 칩을 다시 누르면 해제
    func toggleAboBloodType(_ type: AboBloodType) {
        updateInput { $0.aboBloodType = $0.aboBloodType == type ? nil : type }
    }

    /// Rh 칩, 고른 칩을 다시 누르면 해제
    func toggleRhType(_ type: RhType) {
        updateInput { $0.rhType = $0.rhType == type ? nil : type }
    }

    /// 뒤로 가기, 저장하지 않은 입력이 있으면 나가기 확인 팝업을 띄우고 true, 나가도 되면 false
    ///
    /// 저장 중에 나가면 저장이 끝난 뒤 다음 화면으로 끌려가므로 팝업 없이 true를 돌려주고 화면에 머무는 처리
    func requestLeave() -> Bool {
        guard !isSaving else { return true }
        guard hasUnsavedChanges else { return false }
        isLeaveDialogOpen = true
        return true
    }

    /// [다음으로], 저장하면 true이고 실패하면 false, 필수 칸이 비었거나 이미 저장 중이면 저장하지 않고 nil
    ///
    /// 나가기 확인 팝업이 열려 있을 때도 저장하지 않고 nil
    func submit() async -> Bool? {
        guard canSubmit, !isLeaveDialogOpen, let birthDate = form.birthDate, let gender = form.gender else { return nil }
        isSaving = true
        defer { isSaving = false }
        let info = BasicInfo(
            name: trimmedName, birthDate: birthDate, gender: gender, aboBloodType: form.aboBloodType, rhType: form.rhType)
        do {
            _ = try await signupRepository.saveBasicInfo(info: info).toResult(KotlinUnit.self).get()
            savedForm = form
            // [다음으로]와 거의 동시에 연 달력이 다음 화면 위에 남지 않도록 닫기
            isCalendarOpen = false
            return true
        } catch {
            return false
        }
    }

    // 저장 중에 고친 값은 저장되지 않으므로, 저장이 끝날 때까지 입력을 받지 않음
    private func updateInput(_ change: (inout BasicInfoForm) -> Void) {
        guard !isSaving else { return }
        change(&form)
    }

    private var trimmedName: String { form.name.trimmingCharacters(in: .whitespacesAndNewlines) }
}
