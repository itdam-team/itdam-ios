//
//  ItdamBottomButton.swift
//  iosApp
//
//  Created by CHOI on 12/21/26.
//

import SwiftUI

/// 화면 아래에 꽉 차게 두는 버튼, 좌우 여백과 홈 막대 위 여백을 두고 배치
///
/// 불러오는 중 · 저장 중에는 `.disabled(_:)`로 꺼서 표시
struct ItdamBottomButton: View {
    let text: String
    var type: ItdamButtonType = .primary
    let onClick: () -> Void

    var body: some View {
        ItdamButton(text: text, type: type, fillsWidth: true, onClick: onClick)
            .bottomButtonPadding()
    }
}

extension View {
    /// 화면 아래 버튼의 좌우 · 아래 여백, 홈 막대 영역은 화면의 Safe Area가 따로 확보
    func bottomButtonPadding() -> some View {
        padding(.horizontal, ItdamTheme.spacing.xl)
            .padding(.bottom, ItdamTheme.spacing.lg)
    }
}

private enum PreviewValue {
    static let text = "다음"
}

#Preview {
    ComponentPreviewSurface {
        ItdamBottomButton(text: PreviewValue.text) {}
        ItdamBottomButton(text: PreviewValue.text) {}
            .disabled(true)
        ItdamBottomButton(text: PreviewValue.text, type: .secondary) {}
    }
}

#Preview("화면 아래") {
    Color.clear
        .safeAreaInset(edge: .bottom) {
            ItdamBottomButton(text: PreviewValue.text) {}
        }
}
