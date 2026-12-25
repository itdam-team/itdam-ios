//
//  BasicInfoViewModel.swift
//  iosApp
//
//  Created by CHOI on 12/24/26.
//

import Foundation
import Observation
import SharedLogic

/// 01-03 기본 정보 입력, 이름 · 생년월일 · 성별 · 혈액형 입력과 [다음으로] 저장 처리
@MainActor
@Observable
final class BasicInfoViewModel {
    var name = ""
    private(set) var birthDate: LocalDate?
    private(set) var gender: Gender?
    private(set) var aboBloodType: AboBloodType?
    private(set) var rhType: RhType?
    private(set) var isSaving = false
    var isCalendarOpen = false
    /// 저장하지 않고 나갈지 묻는 팝업 표시 여부
    var isLeaveDialogOpen = false

    let today: LocalDate
    private let signupRepository: SignupRepository

    init(signupRepository: SignupRepository, timeProvider: TimeProvider) {
        self.signupRepository = signupRepository
        today = TimeProviderKt.today(timeProvider)
    }

    /// 하나라도 입력했는지 여부
    var hasInput: Bool {
        !name.isEmpty || birthDate != nil || gender != nil || aboBloodType != nil || rhType != nil
    }

    /// [다음으로] 활성 여부, 이름 · 생년월일 · 성별을 채웠고 저장 중이 아닐 때 (공백만 적은 이름은 제외)
    var canSubmit: Bool {
        !trimmedName.isEmpty && birthDate != nil && gender != nil && !isSaving
    }

    /// 달력의 [선택 완료], 오늘 뒤 날짜는 무시
    func selectBirthDate(_ date: LocalDate) {
        guard date.compareTo(other: today) <= 0 else { return }
        birthDate = date
        isCalendarOpen = false
    }

    /// 성별 칩, 남 · 여 중 하나
    func selectGender(_ gender: Gender) {
        self.gender = gender
    }

    /// ABO 칩, 고른 칩을 다시 누르면 해제
    func toggleAboBloodType(_ type: AboBloodType) {
        aboBloodType = aboBloodType == type ? nil : type
    }

    /// Rh 칩, 고른 칩을 다시 누르면 해제
    func toggleRhType(_ type: RhType) {
        rhType = rhType == type ? nil : type
    }

    /// 뒤로 가기, 입력이 있으면 나가기 확인 팝업을 띄우고 true, 나가도 되면 false
    ///
    /// 저장 중에 나가면 저장이 끝난 뒤 다음 화면으로 끌려가므로 팝업 없이 true를 돌려주고 화면에 머무는 처리
    func requestLeave() -> Bool {
        guard !isSaving else { return true }
        guard hasInput else { return false }
        isLeaveDialogOpen = true
        return true
    }

    /// [다음으로], 저장하면 true이고 실패하면 false, 필수 칸이 비었거나 이미 저장 중이면 저장하지 않고 nil
    func submit() async -> Bool? {
        guard canSubmit, let birthDate, let gender else { return nil }
        isSaving = true
        defer { isSaving = false }
        let info = BasicInfo(name: trimmedName, birthDate: birthDate, gender: gender, aboBloodType: aboBloodType, rhType: rhType)
        do {
            _ = try await signupRepository.saveBasicInfo(info: info).toResult(KotlinUnit.self).get()
            // 저장 중에 연 달력이 다음 화면 위에 남지 않도록 닫기
            isCalendarOpen = false
            return true
        } catch {
            return false
        }
    }

    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
}
