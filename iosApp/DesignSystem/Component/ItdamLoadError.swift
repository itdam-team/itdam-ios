//
//  ItdamLoadError.swift
//  iosApp
//
//  Created by CHOI on 12/22/26.
//

import SwiftUI

/// 불러오기 실패 표시, 안내 문구와 다시 불러오는 [다시 시도] 버튼을 가운데 정렬로 배치
struct ItdamLoadError: View {
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: ItdamTheme.spacing.lg) {
            Text(LoadErrorText.message)
                .itdamTextStyle(ItdamTheme.typography.regular16)
                .foregroundStyle(ItdamTheme.colors.textSecondary)
                .multilineTextAlignment(.center)
            ItdamButton(text: LoadErrorText.retry, type: .secondary, onClick: onRetry)
        }
    }
}

private enum LoadErrorText {
    static let message = "내용을 불러오지 못했어요"
    static let retry = "다시 시도"
}

#Preview {
    ComponentPreviewSurface {
        ItdamLoadError {}
            .frame(maxWidth: .infinity)
    }
}
