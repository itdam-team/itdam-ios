//
//  ItdamListRow.swift
//  iosApp
//
//  Created by CHOI on 12/21/26.
//

import SwiftUI

/// 테두리가 있는 목록 한 줄, 왼쪽에 제목과 보조 글, 오른쪽 끝에 `trailing` 글자 표시
///
/// `showsArrow`가 참이면 맨 오른쪽에 › 화살표를 둬 누르면 다른 화면으로 간다는 것을 표시
struct ItdamListRow: View {
    let title: String
    var subtitle: String?
    var trailing: String?
    var showsArrow = false
    var onClick: (() -> Void)?

    var body: some View {
        if let onClick {
            Button(action: onClick) { row }
                .dimsWhenPressed()
        } else {
            row
        }
    }

    private var row: some View {
        HStack(spacing: ItdamTheme.spacing.md) {
            VStack(alignment: .leading, spacing: ItdamTheme.spacing.xxs) {
                Text(title)
                    .itdamTextStyle(ItdamTheme.typography.semiBold16)
                    .foregroundStyle(ItdamTheme.colors.textPrimary)
                if let subtitle {
                    Text(subtitle)
                        .itdamTextStyle(ItdamTheme.typography.regular14)
                        .foregroundStyle(ItdamTheme.colors.textSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let trailing {
                Text(trailing)
                    .itdamTextStyle(ItdamTheme.typography.regular14)
                    .foregroundStyle(ItdamTheme.colors.textSecondary)
            }
            if showsArrow {
                Image(.icChevronRight)
                    .resizable()
                    .frame(width: ListRowValue.arrowSize, height: ListRowValue.arrowSize)
                    .foregroundStyle(ItdamTheme.colors.iconDefault)
                    .accessibilityHidden(true)
            }
        }
        .multilineTextAlignment(.leading)
        .padding(.horizontal, ItdamTheme.spacing.lg)
        .padding(.vertical, ItdamTheme.spacing.md)
        .frame(minHeight: ComponentDefaults.minTouchSize)
        .outlinedBox(borderColor: ItdamTheme.colors.borderStrong, radius: ItdamTheme.radius.xs)
    }
}

private enum ListRowValue {
    static let arrowSize: CGFloat = 18
}

private enum PreviewValue {
    static let title = "10월 25일 · 예시내과"
    static let subtitle = "진료 요약 있음"
    static let trailing = "요약 보기"
}

#Preview {
    ComponentPreviewSurface {
        ItdamListRow(title: PreviewValue.title, subtitle: PreviewValue.subtitle, trailing: PreviewValue.trailing) {}
        ItdamListRow(title: PreviewValue.title)
        ItdamListRow(title: PreviewValue.title, subtitle: PreviewValue.subtitle, showsArrow: true) {}
    }
}
