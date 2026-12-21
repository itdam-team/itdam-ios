//
//  ItdamStatusTag.swift
//  iosApp
//
//  Created by CHOI on 12/21/26.
//

import SwiftUI

/// 미응답 · 입력 완료 같은 작은 상태 표시, `completed`가 참이면 옅은 파랑 · 아니면 옅은 회색 바탕
struct ItdamStatusTag: View {
    let text: String
    var completed = false

    var body: some View {
        Text(text)
            .itdamTextStyle(ItdamTheme.typography.medium10)
            .foregroundStyle(ItdamTheme.colors.textSecondary)
            .padding(.horizontal, ItdamTheme.spacing.md)
            .padding(.vertical, ItdamTheme.spacing.xxs)
            .background(
                completed ? ItdamTheme.colors.bgBrandSubtle : ItdamTheme.colors.bgCanvas,
                in: RoundedRectangle(cornerRadius: ItdamTheme.radius.md)
            )
    }
}

private enum PreviewValue {
    static let waiting = "미응답"
    static let done = "입력 완료"
}

#Preview {
    ComponentPreviewSurface {
        ItdamStatusTag(text: PreviewValue.waiting)
        ItdamStatusTag(text: PreviewValue.done, completed: true)
    }
}
