//
//  QuestionnaireStepDoneScreen.swift
//  iosApp
//
//  Created by CHOI on 12/26/26.
//

import SharedLogic
import SwiftUI

/// 01-13 단계 완료, 문진 항목을 처음 마친 뒤 입력 완료 수와 다음 미응답 항목 표시
///
/// [이어서 작성]은 글자가 길어 [체크리스트로 돌아가기]와 위아래로 배치, 미응답 항목이 없으면 [체크리스트로 돌아가기]만 표시
/// 01-04 바로 위에 쌓여 왼쪽 끝을 밀면 01-04로 이동, 화면 읽기의 뒤로 동작은 `onBackToChecklist` 호출
struct QuestionnaireStepDoneScreen: View {
    let finishedItem: QuestionnaireItem
    let onContinue: (QuestionnaireItem) -> Void
    let onBackToChecklist: () -> Void
    @Environment(\.sharedContainer) private var container

    var body: some View {
        QuestionnaireStepDoneLoader(
            viewModel: QuestionnaireStepDoneViewModel(statusLoader: container.questionnaireStatusLoader, finishedItem: finishedItem),
            onContinue: onContinue,
            onBackToChecklist: onBackToChecklist
        )
        // 불러오는 동안 읽을 항목이 버튼 하나뿐이라, 묶지 않으면 뒤로 동작이 버튼에 합쳐져 버튼 영역이 화면 전체로 잡힘
        .accessibilityElement(children: .contain)
        .accessibilityAction(.escape, onBackToChecklist)
    }
}

private struct QuestionnaireStepDoneLoader: View {
    let onContinue: (QuestionnaireItem) -> Void
    let onBackToChecklist: () -> Void
    @State private var viewModel: QuestionnaireStepDoneViewModel

    init(
        viewModel: QuestionnaireStepDoneViewModel,
        onContinue: @escaping (QuestionnaireItem) -> Void,
        onBackToChecklist: @escaping () -> Void
    ) {
        _viewModel = State(initialValue: viewModel)
        self.onContinue = onContinue
        self.onBackToChecklist = onBackToChecklist
    }

    var body: some View {
        QuestionnaireStepDoneContent(
            finishedItem: viewModel.finishedItem,
            state: viewModel.state,
            onContinue: onContinue,
            onBackToChecklist: onBackToChecklist,
            onRetry: { Task { await viewModel.load() } }
        )
        .task { await viewModel.load() }
    }
}

private struct QuestionnaireStepDoneContent: View {
    let finishedItem: QuestionnaireItem
    let state: LoadState<QuestionnaireProgress>
    let onContinue: (QuestionnaireItem) -> Void
    let onBackToChecklist: () -> Void
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch state {
                case .loading: ItdamLoadingPlaceholder()
                case .failed: ItdamLoadError(onRetry: onRetry)
                case .loaded(let progress): StepDoneSummary(finishedItem: finishedItem, answeredCount: progress.answeredCount)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            VStack(spacing: ItdamTheme.spacing.md) {
                if let nextItem = state.value?.nextItem {
                    ItdamButton(text: StepDoneText.continueText(nextItem), fillsWidth: true) { onContinue(nextItem) }
                }
                BackToChecklistButton(onClick: onBackToChecklist)
            }
            // 글자가 커져 여러 줄이 되어도 줄지 않고, 위의 내용이 대신 스크롤
            .fixedSize(horizontal: false, vertical: true)
            .bottomButtonPadding()
        }
        .background(ItdamTheme.colors.bgSurface)
    }
}

/// 의사 그림과 제목, 입력 완료 수
private struct StepDoneSummary: View {
    let finishedItem: QuestionnaireItem
    let answeredCount: Int

    var body: some View {
        // 버튼 위 공간의 가운데에 두되, 글자가 커서 넘치면 스크롤
        GeometryReader { area in
            ScrollView {
                VStack(spacing: 0) {
                    // 꾸미는 그림이라 화면 읽기에서 제외
                    Image(.imgDoctorDone)
                        .accessibilityHidden(true)
                    Text(finishedItem.doneTitle)
                        .itdamTextStyle(ItdamTheme.typography.semiBold20)
                        .foregroundStyle(ItdamTheme.colors.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, StepDoneValue.titleTopSpacing)
                    Text(StepDoneText.answeredCountText(answeredCount))
                        .itdamTextStyle(ItdamTheme.typography.medium14)
                        .foregroundStyle(ItdamTheme.colors.textTertiary)
                        .padding(.top, ItdamTheme.spacing.sm)
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, ItdamTheme.spacing.xl)
                .padding(.vertical, ItdamTheme.spacing.lg)
                .frame(maxWidth: .infinity, minHeight: area.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

/// [체크리스트로 돌아가기], 버튼 줄의 [건너뛰기]와 같은 옅은 회색 바탕에 회색 글자
private struct BackToChecklistButton: View {
    let onClick: () -> Void

    var body: some View {
        Button(action: onClick) {
            Text(StepDoneText.backToChecklist)
                .itdamTextStyle(ItdamTheme.typography.semiBold16)
                .foregroundStyle(ItdamTheme.colors.textTertiary)
                .multilineTextAlignment(.center)
                .padding(ItdamTheme.spacing.lg)
                .frame(maxWidth: .infinity, minHeight: ComponentDefaults.minTouchSize)
                .background(ItdamTheme.colors.bgCanvas, in: RoundedRectangle(cornerRadius: ItdamTheme.radius.md))
                .contentShape(Rectangle())
        }
        .dimsWhenPressed()
    }
}

extension QuestionnaireItem {
    /// 01-13 제목, 지금 먹는 약은 약을 등록하는 화면이라 "등록 완료"
    fileprivate var doneTitle: String {
        self == .currentMedication ? StepDoneText.medicationDoneTitle : checklistName + StepDoneText.doneSuffix
    }
}

private enum StepDoneText {
    static let doneSuffix = " 작성 완료!"
    static let medicationDoneTitle = "지금 먹는 약 등록 완료!"
    static let backToChecklist = "체크리스트로 돌아가기"

    static func answeredCountText(_ count: Int) -> String { "\(QuestionnaireItem.entries.count)개 항목 중 \(count)개 입력 완료" }

    static func continueText(_ item: QuestionnaireItem) -> String { "다음 스텝 (\(item.checklistName)) 이어서 작성" }
}

@MainActor
private enum StepDoneValue {
    /// High fi 26, 간격 토큰에 맞는 값이 없어 xl + xs 사용
    static let titleTopSpacing = ItdamTheme.spacing.xl + ItdamTheme.spacing.xs
}

private enum PreviewValue {
    static let progress = QuestionnaireProgress(answeredCount: 1, nextItem: .drugReaction)
    static let lastProgress = QuestionnaireProgress(answeredCount: 4, nextItem: nil)
}

#Preview {
    QuestionnaireStepDoneContent(
        finishedItem: .diagnosedDisease, state: .loaded(PreviewValue.progress), onContinue: { _ in }, onBackToChecklist: {}, onRetry: {})
}

#Preview("글자 최대") {
    QuestionnaireStepDoneContent(
        finishedItem: .diagnosedDisease, state: .loaded(PreviewValue.progress), onContinue: { _ in }, onBackToChecklist: {}, onRetry: {}
    )
    .dynamicTypeSize(.accessibility5)
}

#Preview("마지막 항목") {
    QuestionnaireStepDoneContent(
        finishedItem: .currentMedication, state: .loaded(PreviewValue.lastProgress), onContinue: { _ in }, onBackToChecklist: {},
        onRetry: {})
}
