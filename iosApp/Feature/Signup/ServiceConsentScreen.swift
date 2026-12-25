//
//  ServiceConsentScreen.swift
//  iosApp
//
//  Created by CHOI on 12/24/26.
//

import SharedLogic
import SwiftUI

/// 01-02 서비스 이용 동의, 온보딩에서 [약관 동의하고 시작하기]를 누르면 동의 시트 열기
///
/// 시트에서 필수 동의를 모두 체크해야 [동의하고 시작하기]가 켜지고 저장하면 `onSaved` 호출
/// 뒤로 버튼이 없어 왼쪽 끝 밀기로 돌아가고, 화면 읽기의 뒤로 동작은 `onBack` 호출
struct ServiceConsentScreen: View {
    let onSaved: () -> Void
    let onBack: () -> Void
    @Environment(\.sharedContainer) private var container

    var body: some View {
        ServiceConsentContent(viewModel: ServiceConsentViewModel(signupRepository: container.signupRepository), onSaved: onSaved)
            .accessibilityAction(.escape, onBack)
    }
}

private struct ServiceConsentContent: View {
    let onSaved: () -> Void
    @State private var viewModel: ServiceConsentViewModel
    @State private var toast = ItdamToastState()

    init(viewModel: ServiceConsentViewModel, onSaved: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onSaved = onSaved
    }

    var body: some View {
        OnboardingContent(onStart: viewModel.openConsentSheet)
            .sheet(isPresented: isConsentSheetOpen, onDismiss: toast.dismiss) {
                ConsentSheet(viewModel: viewModel, toast: toast, onSubmit: submit)
            }
    }

    private var isConsentSheetOpen: Binding<Bool> {
        Binding(get: { viewModel.isConsentSheetOpen }, set: { if !$0 { viewModel.closeConsentSheet() } })
    }

    private func submit() {
        Task {
            guard let isSaved = await viewModel.submit() else { return }
            if isSaved { onSaved() } else { toast.showSaveFailedToast() }
        }
    }
}

/// 01-02 온보딩, 의사 그림 · 제목 · 사용 요약 세 줄과 [약관 동의하고 시작하기] 표시
private struct OnboardingContent: View {
    let onStart: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // 내용을 버튼 위 가운데에 두되, 글자가 커서 넘치면 스크롤
            GeometryReader { area in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        // 꾸미는 그림이라 화면 읽기에서 제외
                        Image(.imgDoctor)
                            .padding(.horizontal, ItdamTheme.spacing.sm)
                            .accessibilityHidden(true)
                        Text(OnboardingText.title)
                            .itdamTextStyle(ItdamTheme.typography.semiBold24)
                            .foregroundStyle(ItdamTheme.colors.textPrimary)
                            .accessibilityAddTraits(.isHeader)
                            .padding(.top, ItdamTheme.spacing.lg)
                        UsageSummary()
                            .padding(.top, OnboardingValue.summaryTopSpacing)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, ItdamTheme.spacing.xl)
                    .padding(.vertical, ItdamTheme.spacing.lg)
                    .frame(minHeight: area.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            ItdamBottomButton(text: OnboardingText.start, onClick: onStart)
        }
        .background(ItdamTheme.colors.bgCanvas)
    }
}

/// 사용 요약 세 줄
private struct UsageSummary: View {
    var body: some View {
        VStack(spacing: ItdamTheme.spacing.sm) {
            ForEach(OnboardingText.summaryLines, id: \.title) { UsageSummaryRow(line: $0) }
        }
    }
}

/// 사용 요약 줄 하나의 글과 왼쪽 아이콘 칸 바탕색
private struct UsageSummaryLine {
    let title: String
    let description: String
    let iconBackground: Color
}

private struct UsageSummaryRow: View {
    let line: UsageSummaryLine

    var body: some View {
        HStack(spacing: ItdamTheme.spacing.md) {
            // 임시 - 아이콘 나오면 교체, High fi의 아이콘 자리가 비어 있어 바탕색 칸만 표시
            RoundedRectangle(cornerRadius: ItdamTheme.radius.md)
                .fill(line.iconBackground)
                .frame(width: OnboardingValue.iconBoxSize, height: OnboardingValue.iconBoxSize)
            VStack(alignment: .leading, spacing: ItdamTheme.spacing.xxs) {
                Text(line.title)
                    .itdamTextStyle(ItdamTheme.typography.semiBold16)
                    .foregroundStyle(ItdamTheme.colors.textPrimary)
                Text(line.description)
                    .itdamTextStyle(ItdamTheme.typography.regular14)
                    .foregroundStyle(OnboardingValue.descriptionColor)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, ItdamTheme.spacing.lg)
        .padding(.vertical, ItdamTheme.spacing.md)
        .outlinedBox(borderColor: OnboardingValue.borderColor, radius: ItdamTheme.radius.md)
        .accessibilityElement(children: .combine)
    }
}

/// 01-02 동의 시트, 동의 줄 네 개 · [전체 동의하기] · [동의하고 시작하기] 표시
private struct ConsentSheet: View {
    @Bindable var viewModel: ServiceConsentViewModel
    let toast: ItdamToastState
    let onSubmit: () -> Void

