//
//  ItdamTopBar.swift
//  iosApp
//
//  Created by CHOI on 12/21/26.
//

import SwiftUI

/// 화면 위 머리글, 왼쪽 ‹ 뒤로 버튼 · 가운데 제목 · 오른쪽 × 닫기 버튼 표시
///
/// `onBack`이 없으면 뒤로 버튼 없이, `onClose`가 없으면 닫기 버튼 없이 표시
struct ItdamTopBar: View {
    let title: String
    var onBack: (() -> Void)?
    var onClose: (() -> Void)?

    private var hasButton: Bool { onBack != nil || onClose != nil }

    var body: some View {
        // 버튼이 한쪽에만 있어도 반대쪽에 같은 폭의 빈 자리를 둬, 제목이 화면 가운데에 있으면서 버튼과 겹치지 않음
        HStack(spacing: 0) {
            if hasButton {
                BarButton(icon: .icBack, description: TopBarText.back, onClick: onBack)
            }
            Text(title)
                .itdamTextStyle(ItdamTheme.typography.semiBold20)
                .foregroundStyle(ItdamTheme.colors.textPrimary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            if hasButton {
                BarButton(icon: .icClose, description: TopBarText.close, onClick: onClose)
            }
        }
        .frame(minHeight: ComponentDefaults.minTouchSize)
        // 아이콘이 48 칸 가운데에 있어, 버튼이 있으면 xs만 띄워도 화면 끝에서 16쯤 떨어짐
        .padding(.horizontal, hasButton ? ItdamTheme.spacing.xs : ItdamTheme.spacing.xl)
    }
}

/// 머리글의 아이콘 버튼, `onClick`이 없으면 같은 폭의 빈 자리
private struct BarButton: View {
    let icon: ImageResource
    let description: String
    let onClick: (() -> Void)?

    var body: some View {
        if let onClick {
            Button(action: onClick) {
                Image(icon)
                    .resizable()
                    .frame(width: ComponentDefaults.iconSize, height: ComponentDefaults.iconSize)
                    .foregroundStyle(ItdamTheme.colors.iconDefault)
                    .minTouchArea()
            }
            .dimsWhenPressed()
            .accessibilityLabel(description)
        } else {
            Color.clear
                .frame(width: ComponentDefaults.minTouchSize, height: ComponentDefaults.minTouchSize)
        }
    }
}

private enum TopBarText {
    static let back = "뒤로"
    static let close = "닫기"
}

private enum PreviewValue {
    static let title = "기본 정보"
    static let longTitle = "약봉투 내용이 맞나요? 아주 긴 제목"
}

#Preview {
    ComponentPreviewSurface {
        ItdamTopBar(title: PreviewValue.title, onBack: {})
        ItdamTopBar(title: PreviewValue.title)
        ItdamTopBar(title: PreviewValue.longTitle, onBack: {})
        ItdamTopBar(title: PreviewValue.title, onBack: {}, onClose: {})
        ItdamTopBar(title: PreviewValue.title, onClose: {})
    }
}
