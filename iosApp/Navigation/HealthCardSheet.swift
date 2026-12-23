//
//  HealthCardSheet.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SwiftUI

// 임시 - 건강 카드 화면을 만들 때 시트의 모양과 내용 교체

/// 02-01 홈 위에 펼쳐지는 05-01 건강 카드 시트의 틀, 화면 높이의 약 3분의 2까지 올라오고 넘치는 내용은 시트 안에서 스크롤
///
/// [건강카드 닫기] · 아래로 밀기 · 어두운 바깥으로 닫고, 완전히 접힌 뒤 `onCollapsed` 호출
/// 홈 안에 그려 다른 화면으로 가면 홈과 함께 밀려나고, 뒤로 돌아오면 펼친 그대로 표시
struct HealthCardSheet<Content: View>: View {
    let onCollapsed: () -> Void
    @ViewBuilder let content: Content

    @State private var isExpanded = false
    @State private var dragDistance: CGFloat = 0
    @State private var isContentAtTop = true

    var body: some View {
        GeometryReader { proxy in
            let bottomInset = proxy.safeAreaInsets.bottom
            let height = (proxy.size.height + proxy.safeAreaInsets.top + bottomInset) * SheetValue.heightRatio
            ZStack(alignment: .bottom) {
                HomeOverlayStyle.scrimColor
                    .opacity(isExpanded ? 1 - dragDistance / height : 0)
                    .ignoresSafeArea()
                    .onTapGesture(perform: close)
                    .accessibilityHidden(true)
                panel(height: height)
                    .frame(height: height - bottomInset)
                    .offset(y: isExpanded ? dragDistance : height)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, close)
        .onAppear { withAnimation { isExpanded = true } }
    }

    private func panel(height: CGFloat) -> some View {
        VStack(spacing: 0) {
            ItdamButton(text: SheetValue.closeText, type: .text, fillsWidth: true, onClick: close)
                .padding(.top, ItdamTheme.spacing.md)
                .simultaneousGesture(closingDrag(height: height))
            ScrollView {
                content
                    .padding(ItdamTheme.spacing.xl)
            }
            .scrollBounceBehavior(.basedOnSize)
            // 시트를 끌어내리는 동안 안쪽 내용이 함께 움직이지 않도록 고정
            .scrollDisabled(dragDistance > 0)
            .onScrollGeometryChange(for: Bool.self) {
                $0.contentOffset.y + $0.contentInsets.top <= 0
            } action: { _, isAtTop in
                isContentAtTop = isAtTop
            }
            // 내용이 맨 위에 있을 때만 끌어내리기로 처리하고, 그 밖에는 내용 스크롤
            .simultaneousGesture(closingDrag(height: height), isEnabled: isContentAtTop)
        }
        .background {
            UnevenRoundedRectangle(topLeadingRadius: ItdamTheme.radius.md, topTrailingRadius: ItdamTheme.radius.md)
                .fill(ItdamTheme.colors.bgSurface)
                .ignoresSafeArea(edges: .bottom)
        }
    }

    /// 절반 넘게 끌어내리거나 빠르게 밀면 닫고, 아니면 제자리로 복귀
    private func closingDrag(height: CGFloat) -> some Gesture {
        DragGesture(coordinateSpace: .global)
            .onChanged { dragDistance = max(0, $0.translation.height) }
            .onEnded { drag in
                if drag.predictedEndTranslation.height > height * SheetValue.closingRatio {
                    close()
                } else {
                    withAnimation { dragDistance = 0 }
                }
            }
    }

    private func close() {
        withAnimation {
            isExpanded = false
        } completion: {
            onCollapsed()
        }
    }
}

private enum SheetValue {
    static let heightRatio: CGFloat = 2 / 3
    static let closingRatio: CGFloat = 0.5
    static let closeText = "건강카드 닫기"
}

private enum PreviewValue {
    static let content = "건강 카드 내용"
}

#Preview {
    ItdamTheme.colors.bgSurface
        .overlay {
            HealthCardSheet(onCollapsed: {}) { Text(PreviewValue.content) }
        }
}
