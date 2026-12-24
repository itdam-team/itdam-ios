//
//  LocalDate+Date.swift
//  iosApp
//
//  Created by CHOI on 12/24/26.
//

import Foundation
import SharedLogic

/// 공유 로직의 날짜, 시각 없이 연 · 월 · 일만 보관
typealias LocalDate = Kotlinx_datetimeLocalDate

extension Calendar {
    /// 앱 기준 시간대의 달력, 기기의 달력 · 시간대 설정과 상관없이 같은 날짜로 계산
    static let app: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "ko_KR")
        if let timeZone = TimeZone(identifier: TimeProviderKt.APP_TIME_ZONE_ID) { calendar.timeZone = timeZone }
        return calendar
    }()
}

extension LocalDate {
    var monthValue: Int { Int(month.ordinal) + 1 }

    /// 시스템 달력에 표시하거나 고른 날로 넘길 연 · 월 · 일
    var components: DateComponents {
        DateComponents(calendar: .app, year: Int(year), month: monthValue, day: Int(day))
    }

    /// 시스템 달력에 넘길 값, 서머타임이 있던 해에도 날짜가 밀리지 않도록 낮 12시 사용
    var date: Date? {
        Calendar.app.date(from: DateComponents(year: Int(year), month: monthValue, day: Int(day), hour: 12))
    }

    /// 시스템 달력에서 고른 값을 앱 기준 시간대의 날짜로 변환
    static func from(_ date: Date) -> LocalDate {
        let parts = Calendar.app.dateComponents([.year, .month, .day], from: date)
        return LocalDate(year: Int32(parts.year ?? 0), month: Int32(parts.month ?? 1), day: Int32(parts.day ?? 1))
    }
}
