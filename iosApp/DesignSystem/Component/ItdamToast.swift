//
//  ItdamToast.swift
//  iosApp
//
//  Created by CHOI on 12/22/26.
//

import SwiftUI

/// 토스트에 띄울 글과 떠 있는 시간 관리
///
/// 보여 주는 동안 기다리지 않아 화면 이동이 밀리지 않고, 떠 있는 중에 새로 띄우면 새 토스트로 바꿔 시간을 다시 계산
@MainActor
@Observable
final class ItdamToastState {
    fileprivate private(set) var message: ToastMessage?
    @ObservationIgnored private var hideTask: Task<Void, Never>?

    /// 토스트 표시, 화면 읽기로도 안내
    func show(_ text: String) {
        message = ToastMessage(text: text)
        announce(text)
        hideTask?.cancel()
        hideTask = Task { [weak self] in
            try? await Task.sleep(for: ToastValue.duration)
            guard !Task.isCancelled else { return }
            self?.message = nil
        }
    }

    /// 저장 실패 토스트 표시, 화면이나 시트는 닫지 않고 입력한 내용을 그대로 둔 채 사용
    func showSaveFailedToast() {
        show(ToastValue.saveFailedText)
    }

    /// 떠 있는 토스트를 바로 제거, 토스트가 뜬 시트를 닫을 때 사용
    func dismiss() {
        hideTask?.cancel()
        message = nil
    }

    // 방금 누른 버튼을 읽는 소리에 묻히지 않도록 높은 순위로 안내
    private func announce(_ text: String) {
        var announcement = AttributedString(text)
        announcement.accessibilitySpeechAnnouncementPriority = .high
        AccessibilityNotification.Announcement(announcement).post()
    }
}

/// 같은 글을 다시 띄워도 새 토스트로 구분
private struct ToastMessage: Equatable {
    let id = UUID()
    let text: String
}

/// 화면 아래에 잠깐 떴다 사라지는 토스트 자리
///
/// 화면에서는 아래 버튼보다 안쪽 내용에 `overlay(alignment: .bottom)`으로 두어 버튼 바로 위에 표시
/// 시트는 화면의 토스트를 가리므로 `ItdamBottomSheet`의 `toastState`로 넘겨 시트 내용 아래에 표시
struct ItdamToastHost: View {
    let state: ItdamToastState

    var body: some View {
        ZStack {
            if let message = state.message {
                ToastBody(text: message.text)
                    .transition(.opacity)
            }
        }
        .animation(.default, value: state.message)
    }
}

private struct ToastBody: View {
    let text: String

    var body: some View {
        Text(text)
            .itdamTextStyle(ItdamTheme.typography.regular14)
            .foregroundStyle(ItdamTheme.colors.textOnColor)
            .padding(.horizontal, ItdamTheme.spacing.lg)
            .padding(.vertical, ItdamTheme.spacing.md)
            .frame(maxWidth: .infinity, minHeight: ToastValue.minHeight, alignment: .leading)
            .background(ItdamTheme.colors.bgInverse, in: RoundedRectangle(cornerRadius: ItdamTheme.radius.xs))
            .padding(ItdamTheme.spacing.md)
    }
}

private enum ToastValue {
    static let duration: Duration = .seconds(4)
    static let minHeight: CGFloat = 48
    static let saveFailedText = "저장하지 못했어요"
}

private enum PreviewValue {
    static let buttonText = "저장하기"
}

#Preview {
    ComponentPreviewSurface {
        ToastBody(text: ToastValue.saveFailedText)
    }
}

#Preview("아래 버튼 위") {
    @Previewable @State var toastState = ItdamToastState()

    Color.clear
        .overlay(alignment: .bottom) {
            ItdamToastHost(state: toastState)
        }
        .safeAreaInset(edge: .bottom) {
            ItdamBottomButton(text: PreviewValue.buttonText) { toastState.showSaveFailedToast() }
        }
}
