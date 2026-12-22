//
//  ItdamLoadingPlaceholder.swift
//  iosApp
//
//  Created by CHOI on 12/22/26.
//

import SwiftUI

/// 불러오는 중에 내용 자리에 두는 움직임 없는 회색 상자, 크기는 쓰는 화면이 `.frame`으로 내용 자리에 맞춰 지정
struct ItdamLoadingPlaceholder: View {
    var body: some View {
        RoundedRectangle(cornerRadius: ItdamTheme.radius.xs)
            .fill(ItdamTheme.colors.bgSurfaceSubtle)
            .accessibilityHidden(true)
    }
}

private enum PreviewValue {
    static let titleHeight: CGFloat = 24
    static let cardHeight: CGFloat = 120
    static let rowHeight: CGFloat = 64
}

#Preview {
    ComponentPreviewSurface {
        ItdamLoadingPlaceholder().frame(height: PreviewValue.titleHeight)
        ItdamLoadingPlaceholder().frame(height: PreviewValue.cardHeight)
        ItdamLoadingPlaceholder().frame(height: PreviewValue.rowHeight)
    }
}
