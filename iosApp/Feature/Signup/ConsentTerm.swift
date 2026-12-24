//
//  ConsentTerm.swift
//  iosApp
//
//  Created by CHOI on 12/24/26.
//

/// 01-02 동의 줄 네 개, `hasFullText`가 참인 줄만 오른쪽 화살표로 전문 열기
enum ConsentTerm: CaseIterable, Identifiable {
    case fourteenOrOlder
    case termsOfService
    case privacyPolicy
    case healthInformation

    var id: Self { self }

    var label: String {
        switch self {
        case .fourteenOrOlder: "만 14세 이상입니다"
        case .termsOfService: "서비스 이용약관 동의"
        case .privacyPolicy: "개인정보 처리방침"
        case .healthInformation: "건강정보 수집·이용방침"
        }
    }

    var hasFullText: Bool { self != .fourteenOrOlder }
}
