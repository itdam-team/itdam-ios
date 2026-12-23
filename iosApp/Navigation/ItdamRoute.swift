//
//  ItdamRoute.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SharedLogic

/// 앱의 화면 이동 경로, 화면 번호와 이름은 `ScreenInfo`에 정리
///
/// 05-01 건강 카드 같은 시트 · 팝업 · 메뉴는 연 화면의 상태라 라우트에서 제외
enum ItdamRoute: Hashable {
    /// 번호 없는 시작 화면, 가입 단계를 확인해 첫 화면으로 이동
    case start

    // 01 가입 · 문진
    // 문진 항목 화면의 editing은 01-04에서 작성 완료 항목을 눌러 들어온 수정인지 여부
    // 수정이면 저장 뒤 01-13 없이 01-04로 돌아가고, 항목 안의 다음 화면(01-06 · 01-09 · 01-10)에도 이어서 전달

    /// 01-01 로그인
    case login
    /// 01-02 서비스 이용 동의
    case serviceConsent
    /// 01-03 기본 정보 입력
    case basicInfoInput
    /// 01-04 문진 체크리스트
    case questionnaireChecklist
    /// 01-05 진단받은 병 1/4
    case diagnosedDisease(editing: Bool = false)
    /// 01-06 병별 기록
    case diseaseRecord(editing: Bool = false)
    /// 01-07 약 반응 2/4
    case drugReaction(editing: Bool = false)
    /// 01-08 수술 3/4
    case surgery(editing: Bool = false)
    /// 01-09 입원 3/4
    case hospitalization(editing: Bool = false)
    /// 01-10 의료기구 3/4
    case medicalDevice(editing: Bool = false)
    /// 01-12 지금 먹는 약 4/4
    case currentMedication(editing: Bool = false)
    /// 01-13 단계 완료, `item`은 방금 마친 문진 항목
    case questionnaireStepDone(item: QuestionnaireItem)

    // 02 홈

    /// 02-01 홈
    case home

    // 03 진료

    /// 03-01 진료 전체보기
    case visitList
    /// 03-02 진료 일정 입력, `editingVisitId`가 있으면 그 진료의 수정 상태
    ///
    /// `fromVisitSelect`면 03-04 진료 선택에서 들어와 저장 뒤 그 진료의 03-05 커닝페이퍼로 이동
    case visitScheduleInput(editingVisitId: String? = nil, fromVisitSelect: Bool = false)
    /// 03-02에서 새 일정을 저장한 뒤의 등록 완료 화면, 번호 없음
    case visitScheduleDone(visitId: String)
    /// 03-04 진료 선택
    case visitSelect
    /// 03-05 커닝페이퍼, `isWritingAhead`면 미리 적는 상태, 아니면 진료 중 상태
    case cheatSheet(visitId: String, isWritingAhead: Bool)
    /// 03-09 진료 요약, `fromPastVisit`이면 03-01의 지난 진료 카드로 들어와 [이 진료 기록 삭제] 표시
    case visitSummary(visitId: String, fromPastVisit: Bool = false)
    /// 03-10 완료
    case visitDone

    // 04 복약 · 약 등록

    /// 04-01 복약 일정 · 복약 기록
    case medicationRecord
    /// 04-02 복약 일정 · 먹는 약
    case medicationList
    /// 04-04 무슨 약인가요?
    case medicationRegister
    /// 약봉투 촬영, 번호 없음, `bundleName`은 04-04에서 적은 묶음 이름
    ///
    /// `isRetake`면 04-05의 [다시 촬영하기]로 들어와 읽은 뒤 04-05로 이동
    case envelopeCapture(bundleName: String, isRetake: Bool = false)
    /// 04-05 약봉투 내용이 맞나요?, 새로 등록하면 `bundleName`, 저장된 약봉투를 고치면 `editingBundleId` 전달
    ///
    /// `fromPhoto`면 사진에서 읽은 약이 채워진 상태
    case medicationConfirm(bundleName: String? = nil, editingBundleId: String? = nil, fromPhoto: Bool = false)
    /// 04-07 등록 완료, `returnsHome`이면 홈이나 02-02에서 들어온 등록이라 홈으로, 아니면 들어온 화면으로 이동
    case medicationRegisterDone(returnsHome: Bool)

    // 05 건강 카드

    /// 05-03 건강 카드 공개 설정
    case healthCardSharing

    // 06 설정

    /// 06-01 더보기(환경설정)
    case more
    /// 06-02 정보수정
    case basicInfoEdit
    /// 06-03 알림 설정
    case notificationSettings
    /// 06-04 알림
    case notifications

    #if DEBUG
        /// debug 빌드 전용 가입 단계 바꾸기 화면, 번호 없음
        case debugSignupStage
    #endif
}

extension ItdamRoute {
    /// 화면 번호와 이름, 번호 없는 화면은 nil
    var screenInfo: ScreenInfo? {
        switch self {
        case .start, .visitScheduleDone, .envelopeCapture: nil
        #if DEBUG
            case .debugSignupStage: nil
        #endif
        case .login: .login
        case .serviceConsent: .serviceConsent
        case .basicInfoInput: .basicInfoInput
        case .questionnaireChecklist: .questionnaireChecklist
        case .diagnosedDisease: .diagnosedDisease
        case .diseaseRecord: .diseaseRecord
        case .drugReaction: .drugReaction
        case .surgery: .surgery
        case .hospitalization: .hospitalization
        case .medicalDevice: .medicalDevice
        case .currentMedication: .currentMedication
        case .questionnaireStepDone: .questionnaireStepDone
        case .home: .home
        case .visitList: .visitList
        case .visitScheduleInput: .visitScheduleInput
        case .visitSelect: .visitSelect
        case .cheatSheet: .cheatSheet
        case .visitSummary: .visitSummary
        case .visitDone: .visitDone
        case .medicationRecord: .medicationRecord
        case .medicationList: .medicationList
        case .medicationRegister: .medicationRegister
        case .medicationConfirm: .medicationConfirm
        case .medicationRegisterDone: .medicationRegisterDone
        case .healthCardSharing: .healthCardSharing
        case .more: .more
        case .basicInfoEdit: .basicInfoEdit
        case .notificationSettings: .notificationSettings
        case .notifications: .notifications
        }
    }

    /// 전달하는 값과 관계없이 같은 화면인지 여부
    func isSameScreen(as other: ItdamRoute) -> Bool {
        switch (self, other) {
        case (.visitScheduleDone, .visitScheduleDone), (.envelopeCapture, .envelopeCapture): true
        default: self == other || (screenInfo != nil && screenInfo == other.screenInfo)
        }
    }
}
