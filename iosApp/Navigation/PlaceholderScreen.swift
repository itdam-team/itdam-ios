//
//  PlaceholderScreen.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SwiftUI

// 임시 - 화면마다 실제 화면이 나오면 교체

/// 임시 화면의 버튼 하나, `sheet`가 있으면 그 시트 · 팝업을 열고 없으면 `onClick` 호출
///
/// `condition`은 들어온 경로나 상태에 따라 갈 곳이 달라질 때 어느 경우인지 표시
@MainActor
struct PlaceholderAction {
    let text: String
    var target: ItdamRoute?
    var condition: String?
    var sheet: PlaceholderSheet?
    var onClick: (ItdamNavigator) -> Void

    /// 시트 · 팝업을 여는 버튼, 홈 위의 팝업처럼 여는 상태가 따로 있으면 `onClick`에서 열기
    init(_ text: String, condition: String? = nil, sheet: PlaceholderSheet, onClick: @escaping (ItdamNavigator) -> Void = { _ in }) {
        self.text = text
        self.condition = condition
        self.sheet = sheet
        self.onClick = onClick
    }

    /// 화면에 머문 채 `onClick`만 하는 버튼
    init(_ text: String, onClick: @escaping (ItdamNavigator) -> Void) {
        self.text = text
        self.onClick = onClick
    }

    /// `target`으로 가는 버튼, `onClick`이 없으면 쌓인 화면까지 되돌아가거나 새로 열기
    init(_ text: String, to target: ItdamRoute, condition: String? = nil, onClick: ((ItdamNavigator) -> Void)? = nil) {
        self.text = text
        self.target = target
        self.condition = condition
        self.onClick = onClick ?? { $0.stack.navigateOrReturn(target) }
    }

    fileprivate var label: String {
        guard let targetTitle = sheet?.info.placeholderTitle ?? target?.placeholderTitle else { return text }
        return text + PlaceholderValue.arrow + targetTitle
    }
}

/// 연 화면 위에 띄우는 임시 시트 · 팝업, 라우트가 아닌 연 화면의 상태
@MainActor
struct PlaceholderSheet {
    let info: ScreenInfo
    var isDialog = false
    var actions: [PlaceholderAction] = []
}

/// 실제 화면이 나오기 전까지 쓰는 공용 임시 화면, 화면 번호 · 이름과 이동 버튼만 표시
struct PlaceholderScreen: View {
    let route: ItdamRoute
    let actions: [PlaceholderAction]

    @Environment(ItdamNavigator.self) private var navigator
    @State private var openedSheet: PlaceholderSheet?

    var body: some View {
        VStack(spacing: 0) {
            ItdamTopBar(title: route.placeholderTitle, onBack: route == navigator.stack.root ? nil : { navigator.stack.back() })
            PlaceholderBody(actions: actions, onAction: run)
        }
        .background(ItdamTheme.colors.bgSurface)
        .sheet(isPresented: isOpen(asDialog: false)) {
            if let openedSheet {
                ItdamBottomSheet(title: openedSheet.info.placeholderTitle) {
                    PlaceholderActionList(actions: openedSheet.actions, onAction: run)
                }
            }
        }
        .itdamDialog(isPresented: isOpen(asDialog: true)) {
            if let openedSheet {
                PlaceholderDialog(sheet: openedSheet, onAction: run) { self.openedSheet = nil }
            }
        }
    }

    /// 시트 안의 버튼도 같은 처리, 시트를 닫은 뒤 이동
    private func run(_ action: PlaceholderAction) {
        openedSheet = action.sheet
        if action.sheet == nil { action.onClick(navigator) }
    }

    private func isOpen(asDialog isDialog: Bool) -> Binding<Bool> {
        Binding(
            get: { openedSheet?.isDialog == isDialog },
            set: { if !$0, openedSheet?.isDialog == isDialog { openedSheet = nil } }
        )
    }
}

/// 임시 팝업, 화면 번호 · 이름과 이동 버튼 아래에 [닫기] 표시
struct PlaceholderDialog: View {
    let sheet: PlaceholderSheet
    let onAction: (PlaceholderAction) -> Void
    let onClose: () -> Void

    var body: some View {
        ItdamDialog(title: sheet.info.placeholderTitle) {
            VStack(spacing: ItdamTheme.spacing.sm) {
                PlaceholderActionList(actions: sheet.actions, onAction: onAction)
                ItdamButton(text: PlaceholderValue.closeText, type: .text, fillsWidth: true, onClick: onClose)
            }
        }
    }
}

/// 이동 버튼 목록을 담은 스크롤 영역
private struct PlaceholderBody: View {
    let actions: [PlaceholderAction]
    let onAction: (PlaceholderAction) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: ItdamTheme.spacing.md) {
                PlaceholderActionList(actions: actions, onAction: onAction)
                #if DEBUG
                    DebugSignupStageButton()
                #endif
            }
            .padding(ItdamTheme.spacing.xl)
        }
    }
}

/// 이동 버튼 목록, 05-01 건강 카드 시트의 내용에도 사용
struct PlaceholderActionList: View {
    let actions: [PlaceholderAction]
    let onAction: (PlaceholderAction) -> Void

    var body: some View {
        VStack(spacing: ItdamTheme.spacing.md) {
            ForEach(Array(actions.enumerated()), id: \.offset) { _, action in
                VStack(spacing: ItdamTheme.spacing.xs) {
                    if let condition = action.condition {
                        Text(condition)
                            .itdamTextStyle(ItdamTheme.typography.regular14)
                            .foregroundStyle(ItdamTheme.colors.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    ItdamButton(text: action.label, type: .secondary, fillsWidth: true) { onAction(action) }
                }
            }
        }
    }
}

extension ScreenInfo {
    /// 임시 화면에 표시하는 화면 번호와 이름
    var placeholderTitle: String { "\(number) \(title)" }
}

extension ItdamRoute {
    /// 임시 화면에 표시하는 화면 번호와 이름, 번호 없는 화면은 이름만 표시
    fileprivate var placeholderTitle: String {
        if let screenInfo { return screenInfo.placeholderTitle }
        return switch self {
        case .visitScheduleDone: PlaceholderValue.visitScheduleDoneTitle
        case .envelopeCapture: PlaceholderValue.envelopeCaptureTitle
        default: ""
        }
    }
}

/// 임시 - 저장소를 연결하면 실제 값으로 교체, 임시 화면이 다음 화면에 넘기는 가상 값
enum PlaceholderSample {
    static let visitId = "sample-visit"
    static let bundleId = "sample-bundle"
    static let bundleName = "가상 약봉투"
}

private enum PlaceholderValue {
    static let arrow = " → "
    static let closeText = "닫기"
    static let visitScheduleDoneTitle = "진료 일정 등록 완료"
    static let envelopeCaptureTitle = "약봉투 촬영"
}

private enum PreviewValue {
    static let text = "전체 일정 보기"
    static let sheetText = "시간대별 체크"
    static let condition = "필요할 때 먹는 약이 들어 있을 때"
}

#Preview {
    PlaceholderScreen(
        route: .home,
        actions: [
            PlaceholderAction(PreviewValue.text, to: .visitList),
            PlaceholderAction(
                PreviewValue.sheetText,
                condition: PreviewValue.condition,
                sheet: PlaceholderSheet(info: .asNeededMedicationDialog, isDialog: true)
            ),
        ]
    )
    .environment(ItdamNavigator())
    .previewContainer()
}
