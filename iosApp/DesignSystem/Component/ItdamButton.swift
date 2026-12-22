//
//  ItdamButton.swift
//  iosApp
//
//  Created by CHOI on 12/21/26.
//

import SwiftUI

/// 디자인 시스템 버튼 종류
enum ItdamButtonType: CaseIterable {
    /// 파랑 바탕
    case primary
    /// 흰 바탕에 파랑 테두리
    case secondary
    /// 바탕 없는 파랑 글자
    case text
    /// 검정 바탕
    case inverse
}

/// 디자인 시스템 버튼 크기, 카드 안의 작은 버튼은 small
enum ItdamButtonSize {
    case large
    case small
}

/// 디자인 시스템 버튼, 종류별 기본 · 눌림 · 꺼짐 모양 표시
///
/// 꺼짐은 `.disabled(_:)`로 지정, small은 보이는 크기만 작아지고 누르는 영역은 최소 크기 유지
/// `fillsWidth`는 남은 폭을, `fillsHeight`는 나란한 버튼의 높이를 모두 채울 때 사용
struct ItdamButton: View {
    let text: String
    var type: ItdamButtonType = .primary
    var size: ItdamButtonSize = .large
    var fillsWidth = false
    var fillsHeight = false
    let onClick: () -> Void

    var body: some View {
        Button(text, action: onClick)
            .buttonStyle(ItdamButtonStyle(type: type, size: size, fillsWidth: fillsWidth, fillsHeight: fillsHeight))
    }
}

private struct ItdamButtonStyle: ButtonStyle {
    let type: ItdamButtonType
    let size: ItdamButtonSize
    let fillsWidth: Bool
    let fillsHeight: Bool
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let colors = ButtonColors(type: type, isEnabled: isEnabled, isPressed: configuration.isPressed)
        let metrics = ButtonMetrics(size: size)
        let shape = RoundedRectangle(cornerRadius: metrics.radius)

        configuration.label
            .itdamTextStyle(metrics.textStyle)
            .foregroundStyle(colors.content)
            .multilineTextAlignment(.center)
            .padding(.horizontal, metrics.horizontalPadding)
            .padding(.vertical, metrics.verticalPadding)
            .frame(maxWidth: fillsWidth ? .infinity : nil, minHeight: metrics.minHeight, maxHeight: fillsHeight ? .infinity : nil)
            .background(colors.container, in: shape)
            .overlay {
                if let border = colors.border {
                    shape.strokeBorder(border, lineWidth: ButtonMetrics.borderWidth)
                }
            }
            .minTouchArea()
    }
}

/// 버튼 크기별 모서리 · 여백 · 높이 · 글자
private struct ButtonMetrics {
    static let borderWidth: CGFloat = 2
    private static let smallHeight: CGFloat = 32

    let radius: CGFloat
    let horizontalPadding: CGFloat
    let verticalPadding: CGFloat
    let minHeight: CGFloat
    let textStyle: ItdamTextStyle

    init(size: ItdamButtonSize) {
        let spacing = ItdamTheme.spacing
        switch size {
        case .large:
            radius = ItdamTheme.radius.md
            horizontalPadding = spacing.lg
            verticalPadding = spacing.lg
            minHeight = ComponentDefaults.minTouchSize
            textStyle = ItdamTheme.typography.semiBold16
        case .small:
            radius = ItdamTheme.radius.sm
            horizontalPadding = spacing.md
            verticalPadding = spacing.xs
            minHeight = Self.smallHeight
            textStyle = ItdamTheme.typography.semiBold12
        }
    }
}

/// 버튼 종류와 상태별 바탕 · 글자 · 테두리 색
private struct ButtonColors {
    let container: Color
    let content: Color
    var border: Color?

    init(type: ItdamButtonType, isEnabled: Bool, isPressed: Bool) {
        let colors = ItdamTheme.colors
        switch type {
        case .primary:
            // 꺼진 바탕과 검정 버튼의 눌림 바탕은 맞는 색 역할이 없어 원색을 사용
            let enabledContainer = isPressed ? colors.bgBrandPressed : colors.bgBrand
            container = isEnabled ? enabledContainer : ItdamPalette.primary100
            content = colors.textOnColor
        case .secondary:
            container = isEnabled && isPressed ? colors.bgBrandSubtle : colors.bgSurface
            content = isEnabled ? colors.textBrand : colors.textTertiary
            border = isEnabled ? colors.borderBrand : colors.borderStrong
        case .text:
            container = isEnabled && isPressed ? colors.bgBrandSubtle : .clear
            content = isEnabled ? colors.textBrand : colors.textDisabled
        case .inverse:
            let enabledContainer = isPressed ? ItdamPalette.gray700 : colors.bgInverse
            container = isEnabled ? enabledContainer : colors.bgCanvas
            content = isEnabled ? colors.textOnColor : colors.textTertiary
        }
    }
}

private enum PreviewValue {
    static let text = "다음"
    static let smallText = "수정하기"
}

#Preview {
    ComponentPreviewSurface {
        ForEach(ItdamButtonType.allCases, id: \.self) { type in
            ItdamButton(text: PreviewValue.text, type: type, fillsWidth: true) {}
            ItdamButton(text: PreviewValue.text, type: type, fillsWidth: true) {}
                .disabled(true)
            HStack(spacing: ItdamTheme.spacing.sm) {
                ItdamButton(text: PreviewValue.smallText, type: type, size: .small) {}
                ItdamButton(text: PreviewValue.smallText, type: type, size: .small) {}
                    .disabled(true)
            }
        }
    }
}
