//
//  ItdamAddButton.swift
//  iosApp
//
//  Created by CHOI on 12/21/26.
//

import SwiftUI

/// 추가 버튼 바탕색 종류
enum ItdamAddButtonColor {
    /// 파랑, 문진 기록 답
    case brand
    /// 검정, 진료 메모
    case inverse
}

/// + 아이콘과 글자를 둔 작은 추가 버튼(예: + 추가하기), 입력 칸 오른쪽 아래에 배치
///
/// `.disabled(_:)`로 끄면 옅은 회색 바탕에 회색 글자로 표시
struct ItdamAddButton: View {
    let text: String
    var color: ItdamAddButtonColor = .brand
    let onClick: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let colors = ItdamTheme.colors
        Button(action: onClick) {
            HStack(spacing: ItdamTheme.spacing.sm) {
                Image(.icAdd)
                    .resizable()
                    .frame(width: AddButtonValue.iconSize, height: AddButtonValue.iconSize)
                    .accessibilityHidden(true)
                Text(text)
                    .itdamTextStyle(ItdamTheme.typography.semiBold14)
            }
            .foregroundStyle(isEnabled ? colors.textOnColor : colors.textTertiary)
            .padding(.horizontal, ItdamTheme.spacing.lg)
            .frame(minHeight: ComponentDefaults.minTouchSize)
            .background(isEnabled ? color.background : colors.bgCanvas, in: RoundedRectangle(cornerRadius: ItdamTheme.radius.md))
            .contentShape(Rectangle())
        }
        .dimsWhenPressed(drawsDisabled: true)
    }
}

extension ItdamAddButtonColor {
    fileprivate var background: Color {
        switch self {
        case .brand: ItdamTheme.colors.bgBrand
        case .inverse: ItdamTheme.colors.bgInverse
        }
    }
}

private enum AddButtonValue {
    static let iconSize: CGFloat = 20
}

private enum PreviewValue {
    static let text = "추가하기"
}

#Preview {
    ComponentPreviewSurface {
        ItdamAddButton(text: PreviewValue.text) {}
        ItdamAddButton(text: PreviewValue.text, color: .inverse) {}
        ItdamAddButton(text: PreviewValue.text) {}
            .disabled(true)
    }
}
