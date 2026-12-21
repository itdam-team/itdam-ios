//
//  ItdamDateField.swift
//  iosApp
//
//  Created by CHOI on 12/21/26.
//

import SwiftUI

/// 고르는 칸 오른쪽 아이콘
enum ItdamPickerIcon {
    /// 달력, 날짜를 고르는 칸
    case calendar
    /// 아래 화살표, 시각처럼 아래에 고르는 칩을 펼치는 칸
    case dropdown
}

/// 눌러서 날짜를 고르는 날짜 칸, 입력 상자와 같은 모양에 오른쪽 달력 아이콘 표시
///
/// 글자를 직접 받지 않고 `onClick`으로 고르는 창을 열며, 고르는 방법은 쓰는 화면에서 지정
/// 값이 없거나 빈 글자면 안내 글을 흐린 글자로 표시
/// 화면 읽기는 이름표와 고른 날짜를 한 번에 읽고, 안내 글은 이름표가 없는 빈 칸에서만 사용
struct ItdamDateField: View {
    let value: String?
    let placeholder: String
    var label: String?
    var icon: ItdamPickerIcon = .calendar
    /// 이름표를 그리지 않는 칸을 화면 읽기가 읽는 이름
    var spokenLabel: String?
    let onClick: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        VStack(alignment: .leading, spacing: ItdamTheme.spacing.sm) {
            if let label {
                FieldLabel(text: label)
            }
            Button(action: onClick) {
                HStack(spacing: ItdamTheme.spacing.sm) {
                    Text(chosen ?? placeholder)
                        .itdamTextStyle(ItdamTheme.typography.medium16)
                        .foregroundStyle(chosen != nil && isEnabled ? ItdamTheme.colors.textPrimary : ItdamTheme.colors.textDisabled)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(icon.image)
                        .resizable()
                        .frame(width: ComponentDefaults.iconSize, height: ComponentDefaults.iconSize)
                        .foregroundStyle(isEnabled ? icon.color : ItdamTheme.colors.textDisabled)
                }
                .fieldBox()
                .contentShape(Rectangle())
            }
            .dimsWhenPressed(drawsDisabled: true)
            .accessibilityLabel(description)
        }
    }

    private var chosen: String? {
        value.flatMap { $0.isEmpty ? nil : $0 }
    }

    private var description: String {
        let parts = [spokenLabel ?? label, chosen].compactMap { $0 }
        return parts.isEmpty ? placeholder : parts.joined(separator: DateFieldText.separator)
    }
}

extension ItdamPickerIcon {
    fileprivate var image: ImageResource {
        switch self {
        case .calendar: .icCalendar
        case .dropdown: .icExpand
        }
    }

    fileprivate var color: Color {
        switch self {
        case .calendar: ItdamTheme.colors.iconSecondary
        case .dropdown: ItdamTheme.colors.iconDefault
        }
    }
}

private enum DateFieldText {
    /// 화면 읽기가 이름표와 날짜 사이에서 잠깐 쉬도록 넣는 구분
    static let separator = ", "
}

private enum PreviewValue {
    static let label = "진단 시기"
    static let placeholder = "YY.MM.DD"
    static let value = "24.01.01"
    static let timePlaceholder = "00:00"
}

#Preview {
    ComponentPreviewSurface {
        ItdamDateField(value: nil, placeholder: PreviewValue.placeholder, label: PreviewValue.label) {}
        ItdamDateField(value: PreviewValue.value, placeholder: PreviewValue.placeholder) {}
        ItdamDateField(value: nil, placeholder: PreviewValue.placeholder) {}
            .disabled(true)
        ItdamDateField(value: nil, placeholder: PreviewValue.timePlaceholder, icon: .dropdown) {}
    }
}
