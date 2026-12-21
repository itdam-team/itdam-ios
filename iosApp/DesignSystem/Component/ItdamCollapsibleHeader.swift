//
//  ItdamCollapsibleHeader.swift
//  iosApp
//
//  Created by CHOI on 12/21/26.
//

import SwiftUI

/// 이름과 ∨ 아이콘을 둔 머리글, 줄 전체를 누르면 아래 내용을 접고 펼침
///
/// 접혀 있으면 ∨, 펼쳐져 있으면 ∧ 표시, 화면 읽기는 누르면 일어날 일을 함께 읽음
struct ItdamCollapsibleHeader<Content: View>: View {
    let title: String
    @Binding var expanded: Bool
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: ItdamTheme.spacing.xl) {
            Button {
                expanded.toggle()
            } label: {
                HStack(spacing: ItdamTheme.spacing.sm) {
                    Text(title)
                        .itdamTextStyle(ItdamTheme.typography.medium14)
                        .foregroundStyle(ItdamTheme.colors.textSecondary)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(.icExpand)
                        .resizable()
                        .frame(width: ComponentDefaults.iconSize, height: ComponentDefaults.iconSize)
                        .foregroundStyle(ItdamTheme.colors.iconDefault)
                        .rotationEffect(expanded ? CollapsibleHeaderValue.expandedRotation : .zero)
                        .accessibilityHidden(true)
                }
                .minTouchArea()
            }
            .dimsWhenPressed()
            .accessibilityHint(expanded ? CollapsibleHeaderValue.collapse : CollapsibleHeaderValue.expand)
            if expanded {
                content
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private enum CollapsibleHeaderValue {
    static let expand = "펼치기"
    static let collapse = "접기"
    /// ∨를 ∧로 돌리는 각도
    static let expandedRotation = Angle.degrees(180)
}

private enum PreviewValue {
    static let title = "수술 이력"
    static let content = "펼쳤을 때 보이는 내용"
}

#Preview {
    @Previewable @State var expanded = true
    @Previewable @State var collapsed = false
    ComponentPreviewSurface {
        ItdamCollapsibleHeader(title: PreviewValue.title, expanded: $expanded) {
            Text(PreviewValue.content)
                .itdamTextStyle(ItdamTheme.typography.regular14)
                .foregroundStyle(ItdamTheme.colors.textPrimary)
        }
        ItdamCollapsibleHeader(title: PreviewValue.title, expanded: $collapsed) {}
    }
}
