//
//  ComponentPreview.swift
//  iosApp
//
//  Created by CHOI on 12/21/26.
//

import SwiftUI

/// 공용 컴포넌트 Preview의 바탕, 흰 바탕 위에 컴포넌트를 세로로 나열하고 기본 · 최대 글자 크기를 함께 표시
struct ComponentPreviewSurface<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ItdamTheme.spacing.xl) {
                samples
                Divider()
                samples.dynamicTypeSize(.accessibility5)
            }
            .padding(ItdamTheme.spacing.lg)
        }
        .background(ItdamTheme.colors.bgSurface)
    }

    private var samples: some View {
        VStack(alignment: .leading, spacing: ItdamTheme.spacing.lg) {
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
