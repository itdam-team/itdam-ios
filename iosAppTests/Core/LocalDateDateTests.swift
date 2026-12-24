//
//  LocalDateDateTests.swift
//  iosApp
//
//  Created by CHOI on 12/24/26.
//

import Foundation
import SharedLogic
import Testing

@testable import Itdam

/// 공유 로직 날짜와 시스템 날짜를 오갈 때 날짜가 바뀌지 않는지 확인하는 단위 테스트
struct LocalDateDateTests {
    /// 서머타임이 시작한 날(1987-05-10, 1955-05-05)과 윤일, 달의 끝 포함
    @Test(arguments: [(1958, 3, 2), (1987, 5, 10), (1955, 5, 5), (2024, 2, 29), (1999, 12, 31), (1900, 1, 1)])
    func convertedToDateAndBack_keepsSameDay(year: Int32, month: Int32, day: Int32) throws {
        let original = LocalDate(year: year, month: month, day: day)

        #expect(LocalDate.from(try #require(original.date)) == original)
    }

    @Test func lateNightInUTC_isNextDayInAppTimeZone() throws {
        let date = try #require(ISO8601DateFormatter().date(from: "2026-12-23T15:30:00Z"))

        #expect(LocalDate.from(date) == LocalDate(year: 2026, month: 12, day: 24))
    }
}
