//
//  BirthDateSheet.swift
//  iosApp
//
//  Created by CHOI on 12/24/26.
//

import SharedLogic
import SwiftUI
import UIKit

/// 01-03 생년월일 달력 시트, 시스템 달력에 디자인 시스템 색 적용
///
/// 날짜를 눌러야 [선택 완료]가 켜지고 오늘 뒤 날짜는 선택 불가, [선택 완료]를 누르면 `onSelect` 호출. × · 바깥으로 닫으면 칸은 그대로 유지
struct BirthDateSheet: View {
    let today: LocalDate
    let onSelect: (LocalDate) -> Void
    @State private var selected: LocalDate?

    init(selectedDate: LocalDate?, today: LocalDate, onSelect: @escaping (LocalDate) -> Void) {
        self.today = today
        self.onSelect = onSelect
        _selected = State(initialValue: selectedDate)
    }

    var body: some View {
        ItdamBottomSheet(title: BirthDateText.title) {
            MonthCalendar(selected: $selected, today: today)
            ItdamButton(text: BirthDateText.done, fillsWidth: true) {
                if let selected { onSelect(selected) }
            }
            .disabled(selected == nil)
        }
    }
}

/// 시스템 월 달력, 연 · 월을 누르면 휠로 빠르게 이동하고 날짜를 눌렀을 때만 `selected` 변경
///
/// SwiftUI의 `DatePicker`는 고른 날이 없는 상태를 표시하지 못해, 연 · 월만 바꿔도 날짜가 들어가므로 UIKit 달력 사용
private struct MonthCalendar: UIViewRepresentable {
    @Binding var selected: LocalDate?
    let today: LocalDate

    func makeUIView(context: Context) -> UICalendarView {
        let selection = UICalendarSelectionSingleDate(delegate: context.coordinator)
        selection.selectedDate = selected?.components

        let calendarView = UICalendarView()
        calendarView.calendar = .app
        calendarView.timeZone = Calendar.app.timeZone
        calendarView.locale = Calendar.app.locale ?? .current
        calendarView.tintColor = UIColor(ItdamTheme.colors.bgBrand)
        calendarView.availableDateRange = selectableDates
        calendarView.selectionBehavior = selection
        calendarView.visibleDateComponents = (selected ?? today).components
        // 글자가 커져도 시트 폭을 넘지 않도록 가로로는 줄어들게 설정
        calendarView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return calendarView
    }

    func updateUIView(_ calendarView: UICalendarView, context: Context) {}

    func sizeThatFits(_ proposal: ProposedViewSize, uiView calendarView: UICalendarView, context: Context) -> CGSize? {
        guard let width = proposal.width, width.isFinite else { return nil }
        let fitting = calendarView.systemLayoutSizeFitting(
            CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        return CGSize(width: width, height: fitting.height)
    }

    func makeCoordinator() -> Coordinator { Coordinator(selected: $selected) }

    private var selectableDates: DateInterval {
        let last = today.date ?? .now
        let first = BirthDateValue.firstDate.date ?? .distantPast
        return DateInterval(start: min(first, last), end: last)
    }

    @MainActor
    final class Coordinator: NSObject, UICalendarSelectionSingleDateDelegate {
        private let selected: Binding<LocalDate?>

        init(selected: Binding<LocalDate?>) {
            self.selected = selected
        }

        func dateSelection(_ selection: UICalendarSelectionSingleDate, didSelectDate dateComponents: DateComponents?) {
            selected.wrappedValue = dateComponents.flatMap(Calendar.app.date(from:)).map(LocalDate.from)
        }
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
