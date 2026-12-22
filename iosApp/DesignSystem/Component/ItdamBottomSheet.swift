//
//  ItdamBottomSheet.swift
//  iosApp
//
//  Created by CHOI on 12/22/26.
//

import SwiftUI

/// 아래에서 올라오는 시트의 안쪽 틀, 손잡이 · 시트 머리글(제목과 × 닫기 버튼) · 내용 표시
///
/// `.sheet(isPresented:)` 안에 두어 사용, × · 바깥 · 아래로 끌기로 시트가 내려간 뒤 닫히고 아래 화면은 그대로 유지
/// 시트 높이는 내용에 맞추고, 내용이 화면보다 길면 머리글과 토스트는 그대로 둔 채 내용만 스크롤
/// 시트에서 띄울 토스트는 `toastState`로 넘겨 내용 아래에 표시, 맨 아래 버튼을 가리지 않고 떠 있는 동안만 시트 길이가 그만큼 증가
/// `dismissible`이 거짓인 동안은 어떤 방법으로도 닫히지 않고, ×는 모양을 그대로 두고 눌러도 무시
struct ItdamBottomSheet<Content: View>: View {
    var title: String?
    var toastState: ItdamToastState?
    var dismissible = true
    @ViewBuilder let content: Content

    @Environment(\.dismiss) private var dismiss
    @State private var headerHeight: CGFloat = 0
    @State private var contentHeight: CGFloat = 0
    @State private var toastHeight: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: title, onClose: closeSheet)
                .onHeightChange { headerHeight = $0 }
            ScrollView {
                VStack(alignment: .leading, spacing: ItdamTheme.spacing.lg) {
                    content
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding([.horizontal, .bottom], ItdamTheme.spacing.xl)
                .onHeightChange { contentHeight = $0 }
            }
            .scrollBounceBehavior(.basedOnSize)
            if let toastState {
                ItdamToastHost(state: toastState)
                    .onHeightChange { toastHeight = $0 }
            }
        }
        .presentationDetents([.height(headerHeight + contentHeight + toastHeight)])
        .presentationCornerRadius(ItdamTheme.radius.md)
        .presentationBackground(ItdamTheme.colors.bgSurface)
        .presentationDragIndicator(.hidden)
        .interactiveDismissDisabled(!dismissible)
    }

    private func closeSheet() {
        guard dismissible else { return }
        dismiss()
    }
}

/// 시트 위쪽의 손잡이와 제목 · × 닫기 버튼
private struct SheetHeader: View {
    let title: String?
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                // 맞는 색 역할이 없어 원색을 사용
                .fill(ItdamPalette.gray300)
                .frame(width: SheetValue.handleWidth, height: SheetValue.handleHeight)
                .padding(.top, ItdamTheme.spacing.md)
            HStack(spacing: 0) {
                Text(title ?? "")
                    .itdamTextStyle(ItdamTheme.typography.semiBold20)
                    .foregroundStyle(ItdamTheme.colors.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityHidden(title == nil)
                closeButton
            }
            .padding(.horizontal, ItdamTheme.spacing.xl)
            .padding(.bottom, ItdamTheme.spacing.lg)
        }
    }

    private var closeButton: some View {
        Button(action: onClose) {
            Image(.icClose)
                .resizable()
                .frame(width: ComponentDefaults.iconSize, height: ComponentDefaults.iconSize)
                .foregroundStyle(ItdamTheme.colors.iconDefault)
                // 누르는 영역은 최소 크기로 두고 아이콘은 시트 오른쪽 여백에 맞춰 배치
                .frame(width: ComponentDefaults.minTouchSize, height: ComponentDefaults.minTouchSize, alignment: .trailing)
                .contentShape(Rectangle())
        }
        .dimsWhenPressed()
        .accessibilityLabel(SheetValue.closeText)
    }
}

extension View {
    fileprivate func onHeightChange(_ action: @escaping (CGFloat) -> Void) -> some View {
        onGeometryChange(for: CGFloat.self, of: \.size.height, action: action)
    }
}

private enum SheetValue {
    static let handleWidth: CGFloat = 68
    static let handleHeight: CGFloat = 6
    static let closeText = "닫기"
}

private enum PreviewValue {
    static let title = "언제였나요?"
    static let openText = "시트 열기"
    static let buttonText = "선택 완료"
}

#Preview {
    ComponentPreviewSurface {
        SheetHeader(title: PreviewValue.title) {}
        SheetHeader(title: nil) {}
    }
}

#Preview("시트") {
    @Previewable @State var isPresented = true
    @Previewable @State var toastState = ItdamToastState()

    ItdamButton(text: PreviewValue.openText) { isPresented = true }
        .sheet(isPresented: $isPresented) {
            ItdamBottomSheet(title: PreviewValue.title, toastState: toastState) {
                ItdamButton(text: PreviewValue.buttonText, fillsWidth: true) { toastState.showSaveFailedToast() }
            }
        }
}
