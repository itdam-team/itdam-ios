//
//  ScreenInfo.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

/// 화면정의서의 화면 번호와 이름, 라우트 화면 29장과 시트 · 팝업 · 메뉴 7장을 번호 순서로 정리
///
/// 번호 없는 화면(시작 화면, 진료 일정 등록 완료, 약봉투 촬영)과 앱 밖 화면인 05-02 웹 레포트는 제외
enum ScreenInfo: String, CaseIterable {
    case login = "01-01"
    case serviceConsent = "01-02"
    case basicInfoInput = "01-03"
    case questionnaireChecklist = "01-04"
    case diagnosedDisease = "01-05"
    case diseaseRecord = "01-06"
    case drugReaction = "01-07"
    case surgery = "01-08"
    case hospitalization = "01-09"
    case medicalDevice = "01-10"
    case yearPickerSheet = "01-11"
    case currentMedication = "01-12"
    case questionnaireStepDone = "01-13"
    case home = "02-01"
    case addMenu = "02-02"
    case asNeededMedicationDialog = "02-03"
    case visitList = "03-01"
    case visitScheduleInput = "03-02"
    case visitConfirmDialog = "03-03"
    case visitSelect = "03-04"
    case cheatSheet = "03-05"
    case qrShortcutSheet = "03-06"
    case visitSummary = "03-09"
    case visitDone = "03-10"
    case medicationRecord = "04-01"
    case medicationList = "04-02"
    case medicationRegister = "04-04"
    case medicationConfirm = "04-05"
    case medicationEditSheet = "04-06"
    case medicationRegisterDone = "04-07"
    case healthCard = "05-01"
    case healthCardSharing = "05-03"
    case more = "06-01"
    case basicInfoEdit = "06-02"
    case notificationSettings = "06-03"
    case notifications = "06-04"

    var number: String { rawValue }

    var title: String {
        switch self {
        case .login: "로그인"
        case .serviceConsent: "서비스 이용 동의"
        case .basicInfoInput: "기본 정보 입력"
        case .questionnaireChecklist: "문진 체크리스트"
        case .diagnosedDisease: "진단받은 병 1/4"
        case .diseaseRecord: "병별 기록"
        case .drugReaction: "약 반응 2/4"
        case .surgery: "수술 3/4"
        case .hospitalization: "입원 3/4"
        case .medicalDevice: "의료기구 3/4"
        case .yearPickerSheet: "연도 고르기 시트"
        case .currentMedication: "지금 먹는 약 4/4"
        case .questionnaireStepDone: "단계 완료"
        case .home: "홈"
        case .addMenu: "추가 메뉴"
        case .asNeededMedicationDialog: "필요할 때 먹는 약 확인 팝업"
        case .visitList: "진료 전체보기"
        case .visitScheduleInput: "진료 일정 입력"
        case .visitConfirmDialog: "진료 확인 팝업"
        case .visitSelect: "진료 선택"
        case .cheatSheet: "커닝페이퍼"
        case .qrShortcutSheet: "QR 바로가기 시트"
        case .visitSummary: "진료 요약"
        case .visitDone: "완료"
        case .medicationRecord: "복약 일정 · 복약 기록"
        case .medicationList: "복약 일정 · 먹는 약"
        case .medicationRegister: "무슨 약인가요?"
        case .medicationConfirm: "약봉투 내용이 맞나요?"
        case .medicationEditSheet: "직접 입력 / 수정 시트"
        case .medicationRegisterDone: "등록 완료"
        case .healthCard: "건강 카드"
        case .healthCardSharing: "건강 카드 공개 설정"
        case .more: "더보기(환경설정)"
        case .basicInfoEdit: "정보수정"
        case .notificationSettings: "알림 설정"
        case .notifications: "알림"
        }
    }
}
