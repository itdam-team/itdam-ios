//
//  ItdamDialog.swift
//  iosApp
//
//  Created by CHOI on 12/22/26.
//

import SwiftUI

extension View {
    /// 화면 가운데에 팝업 표시, 뒤를 어둡게 하고 화면 좌우를 비운 자리에 `dialog`를 배치
    ///
    /// 바깥을 누르거나 화면 읽기의 뒤로 동작을 하면 팝업만 닫은 뒤 `onDismiss` 호출, 버튼으로 닫을 때는 호출 대상에서 제외
    /// `dialog`에는 `ItdamDialog`나 `ItdamDialogBox`를 배치, 시트 위에 띄울 때는 시트 내용에 지정
    func itdamDialog<Dialog: View>(
        isPresented: Binding<Bool>,
        onDismiss: @escaping () -> Void = {},
        @ViewBuilder dialog: @escaping () -> Dialog
    ) -> some View {
        modifier(DialogModifier(isPresented: isPresented, onDismiss: onDismiss, dialog: dialog))
    }
}

/// 시스템의 전체 화면 창을 투명하게 띄우고, 창이 올라오는 움직임 대신 팝업이 서서히 나타나고 사라지도록 처리
private struct DialogModifier<Dialog: View>: ViewModifier {
    @Binding var isPresented: Bool
    let onDismiss: () -> Void
    @ViewBuilder let dialog: () -> Dialog

    @State private var window = DialogWindowState()

    func body(content: Content) -> some View {
        content
            .fullScreenCover(isPresented: $window.isOpen) {
                DialogWindow(state: window, onDismiss: dismiss, dialog: dialog)
                    .presentationBackground(.clear)
            }
            .onChange(of: isPresented, initial: true) { _, isPresented in
                if isPresented { open() } else { close() }
            }
    }

    private func dismiss() {
        guard isPresented else { return }
        isPresented = false
        onDismiss()
    }

    private func open() {
        // 사라지는 중에 다시 열면 이미 떠 있는 창을 그대로 사용
        if window.isOpen { withAnimation { window.isVisible = true } }
        // iOS 18의 시트 안에서는 화면을 갱신하는 도중에 연 창이 다음 갱신 때까지 뜨지 않아, 갱신이 끝난 뒤에 열도록 처리
        Task {
            if isPresented { setWindowOpen(true) }
        }
    }

    private func close() {
        withAnimation {
            window.isVisible = false
        } completion: {
            if !isPresented { setWindowOpen(false) }
        }
    }

    private func setWindowOpen(_ isOpen: Bool) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) { window.isOpen = isOpen }
    }
}

/// 팝업 창이 떠 있는지와 그 안의 팝업이 보이는지, 창 안의 화면이 바로 갱신되도록 창과 함께 사용
@MainActor
@Observable
private final class DialogWindowState {
    var isOpen = false
    var isVisible = false
}

/// 팝업 창의 안쪽, 어두운 배경과 가운데에 놓인 팝업
private struct DialogWindow<Dialog: View>: View {
    let state: DialogWindowState
    let onDismiss: () -> Void
    @ViewBuilder let dialog: () -> Dialog

    var body: some View {
        ZStack {
            ComponentDefaults.scrimColor
                .ignoresSafeArea()
                .onTapGesture(perform: onDismiss)
                .accessibilityHidden(true)
            dialog()
                .padding(.horizontal, ItdamTheme.spacing.xl)
        }
        .opacity(state.isVisible ? 1 : 0)
        .accessibilityElement(children: .contain)
        .accessibilityAction(.escape, onDismiss)
        .onAppear { withAnimation { state.isVisible = true } }
    }
}

/// 가운데 정렬한 제목 · 안내와 아래 버튼을 담은 팝업, `itdamDialog(isPresented:)` 안에 배치
///
/// `buttons`에는 `ItdamDialogButtons` 사용
struct ItdamDialog<Buttons: View>: View {
    let title: String
    var message: String?
    @ViewBuilder let buttons: Buttons

    var body: some View {
        ItdamDialogBox {
            VStack(spacing: ItdamTheme.spacing.xs) {
                Text(title)
                    .itdamTextStyle(ItdamTheme.typography.semiBold16)
                    .foregroundStyle(ItdamTheme.colors.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                if let message {
                    Text(message)
                        .itdamTextStyle(ItdamTheme.typography.medium14)
                        .foregroundStyle(ItdamTheme.colors.textTertiary)
                }
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
        } buttons: {
            buttons
        }
    }
}

/// 팝업의 둥근 흰 상자, 내용이 화면보다 길면 `content`만 스크롤하고 `buttons`는 항상 표시
struct ItdamDialogBox<Content: View, Buttons: View>: View {
    @ViewBuilder let content: Content
    @ViewBuilder let buttons: Buttons

    var body: some View {
        VStack(spacing: ItdamTheme.spacing.lg) {
            ViewThatFits(in: .vertical) {
                content
                ScrollView { content }
            }
            buttons
                .layoutPriority(DialogValue.buttonsLayoutPriority)
        }
        .frame(maxWidth: .infinity)
        .padding(ItdamTheme.spacing.xl)
        .background(ItdamTheme.colors.bgSurface, in: RoundedRectangle(cornerRadius: ItdamTheme.radius.xxl))
    }
}

/// 팝업 아래 버튼 두 개, 왼쪽 검정 `dismissText` · 오른쪽 파랑 `confirmText`를 같은 폭과 높이로 표시
struct ItdamDialogButtons: View {
    let dismissText: String
    let onDismiss: () -> Void
    let confirmText: String
    let onConfirm: () -> Void

    var body: some View {
        HStack(spacing: ItdamTheme.spacing.md) {
            ItdamButton(text: dismissText, type: .inverse, fillsWidth: true, fillsHeight: true, onClick: onDismiss)
            ItdamButton(text: confirmText, fillsWidth: true, fillsHeight: true, onClick: onConfirm)
        }
        // 글자가 커져 한쪽 버튼이 여러 줄이 되어도 두 버튼을 같은 높이로 표시
        .fixedSize(horizontal: false, vertical: true)
    }
}

private enum DialogValue {
    /// 기본값 0보다 높아 버튼이 높이를 먼저 받는 우선순위
    static let buttonsLayoutPriority: Double = 1
}

private enum PreviewValue {
    static let title = "진료를 종료하시겠어요?"
    static let message = "지금까지 입력한 내용이 저장됩니다"
    static let dismissText = "아니요"
    static let confirmText = "네"
    static let openText = "팝업 열기"
}

#Preview {
    ComponentPreviewSurface {
        ItdamDialog(title: PreviewValue.title, message: PreviewValue.message) {
            ItdamDialogButtons(dismissText: PreviewValue.dismissText, onDismiss: {}, confirmText: PreviewValue.confirmText, onConfirm: {})
        }
        .padding(ItdamTheme.spacing.lg)
        .background(ItdamTheme.colors.bgCanvas)
    }
}

#Preview("팝업") {
    @Previewable @State var isPresented = true

    ItdamButton(text: PreviewValue.openText) { isPresented = true }
        .itdamDialog(isPresented: $isPresented) {
            ItdamDialog(title: PreviewValue.title, message: PreviewValue.message) {
                ItdamDialogButtons(
                    dismissText: PreviewValue.dismissText,
                    onDismiss: { isPresented = false },
                    confirmText: PreviewValue.confirmText,
                    onConfirm: { isPresented = false }
                )
            }
        }
}
