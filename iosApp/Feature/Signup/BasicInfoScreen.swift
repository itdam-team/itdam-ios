//
//  BasicInfoScreen.swift
//  iosApp
//
//  Created by CHOI on 12/24/26.
//

import SharedLogic
import SwiftUI

/// 01-03 기본 정보 입력, 이름 · 생년월일 · 성별을 채워야 [다음으로]가 켜지고 저장하면 `onSaved` 호출
///
/// 뒤로 버튼 · 왼쪽 끝 밀기 · 화면 읽기의 뒤로 동작은 저장하지 않은 입력이 있으면 나가기 확인 팝업을 띄우고, 없으면 `onBack` 호출, 저장 중에는 무시
struct BasicInfoScreen: View {
    let onSaved: () -> Void
    let onBack: () -> Void
    @Environment(\.sharedContainer) private var container

    var body: some View {
        BasicInfoContent(
            viewModel: BasicInfoViewModel(signupRepository: container.signupRepository, timeProvider: container.timeProvider),
            onSaved: onSaved,
            onBack: onBack
        )
    }
}

private struct BasicInfoContent: View {
    let onSaved: () -> Void
    let onBack: () -> Void
    @State private var viewModel: BasicInfoViewModel
    @State private var toast = ItdamToastState()

    init(viewModel: BasicInfoViewModel, onSaved: @escaping () -> Void, onBack: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onSaved = onSaved
        self.onBack = onBack
    }

    var body: some View {
        VStack(spacing: 0) {
            ItdamTopBar(title: BasicInfoText.title, onBack: requestBack)
            ScrollView {
                BasicInfoFields(viewModel: viewModel)
                    .padding(ItdamTheme.spacing.xl)
            }
            .overlay(alignment: .bottom) { ItdamToastHost(state: toast) }
            ItdamBottomButton(text: BasicInfoText.next, onClick: submit)
                .disabled(!viewModel.canSubmit)
        }
        .background(ItdamTheme.colors.bgSurface)
        .sheet(isPresented: $viewModel.isCalendarOpen) {
            BirthDateSheet(selectedDate: viewModel.form.birthDate, today: viewModel.today, onSelect: viewModel.selectBirthDate)
        }
        .itdamDialog(isPresented: $viewModel.isLeaveDialogOpen) {
            ItdamUnsavedChangesDialog(onDismiss: { viewModel.isLeaveDialogOpen = false }, onLeave: leave)
        }
        .interceptsEdgeSwipeBack(when: viewModel.hasUnsavedChanges || viewModel.isSaving, perform: requestBack)
        .accessibilityAction(.escape, requestBack)
    }

    private func requestBack() {
        if !viewModel.requestLeave() { onBack() }
    }

    private func leave() {
        viewModel.isLeaveDialogOpen = false
        onBack()
    }

    private func submit() {
        Task {
            guard let isSaved = await viewModel.submit() else { return }
            if isSaved { onSaved() } else { toast.showSaveFailedToast() }
        }
    }
}

/// 이름 · 생년월일 · 성별 · 혈액형 입력 칸
private struct BasicInfoFields: View {
    @Bindable var viewModel: BasicInfoViewModel
    @FocusState private var isNameFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: ItdamTheme.spacing.xl) {
            Text(BasicInfoText.header)
                .itdamTextStyle(ItdamTheme.typography.semiBold20)
                .foregroundStyle(ItdamTheme.colors.textPrimary)
                .accessibilityAddTraits(.isHeader)
            ItdamTextField(value: $viewModel.name, label: BasicInfoText.name, placeholder: BasicInfoText.name)
                .focused($isNameFocused)
                .submitLabel(.done)
                .autocorrectionDisabled()
            ItdamDateField(
                value: viewModel.form.birthDate?.displayText,
                placeholder: BasicInfoText.birthDatePlaceholder,
                label: BasicInfoText.birthDate
            ) {
                isNameFocused = false
                viewModel.openCalendar()
            }
            LabeledChips(label: BasicInfoText.gender) {
                ItdamChoiceGroup(
                    options: Gender.entries,
                    selected: viewModel.form.gender,
                    label: \.label,
                    onSelect: viewModel.selectGender
                )
            }
            LabeledChips(label: BasicInfoText.bloodType) {
                ItdamChoiceGroup(options: RhType.entries, selected: viewModel.form.rhType, label: \.label, onSelect: viewModel.toggleRhType)
                ItdamChoiceGroup(
                    options: AboBloodType.chipOrder,
                    selected: viewModel.form.aboBloodType,
                    label: \.label,
                    onSelect: viewModel.toggleAboBloodType
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // 입력 칸은 저장 중에 친 글자를 무시해도 화면에 먼저 그리므로, 저장하는 동안 키보드를 닫고 칸을 누를 수 없게 처리
        .allowsHitTesting(!viewModel.isSaving)
        .onChange(of: viewModel.isSaving) { _, isSaving in
            if isSaving { isNameFocused = false }
        }
    }
}

/// 이름표가 위에 붙은 칩 묶음, 화면 읽기는 묶음에 들어갈 때 이름표 안내
private struct LabeledChips<Chips: View>: View {
    let label: String
    @ViewBuilder let chips: Chips

    var body: some View {
        VStack(alignment: .leading, spacing: ItdamTheme.spacing.sm) {
            FieldLabel(text: label)
            VStack(alignment: .leading, spacing: ItdamTheme.spacing.sm) { chips }
                .accessibilityElement(children: .contain)
                .accessibilityLabel(label)
        }
    }
}

extension Gender {
    fileprivate var label: String {
        switch self {
        case .male: "남"
        default: "여"
        }
    }
}

extension RhType {
    fileprivate var label: String {
        switch self {
        case .positive: "RH+"
        default: "RH-"
        }
    }
}

extension AboBloodType {
    /// High fi의 칩 순서, O형을 AB형 앞에 배치
    fileprivate static let chipOrder: [AboBloodType] = [.a, .b, .o, .ab]

    fileprivate var label: String {
        switch self {
        case .a: "A형"
        case .b: "B형"
        case .o: "O형"
        default: "AB형"
        }
    }
}

extension LocalDate {
    /// High fi 채운 화면의 "2000.00.00" 형식, 월 · 일은 두 자리
    fileprivate var displayText: String { String(format: "%d.%02d.%02d", Int(year), monthValue, Int(day)) }
}

private enum BasicInfoText {
    static let title = "기본 정보"
    static let header = "환자 정보"
    static let name = "이름"
    static let birthDate = "생년월일"
    static let birthDatePlaceholder = "날짜를 골라 주세요"
    static let gender = "성별"
    static let bloodType = "혈액형"
    static let next = "다음으로"
}

#Preview {
    BasicInfoScreen(onSaved: {}, onBack: {})
        .previewContainer()
}

#Preview("글자 최대") {
    BasicInfoScreen(onSaved: {}, onBack: {})
        .previewContainer()
        .dynamicTypeSize(.accessibility5)
}
