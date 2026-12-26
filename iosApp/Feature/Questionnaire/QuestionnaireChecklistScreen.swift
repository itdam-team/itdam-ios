//
//  QuestionnaireChecklistScreen.swift
//  iosApp
//
//  Created by CHOI on 12/26/26.
//

import SharedLogic
import SwiftUI

/// 01-04 문진 체크리스트, 문진 항목의 상태를 보여 주고 누른 항목 화면으로 이동
///
/// 작성 완료 항목은 수정으로, 건너뜀 · 미응답 항목은 처음 작성으로 열기
/// `isAfterSignup`이면 뒤로 버튼도 `onFinish`를 호출해 건강 카드가 펼쳐진 홈으로 이동
struct QuestionnaireChecklistScreen: View {
    let isAfterSignup: Bool
    let onItemClick: (_ item: QuestionnaireItem, _ editing: Bool) -> Void
    let onBack: () -> Void
    let onFinish: () -> Void
    @Environment(\.sharedContainer) private var container

    var body: some View {
        QuestionnaireChecklistLoader(
            viewModel: QuestionnaireChecklistViewModel(statusLoader: container.questionnaireStatusLoader, isAfterSignup: isAfterSignup),
            onItemClick: onItemClick,
            onBack: onBack,
            onFinish: onFinish
        )
    }
}

/// 화면에 들어올 때마다 항목 상태를 새로 조회, [다시 시도]를 누르면 다시 조회
private struct QuestionnaireChecklistLoader: View {
    let onItemClick: (QuestionnaireItem, Bool) -> Void
    let onBack: () -> Void
    let onFinish: () -> Void
    @State private var viewModel: QuestionnaireChecklistViewModel
    @State private var attempt = 0

    init(
        viewModel: QuestionnaireChecklistViewModel,
        onItemClick: @escaping (QuestionnaireItem, Bool) -> Void,
        onBack: @escaping () -> Void,
        onFinish: @escaping () -> Void
    ) {
        _viewModel = State(initialValue: viewModel)
        self.onItemClick = onItemClick
        self.onBack = onBack
        self.onFinish = onFinish
    }

    var body: some View {
        QuestionnaireChecklistContent(
            state: viewModel.state,
            onItemClick: onItemClick,
            onRetry: { attempt += 1 },
            onBack: back,
            onFinish: onFinish
        )
        .task(id: attempt) { await viewModel.load() }
        .accessibilityAction(.escape, back)
    }

    private func back() {
        if viewModel.isAfterSignup { onFinish() } else { onBack() }
    }
}

private struct QuestionnaireChecklistContent: View {
    let state: LoadState<QuestionnaireChecklist>
    let onItemClick: (QuestionnaireItem, Bool) -> Void
    let onRetry: () -> Void
    let onBack: () -> Void
    let onFinish: () -> Void

    private var hasUnanswered: Bool { state.value?.hasUnanswered ?? true }

