//
//  ItdamChip.swift
//  iosApp
//
//  Created by CHOI on 12/21/26.
//

import SwiftUI

/// 둥근 칩, `onClick`이 있으면 눌러서 고르는 칩이고 없으면 표시만 하는 칩
///
/// 고르지 않은 칩은 옅은 회색 바탕, 고른 칩은 파랑 바탕에 흰 글자
/// `.disabled(_:)`로 끄면 흐린 글자로 바꾸고 고른 칩은 회색 바탕
struct ItdamChip: View {
    let text: String
    var selected = false
    var onClick: (() -> Void)?
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        if let onClick {
            Button(action: onClick) {
                // 칩은 작게 보이되 누르는 영역은 최소 크기 확보
                chip.minTouchArea()
            }
            .dimsWhenPressed(drawsDisabled: true)
            .accessibilityAddTraits(selected ? .isSelected : [])
        } else {
            chip
        }
    }

    private var chip: some View {
        Text(text)
            .itdamTextStyle(ItdamTheme.typography.medium14)
            .foregroundStyle(contentColor)
            .multilineTextAlignment(.center)
            .padding(.horizontal, ItdamTheme.spacing.lg)
            .padding(.vertical, ItdamTheme.spacing.sm)
            .background(containerColor, in: RoundedRectangle(cornerRadius: ItdamTheme.radius.full))
    }

    private var containerColor: Color {
        guard selected else { return ItdamTheme.colors.bgCanvas }
        return isEnabled ? ItdamTheme.colors.bgBrand : ItdamTheme.colors.bgSurfaceSubtle
    }

    private var contentColor: Color {
        guard isEnabled else { return ItdamTheme.colors.textDisabled }
        return selected ? ItdamTheme.colors.textOnColor : ItdamTheme.colors.textSecondary
    }
}

private enum PreviewValue {
    static let chips = ["A", "B", "AB", "O"]
    static let selectedChip = "AB"
    static let labelChip = "식후"
}

#Preview {
    ComponentPreviewSurface {
        ForEach([true, false], id: \.self) { isEnabled in
            FlowRow {
                ForEach(PreviewValue.chips, id: \.self) { chip in
                    ItdamChip(text: chip, selected: chip == PreviewValue.selectedChip) {}
                }
            }
            .disabled(!isEnabled)
        }
        ItdamChip(text: PreviewValue.labelChip)
    }
}
