//
//  ServiceConsentViewModel.swift
//  iosApp
//
//  Created by CHOI on 12/24/26.
//

import Observation
import SharedLogic

/// 01-02 서비스 이용 동의, 동의 시트 열고 닫기와 동의 줄 체크, 전문 시트, [동의하고 시작하기] 저장 처리
///
/// 시트를 닫아도 이 화면에 머무는 동안 체크는 그대로 유지
@MainActor
@Observable
final class ServiceConsentViewModel {
    private(set) var isConsentSheetOpen = false
    private(set) var agreedTerms: Set<ConsentTerm> = []
    private(set) var isSaving = false
    /// 전문 시트를 연 약관, 닫으면 nil
    var openedTerm: ConsentTerm?

    private let signupRepository: SignupRepository

    init(signupRepository: SignupRepository) {
        self.signupRepository = signupRepository
    }

    /// [전체 동의하기] 체크 표시, 필수 동의를 모두 체크하면 체크
    var isAllAgreed: Bool { consent.isAllRequiredAgreed }

    /// [동의하고 시작하기] 활성 여부, 필수 동의를 모두 했고 저장 중이 아닐 때
    var canSubmit: Bool { isAllAgreed && !isSaving }

    /// [약관 동의하고 시작하기]로 동의 시트 열기
    func openConsentSheet() {
        isConsentSheetOpen = true
    }

    /// × · 바깥 · 끌어내리기로 동의 시트 닫기, 동의는 저장하지 않고 저장 중에는 무시
    func closeConsentSheet() {
        guard !isSaving else { return }
        isConsentSheetOpen = false
    }

    /// 동의 줄 하나의 체크 바꾸기
    func toggleTerm(_ term: ConsentTerm) {
        agreedTerms.formSymmetricDifference([term])
    }

    /// [전체 동의하기], 모두 체크돼 있으면 모두 해제하고 아니면 모두 체크
    func toggleAll() {
        agreedTerms = isAllAgreed ? [] : Set(ConsentTerm.allCases)
    }

    /// [동의하고 시작하기], 저장하면 시트를 닫고 true, 실패하면 시트를 그대로 두고 false
    ///
    /// 필수 동의를 다 하지 않았거나 이미 저장 중이면 저장하지 않고 nil
    func submit() async -> Bool? {
        guard canSubmit else { return nil }
        isSaving = true
        defer { isSaving = false }
        do {
            _ = try await signupRepository.saveConsent(consent: consent).toResult(KotlinUnit.self).get()
            isConsentSheetOpen = false
            return true
        } catch {
            return false
        }
    }

    private var consent: ServiceConsent {
        ServiceConsent(
            isFourteenOrOlder: agreedTerms.contains(.fourteenOrOlder),
            termsOfService: agreedTerms.contains(.termsOfService),
            privacyPolicy: agreedTerms.contains(.privacyPolicy),
            healthInformation: agreedTerms.contains(.healthInformation)
        )
    }
}
