//
//  ItdamCard.swift
//  iosApp
//
//  Created by CHOI on 12/21/26.
//

import SwiftUI

/// 테두리 카드, 흰 바탕 안에 내용을 세로로 나열하고 `onClick`이 있으면 카드 전체를 누를 수 있음
struct ItdamCard<Content: View>: View {
    var onClick: (() -> Void)?
    @ViewBuilder let content: Content

    var body: some View {
        if let onClick {
            Button(action: onClick) { card }
                .dimsWhenPressed()
        } else {
            card
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: ItdamTheme.spacing.sm) {
            content
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(ItdamTheme.spacing.lg)
        .outlinedBox(borderColor: ItdamTheme.colors.borderStrong, radius: ItdamTheme.radius.xs)
    }
}

extension View {
    /// 카드와 목록 줄의 흰 바탕 · 테두리
    func outlinedBox(borderColor: Color, radius: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius)
        return background(ItdamTheme.colors.bgSurface, in: shape)
            .overlay { shape.strokeBorder(borderColor, lineWidth: ComponentDefaults.borderWidth) }
            .contentShape(Rectangle())
    }
}

private enum PreviewValue {
    static let status = "진료 전"
    static let date = "11월 22일 일요일 · 오후 2시"
    static let place = "예시내과 · 내과"
}

#Preview {
    ComponentPreviewSurface {
        ItdamCard {
            Text(PreviewValue.status)
                .itdamTextStyle(ItdamTheme.typography.semiBold14)
                .foregroundStyle(ItdamTheme.colors.textPrimary)
            Text(PreviewValue.date)
                .itdamTextStyle(ItdamTheme.typography.semiBold20)
                .foregroundStyle(ItdamTheme.colors.textPrimary)
            Text(PreviewValue.place)
                .itdamTextStyle(ItdamTheme.typography.regular14)
                .foregroundStyle(ItdamTheme.colors.textSecondary)
        }
    }
}