    var body: some View {
        VStack(spacing: 0) {
            ItdamTopBar(title: ChecklistText.title, onBack: onBack)
            Group {
                switch state {
                case .loading: ItdamLoadingPlaceholder()
                case .failed: ItdamLoadError(onRetry: onRetry)
                case .loaded(let checklist): ChecklistItems(checklist: checklist, onItemClick: onItemClick)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            // 미응답이 남아 있으면 항목 작성이 먼저라 흰 버튼, 모두 답하면 [홈으로]가 다음 할 일이라 파란 버튼
            ItdamBottomButton(
                text: hasUnanswered ? ChecklistText.finishLater : ChecklistText.goHome,
                type: hasUnanswered ? .secondary : .primary,
                onClick: onFinish
            )
        }
        .background(ItdamTheme.colors.bgSurface)
    }
}

/// 제목과 안내 글, 항목 카드
private struct ChecklistItems: View {
    let checklist: QuestionnaireChecklist
    let onItemClick: (QuestionnaireItem, Bool) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(ChecklistText.title)
                    .itdamTextStyle(ItdamTheme.typography.semiBold20)
                    .foregroundStyle(ItdamTheme.colors.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                Text(ChecklistText.guide)
                    .itdamTextStyle(ItdamTheme.typography.medium14)
                    .foregroundStyle(ItdamTheme.colors.textSecondary)
                    .padding(.top, ItdamTheme.spacing.sm)
                ChecklistCard(checklist: checklist, onItemClick: onItemClick)
                    .padding(.top, ChecklistValue.cardTopSpacing)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(ItdamTheme.spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}

/// 항목들을 구분선으로 나눠 담은 테두리 카드
private struct ChecklistCard: View {
    let checklist: QuestionnaireChecklist
    let onItemClick: (QuestionnaireItem, Bool) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(checklist.items, id: \.self) { item in
                let status = checklist.status(of: item)
                if item != checklist.items.first {
                    ChecklistValue.dividerColor
                        .frame(height: ComponentDefaults.borderWidth)
                        .padding(.horizontal, ItdamTheme.spacing.lg)
                }
                ChecklistRow(item: item, status: status) { onItemClick(item, status == .completed) }
            }
        }
        .outlinedBox(borderColor: ItdamTheme.colors.borderDefault, radius: ItdamTheme.radius.md)
    }
}

/// 항목 한 줄, 번호 붙은 이름과 오른쪽 연필 아래에 상태를 표시하고 줄 전체를 누르면 항목 화면으로 이동
private struct ChecklistRow: View {
    let item: QuestionnaireItem
    let status: QuestionnaireItemStatus
    let onClick: () -> Void

    var body: some View {
        Button(action: onClick) {
            VStack(alignment: .leading, spacing: ChecklistValue.rowSpacing) {
                HStack(spacing: 0) {
                    Text(item.numberedName)
                        .itdamTextStyle(ItdamTheme.typography.medium16)
                        .foregroundStyle(ItdamTheme.colors.textPrimary)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    // 줄 전체가 버튼이라 연필은 표시만 하고 화면 읽기에서 제외
                    Image(.icEdit)
                        .resizable()
                        .frame(width: ChecklistValue.editIconSize, height: ChecklistValue.editIconSize)
                        .foregroundStyle(ChecklistValue.editIconColor)
                        .accessibilityHidden(true)
                }
                ItdamStatusTag(text: status.label, completed: status == .completed)
            }
            .padding(ItdamTheme.spacing.lg)
            .contentShape(Rectangle())
        }
        .dimsWhenPressed()
    }
}

private enum ChecklistText {
    static let title = "체크리스트"
    static let guide = "건강 관리를 위해 알려 주세요.\n나중에 다시 입력할 수 있어요."
    static let finishLater = "나중에 마저 입력하기"
    static let goHome = "홈으로"
}

@MainActor
private enum ChecklistValue {
    /// High fi 33, 간격 토큰에 맞는 값이 없어 xl + md 사용
    static let cardTopSpacing = ItdamTheme.spacing.xl + ItdamTheme.spacing.md
    /// High fi 10, 토큰 sm · md의 가운데라 큰 쪽 사용
    static let rowSpacing = ItdamTheme.spacing.md
    /// High fi 18 × 19, 기록 카드의 연필과 같은 크기
    static let editIconSize: CGFloat = 20
    // High fi 구분선 #EEEEEE · 연필 #A3A3A3, 맞는 색 역할이 없어 원색 사용
    static let dividerColor = ItdamPalette.gray200
    static let editIconColor = ItdamPalette.gray400
}

private enum PreviewValue {
    static let checklist = QuestionnaireChecklist(
        items: QuestionnaireItem.entries,
        statuses: [.diagnosedDisease: .completed, .drugReaction: .skipped]
    )
}

#Preview {
    QuestionnaireChecklistContent(
        state: .loaded(PreviewValue.checklist), onItemClick: { _, _ in }, onRetry: {}, onBack: {}, onFinish: {})
}

#Preview("글자 최대") {
    QuestionnaireChecklistContent(
        state: .loaded(PreviewValue.checklist), onItemClick: { _, _ in }, onRetry: {}, onBack: {}, onFinish: {}
    )
    .dynamicTypeSize(.accessibility5)
}

#Preview("불러오기 실패") {
    QuestionnaireChecklistContent(state: .failed, onItemClick: { _, _ in }, onRetry: {}, onBack: {}, onFinish: {})
}
