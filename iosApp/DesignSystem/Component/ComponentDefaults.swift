//
//  ComponentDefaults.swift
//  iosApp
//
//  Created by CHOI on 12/21/26.
//

import SwiftUI

// 토큰에 없는 High fi 값은 가장 가까운 디자인 시스템 값에 맞추고, 누르는 컴포넌트의 높이는 minTouchSize 이상

/// 공용 컴포넌트가 함께 쓰는 값
enum ComponentDefaults {
    /// 누르는 컴포넌트의 최소 크기
    static let minTouchSize: CGFloat = 48
    /// 테두리 굵기
    static let borderWidth: CGFloat = 1
    /// 아이콘 기본 크기
    static let iconSize: CGFloat = 24
    /// 팝업 뒤 어두운 배경색, 검정 40%
    static let scrimColor = Color.black.opacity(0.4)
}

extension View {
    /// 보이는 크기는 그대로 두고 자리와 누르는 영역을 최소 크기까지 확보, 버튼 라벨 안에서 사용
    func minTouchArea() -> some View {
        frame(minWidth: ComponentDefaults.minTouchSize, minHeight: ComponentDefaults.minTouchSize)
            .contentShape(Rectangle())
    }

    /// 자리는 차지하지 않고 누르는 영역만 최소 크기까지 확대, 좁은 줄에 놓는 작은 아이콘 버튼 전용
    func expandedTouchArea(from visibleSize: CGFloat) -> some View {
        contentShape(Rectangle().inset(by: (visibleSize - ComponentDefaults.minTouchSize) * TouchArea.oneSideShare))
    }

    /// 눌림 색이 따로 없는 컴포넌트의 눌림 · 꺼짐 표시, iOS 기본 동작으로 흐리게 표시
    ///
    /// `drawsDisabled`는 꺼진 색을 직접 그리는 컴포넌트에서 켜고, 이때는 꺼진 동안의 시스템 흐림 효과를 제외
    func dimsWhenPressed(drawsDisabled: Bool = false) -> some View {
        modifier(DimsWhenPressedModifier(drawsDisabled: drawsDisabled))
    }
}

/// 모자란 크기를 양쪽에 나누는 비율
private enum TouchArea {
    static let oneSideShare: CGFloat = 0.5
}

/// 기본은 시스템 스타일, 꺼진 색을 직접 그리는 컴포넌트는 꺼진 동안만 라벨을 그대로 표시하는 스타일로 교체
private struct DimsWhenPressedModifier: ViewModifier {
    let drawsDisabled: Bool
    @Environment(\.isEnabled) private var isEnabled

    func body(content: Content) -> some View {
        if drawsDisabled, !isEnabled {
            content.buttonStyle(UnchangedButtonStyle())
        } else {
            content.buttonStyle(.plain)
        }
    }
}

/// 라벨을 그대로 표시하는 버튼 스타일
private struct UnchangedButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}