    var body: some View {
        ItdamBottomSheet(title: ConsentText.title, toastState: toast, dismissible: !viewModel.isSaving) {
            VStack(spacing: ItdamTheme.spacing.sm) {
                ForEach(ConsentTerm.allCases) { term in
                    ConsentRow(
                        text: term.label + ConsentText.requiredSuffix,
                        isChecked: viewModel.agreedTerms.contains(term),
                        onToggle: { viewModel.toggleTerm(term) },
                        onOpenFullText: term.hasFullText ? { viewModel.openedTerm = term } : nil
                    )
                }
            }
            AgreeAllRow(isChecked: viewModel.isAllAgreed, onToggle: viewModel.toggleAll)
            ItdamButton(text: ConsentText.submit, fillsWidth: true, onClick: onSubmit)
                .disabled(!viewModel.canSubmit)
        }
        .sheet(item: $viewModel.openedTerm) { TermsFullTextSheet(term: $0) }
    }
}

/// 동의 줄 하나, 줄을 누르면 체크가 바뀌고 오른쪽 화살표를 누르면 전문 열기
private struct ConsentRow: View {
    let text: String
    let isChecked: Bool
    let onToggle: () -> Void
    let onOpenFullText: (() -> Void)?

    var body: some View {
        HStack(spacing: 0) {
            CheckButton(isChecked: isChecked, spokenText: text, onToggle: onToggle) {
                HStack(spacing: ItdamTheme.spacing.sm) {
                    ItdamCheckbox(checked: isChecked)
                    Text(text)
                        .itdamTextStyle(ItdamTheme.typography.medium14)
                        .foregroundStyle(ItdamTheme.colors.textSecondary)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, ItdamTheme.spacing.lg)
                .padding(.vertical, ItdamTheme.spacing.md)
            }
            if let onOpenFullText {
                Button(action: onOpenFullText) {
                    Image(.icChevronRight)
                        .resizable()
                        .frame(width: ConsentValue.arrowSize, height: ConsentValue.arrowSize)
                        .foregroundStyle(ItdamTheme.colors.iconDefault)
                        .minTouchArea()
                }
                .dimsWhenPressed()
                .accessibilityLabel(text + ConsentText.fullTextSuffix)
            }
        }
        .outlinedBox(borderColor: ItdamTheme.colors.borderDefault, radius: ItdamTheme.radius.md)
    }
}

/// [전체 동의하기], 동의 줄 아래 테두리 없는 줄로 두고 누르면 네 줄을 한꺼번에 체크하거나 해제
private struct AgreeAllRow: View {
    let isChecked: Bool
    let onToggle: () -> Void

    var body: some View {
        CheckButton(isChecked: isChecked, spokenText: ConsentText.agreeAll, onToggle: onToggle) {
            HStack(spacing: ItdamTheme.spacing.lg) {
                ItdamCheckbox(checked: isChecked)
                Text(ConsentText.agreeAll)
                    .itdamTextStyle(ItdamTheme.typography.regular12)
                    .foregroundStyle(ItdamTheme.colors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, ItdamTheme.spacing.lg)
        }
    }
}

/// 줄 전체를 눌러 바꾸는 체크 줄, 화면 읽기는 켜고 끄는 항목으로 안내
private struct CheckButton<Label: View>: View {
    let isChecked: Bool
    let spokenText: String
    let onToggle: () -> Void
    @ViewBuilder let label: Label

    var body: some View {
        Button(action: onToggle) {
            label
                .frame(minHeight: ComponentDefaults.minTouchSize)
                .contentShape(Rectangle())
        }
        .dimsWhenPressed()
        .accessibilityRepresentation {
            Toggle(spokenText, isOn: Binding(get: { isChecked }, set: { _ in onToggle() }))
        }
    }
}

@MainActor
private enum OnboardingText {
    static let title = "잇담과 함께 손쉬운\n진료 기록을 시작해보세요"
    static let start = "약관 동의하고 시작하기"

    // 임시 - 문구 확정되면 교체, 화면정의서 01-02의 예시 문구
    static let summaryLines = [
        UsageSummaryLine(title: "모으는 것", description: "문진 내용, 먹는 약, 진료 메모", iconBackground: ItdamPalette.primary50),
        UsageSummaryLine(title: "쓰는 곳", description: "진료 준비와 건강 카드", iconBackground: ItdamPalette.secondary50),
        UsageSummaryLine(title: "철회", description: "설정에서 언제든 할 수 있어요", iconBackground: ItdamPalette.gray100),
    ]
}

@MainActor
private enum OnboardingValue {
    static let iconBoxSize: CGFloat = 44
    /// High fi 36, 간격 토큰에 맞는 값이 없어 xl + lg 사용
    static let summaryTopSpacing = ItdamTheme.spacing.xl + ItdamTheme.spacing.lg
    // High fi #F5F5F5 · #888888, 맞는 색 역할이 없어 가장 가까운 원색 사용
    static let borderColor = ItdamPalette.gray100
    static let descriptionColor = ItdamPalette.gray500
}

private enum ConsentText {
    static let title = "서비스 이용 약관"
    static let requiredSuffix = " (필수)"
    static let agreeAll = "전체 동의하기"
    static let submit = "동의하고 시작하기"
    // 임시 - 화면 읽기 문구 확정되면 교체, 화살표에 붙는 설명
    static let fullTextSuffix = " 전문 보기"
}

private enum ConsentValue {
    static let arrowSize: CGFloat = 20
}

#Preview {
    ServiceConsentScreen(onSaved: {}, onBack: {})
        .previewContainer()
}

#Preview("글자 최대") {
    ServiceConsentScreen(onSaved: {}, onBack: {})
        .previewContainer()
        .dynamicTypeSize(.accessibility5)
}
