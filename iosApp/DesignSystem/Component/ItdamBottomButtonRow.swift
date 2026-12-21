//
//  ItdamBottomButtonRow.swift
//  iosApp
//
//  Created by CHOI on 12/21/26.
//

import SwiftUI

/// 화면 아래에 작은 [건너뛰기]와 넓은 [다음으로]를 나란히 두는 버튼 줄
///
/// 불러오는 중 · 저장 중에는 `nextEnabled` · `skipEnabled`로 버튼마다 따로 비활성
/// [다음으로]를 누를 수 없는 이유 한 줄은 쓰는 화면이 버튼 줄 위에 배치
struct ItdamBottomButtonRow: View {
    let skipText: String
    let nextText: String
    var nextEnabled = true
    var skipEnabled = true
    let onSkip: () -> Void
    let onNext: () -> Void

    var body: some View {
        HStack(spacing: ItdamTheme.spacing.md) {
            SkipButton(text: skipText, onClick: onSkip)
                .disabled(!skipEnabled)
                // [건너뛰기]가 글자 폭만큼 먼저 차지하고 [다음으로]가 남은 폭을 모두 사용
                .layoutPriority(BottomButtonRowValue.skipLayoutPriority)
            ItdamButton(text: nextText, fillsWidth: true, fillsHeight: true, onClick: onNext)
                .disabled(!nextEnabled)
        }
        // 글자가 커져 한쪽 버튼이 두 줄이 되어도 두 버튼을 같은 높이로 표시
        .fixedSize(horizontal: false, vertical: true)
        .bottomButtonPadding()
    }
}

/// 버튼 줄 왼쪽의 작은 [건너뛰기] 버튼, 옅은 회색 바탕에 회색 글자, 꺼지면 흐린 글자
private struct SkipButton: View {
    let text: String
    let onClick: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: onClick) {
            Text(text)
                .itdamTextStyle(ItdamTheme.typography.semiBold16)
                .foregroundStyle(isEnabled ? ItdamTheme.colors.textTertiary : ItdamTheme.colors.textDisabled)
                .multilineTextAlignment(.center)
                // 높이가 옆 버튼과 같도록 같은 안쪽 여백 사용
                .padding(ItdamTheme.spacing.lg)
                .frame(minHeight: ComponentDefaults.minTouchSize, maxHeight: .infinity)
                .background(ItdamTheme.colors.bgCanvas, in: RoundedRectangle(cornerRadius: ItdamTheme.radius.md))
                .minTouchArea()
        }
        .dimsWhenPressed(drawsDisabled: true)
    }
}

private enum BottomButtonRowValue {
    /// 기본값 0보다 높아 폭을 먼저 받는 우선순위
    static let skipLayoutPriority: Double = 1
}

private enum PreviewValue {
    static let skipText = "건너뛰기"
    static let nextText = "다음으로"
}

#Preview {
    ComponentPreviewSurface {
        ItdamBottomButtonRow(skipText: PreviewValue.skipText, nextText: PreviewValue.nextText, onSkip: {}, onNext: {})
        ItdamBottomButtonRow(
            skipText: PreviewValue.skipText,
            nextText: PreviewValue.nextText,
            nextEnabled: false,
            skipEnabled: false,
            onSkip: {},
            onNext: {}
        )
    }
}
