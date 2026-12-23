//
//  ItdamFabButton.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SwiftUI

/// 파랑 그라데이션 동그라미 [+] 버튼, 홈의 추가 메뉴와 진료 전체보기의 일정 추가에 사용
///
/// 크기는 화면마다 달라 `size`로 받고, `isClose`면 더하기를 45도 돌린 [×]로 표시
struct ItdamFabButton: View {
    /// 화면 읽기용 이름
    let description: String
    let size: CGFloat
    var isClose = false
    let onClick: () -> Void

    var body: some View {
        Button(action: onClick) {
            Image(.icFabAdd)
                .resizable()
                .frame(width: FabValue.iconSize, height: FabValue.iconSize)
                .rotationEffect(isClose ? FabValue.closeRotation : .zero)
                .foregroundStyle(ItdamTheme.colors.iconOnColor)
                .frame(width: size, height: size)
                .background(FabValue.gradient, in: Circle())
                .shadow(color: FabValue.shadowColor, radius: FabValue.shadowRadius, y: FabValue.shadowY)
                .contentShape(Circle())
        }
        .dimsWhenPressed()
        .accessibilityLabel(description)
    }
}

/// 디자인 시스템에 없는 High fi 값
private enum FabValue {
    static let iconSize: CGFloat = 32
    static let closeRotation = Angle.degrees(45)
    /// 위에서 아래로 내려가며 왼쪽으로 조금 기울어진 방향
    static let gradient = LinearGradient(
        colors: [Color(hex: 0x006AFF), Color(hex: 0x009DFF)],
        startPoint: UnitPoint(x: 0.5784, y: 0),
        endPoint: UnitPoint(x: 0.4216, y: 1)
    )
    static let shadowColor = Color(hex: 0x6043FF).opacity(0.22)
    /// High fi 흐림 13의 절반, SwiftUI의 radius는 흐림 폭의 절반 기준
    static let shadowRadius: CGFloat = 6.5
    static let shadowY: CGFloat = 5
}

private enum PreviewValue {
    static let description = "추가"
    static let smallSize: CGFloat = 51
    static let largeSize: CGFloat = 64
}

#Preview {
    ComponentPreviewSurface {
        HStack(spacing: ItdamTheme.spacing.lg) {
            ItdamFabButton(description: PreviewValue.description, size: PreviewValue.smallSize) {}
            ItdamFabButton(description: PreviewValue.description, size: PreviewValue.largeSize) {}
            ItdamFabButton(description: PreviewValue.description, size: PreviewValue.smallSize, isClose: true) {}
        }
    }
}
