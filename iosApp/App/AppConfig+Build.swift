//
//  AppConfig+Build.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import Foundation
import SharedLogic

extension AppConfig {
    /// 빌드 종류에 맞는 앱 실행 환경 값, 공유 로직을 시작할 때 사용
    static func forCurrentBuild() -> AppConfig {
        AppConfig(baseUrl: BuildValue.baseUrl, useMock: useMockForCurrentBuild(), enableNetworkLog: BuildValue.isDebug)
    }

    /// 빌드 설정의 mock 저장소 사용 여부, `YES` · `NO`가 아니면 nil
    static func parseUseMock(_ value: String?) -> Bool? {
        switch value {
        case BuildValue.yes: true
        case BuildValue.no: false
        default: nil
        }
    }

    // 잘못 적은 값을 기본값으로 바꾸면 어느 저장소를 쓰는지 알 수 없어 앱을 멈춤
    private static func useMockForCurrentBuild() -> Bool {
        let value = Bundle.main.object(forInfoDictionaryKey: BuildValue.useMockKey) as? String
        guard let useMock = parseUseMock(value) else {
            preconditionFailure("\(BuildValue.invalidUseMock) \(value ?? "")")
        }
        return useMock
    }
}

private enum BuildValue {
    static let baseUrl = "https://itdam-server.vercel.app/"
    /// `Info.plist`에서 빌드 설정 `ITDAM_USE_MOCK` 값을 담은 키
    static let useMockKey = "ItdamUseMock"
    static let yes = "YES"
    static let no = "NO"
    static let invalidUseMock = "ITDAM_USE_MOCK 값은 YES 또는 NO만 가능:"

    /// 네트워크 로그(URL · 헤더만)는 debug 빌드 전용
    #if DEBUG
        static let isDebug = true
    #else
        static let isDebug = false
    #endif
}
