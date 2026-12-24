//
//  BirthDateSheet.swift
//  iosApp
//
//  Created by CHOI on 12/24/26.
//

import SharedLogic
import SwiftUI

/// 01-03 생년월일 달력 시트, 시스템 달력에 디자인 시스템 색 적용
///
/// 오늘 뒤 날짜는 고를 수 없고, [선택 완료]를 누르면 `onSelect` 호출. × · 바깥으로 닫으면 칸은 그대로 유지
struct BirthDateSheet: View {
    let today: LocalDate
    let onSelect: (LocalDate) -> Void
    @State private var selected: Date?

    init(selectedDate: LocalDate?, today: LocalDate, onSelect: @escaping (LocalDate) -> Void) {
        self.today = today
        self.onSelect = onSelect
        _selected = State(initialValue: selectedDate?.date)
    }

    var body: some View {
        ItdamBottomSheet(title: BirthDateText.title) {
            DatePicker(BirthDateText.title, selection: selection, in: selectableDates, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
                .tint(ItdamTheme.colors.bgBrand)
                .environment(\.calendar, .app)
                .environment(\.timeZone, Calendar.app.timeZone)
                .environment(\.locale, Calendar.app.locale ?? .current)
            ItdamButton(text: BirthDateText.done, fillsWidth: true) {
                if let selected { onSelect(.from(selected)) }
            }
            .disabled(selected == nil)
        }
    }

    private var lastDate: Date { today.date ?? .now }

    private var selectableDates: ClosedRange<Date> {
        let first = BirthDateValue.firstDate.date ?? .distantPast
        return min(first, lastDate)...lastDate
    }

    /// 시스템 달력은 빈 값을 받지 않아, 고르기 전에는 오늘이 있는 달 표시
    private var selection: Binding<Date> {
        Binding(get: { selected ?? lastDate }, set: { selected = $0 })
    }
}

private enum BirthDateText {
    static let title = "생년월일"
    static let done = "선택 완료"
}

private enum BirthDateValue {
    /// 고를 수 있는 가장 이른 날
    static let firstDate = LocalDate(year: 1900, month: 1, day: 1)
}

private enum PreviewValue {
    static let birthDate = LocalDate(year: 1958, month: 3, day: 2)
    static let today = LocalDate(year: 2026, month: 12, day: 24)
}

#Preview {
    BirthDateSheet(selectedDate: PreviewValue.birthDate, today: PreviewValue.today, onSelect: { _ in })
}

#Preview("글자 최대") {
    BirthDateSheet(selectedDate: nil, today: PreviewValue.today, onSelect: { _ in })
        .dynamicTypeSize(.accessibility5)
}
