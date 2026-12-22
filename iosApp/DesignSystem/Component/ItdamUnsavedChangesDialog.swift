//
//  ItdamUnsavedChangesDialog.swift
//  iosApp
//
//  Created by CHOI on 12/22/26.
//

import SwiftUI

/// 저장하지 않은 입력이 있을 때 뒤로 가면 띄우는 확인 팝업, `itdamDialog(isPresented:)` 안에 배치
///
/// [취소]는 `onDismiss`로 팝업만 닫고 입력을 유지, [나가기]는 `onLeave`로 저장하지 않고 나가기 처리
struct ItdamUnsavedChangesDialog: View {
    let onDismiss: () -> Void
    let onLeave: () -> Void

    var body: some View {
        ItdamDialog(title: UnsavedChangesText.title) {
            ItdamDialogButtons(
                dismissText: UnsavedChangesText.cancel,
                onDismiss: onDismiss,
                confirmText: UnsavedChangesText.leave,
                onConfirm: onLeave
            )
        }
    }
}

private enum UnsavedChangesText {
    static let title = "저장하지 않고 나갈까요?"
    static let cancel = "취소"
    static let leave = "나가기"
}

#Preview {
    ComponentPreviewSurface {
        ItdamUnsavedChangesDialog(onDismiss: {}, onLeave: {})
            .padding(ItdamTheme.spacing.lg)
            .background(ItdamTheme.colors.bgCanvas)
    }
}
