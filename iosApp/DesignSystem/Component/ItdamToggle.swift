//
//  ItdamToggle.swift
//  iosApp
//
//  Created by CHOI on 12/21/26.
//

import SwiftUI

/// 켜기 · 끄기 토글, 켜짐은 파랑 · 꺼짐은 회색 바탕에 흰 동그라미 표시
///
/// 화면 읽기에서는 시스템 스위치와 같게 읽히고, 읽는 이름은 쓰는 화면이 `accessibilityLabel`로 지정
struct ItdamToggle: View {
    @Binding var checked: Bool

    var body: some View {
        Button {
            checked.toggle()
        } label: {
            Capsule()
                .fill(checked ? ItdamTheme.colors.bgBrand : ItdamTheme.colors.bgDisabled)
                .frame(width: ToggleValue.trackWidth, height: ToggleValue.trackHeight)
                .overlay(alignment: checked ? .trailing : .leading) {
                    Circle()
                        .fill(ItdamTheme.colors.bgSurface)
                        .frame(width: ToggleValue.thumbSize, height: ToggleValue.thumbSize)
                        .padding(ItdamTheme.spacing.xxs)
                }
                .animation(.default, value: checked)
                .minTouchArea()
        }
        .dimsWhenPressed()
        .accessibilityRepresentation {
            Toggle(isOn: $checked) { EmptyView() }
        }
    }
}

private enum ToggleValue {
    static let trackWidth: CGFloat = 44
    static let trackHeight: CGFloat = 26
    static let thumbSize: CGFloat = 22
}

#Preview {
    @Previewable @State var on = true
    @Previewable @State var off = false
    ComponentPreviewSurface {
        ItdamToggle(checked: $on)
        ItdamToggle(checked: $off)
    }
}
