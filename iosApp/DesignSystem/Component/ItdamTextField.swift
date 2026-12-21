//
//  ItdamTextField.swift
//  iosApp
//
//  Created by CHOI on 12/21/26.
//

import SwiftUI

/// 이름표가 위에 붙은 입력 상자, 쓰는 중에는 테두리를 파랑으로 바꾸고 값이 있으면 지우기 × 버튼 표시
///
/// 입력 커서는 `.focused(_:)`, 키보드 종류는 `.keyboardType(_:)`, 입력 막기는 `.disabled(_:)`로 밖에서 지정
struct ItdamTextField<Trailing: View>: View {
    @Binding private var value: String
    private let label: String?
    private let placeholder: String?
    private let singleLine: Bool
    private let minLines: Int
    private let clearVisible: Bool?
    private let spokenLabel: String?
    private let onClear: (() -> Void)?
    private let trailing: Trailing

    @Environment(\.isEnabled) private var isEnabled
    @FocusState private var isFocused: Bool

    /// - Parameters:
    ///   - minLines: 여러 줄을 적는 칸의 처음 줄 수, 더 적으면 그만큼 확대
    ///   - clearVisible: 지우기 버튼을 보일 조건, 없으면 값이 있을 때 표시
    ///   - spokenLabel: 이름표를 그리지 않는 칸을 화면 읽기가 읽는 이름
    ///   - onClear: 지우기 버튼을 누를 때의 동작, 없으면 값 비우기
    ///   - trailing: 상자 오른쪽 끝에 붙는 글자나 아이콘(예: 단위)
    init(
        value: Binding<String>,
        label: String? = nil,
        placeholder: String? = nil,
        singleLine: Bool = true,
        minLines: Int = 1,
        clearVisible: Bool? = nil,
        spokenLabel: String? = nil,
        onClear: (() -> Void)? = nil,
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
    ) {
        _value = value
        self.label = label
        self.placeholder = placeholder
        self.singleLine = singleLine
        self.minLines = minLines
        self.clearVisible = clearVisible
        self.spokenLabel = spokenLabel
        self.onClear = onClear
        self.trailing = trailing()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: ItdamTheme.spacing.sm) {
            if let label {
                FieldLabel(text: label)
            }
            HStack(spacing: ItdamTheme.spacing.sm) {
                input
                if isEnabled, clearVisible ?? !value.isEmpty {
                    ClearButton(onClick: onClear ?? { value = "" })
                }
                trailing
            }
            .fieldBox(borderColor: isFocused && isEnabled ? ItdamTheme.colors.borderBrand : ItdamTheme.colors.borderDefault)
            .contentShape(Rectangle())
            .onTapGesture { isFocused = true }
        }
    }

    private var input: some View {
        ZStack(alignment: singleLine ? .leading : .topLeading) {
            // 글자가 커지면 안내 글도 줄바꿈되도록 TextField의 안내 글 대신 직접 표시
            if value.isEmpty, let placeholder {
                Text(placeholder)
                    .itdamTextStyle(ItdamTheme.typography.medium16)
                    .foregroundStyle(ItdamTheme.colors.textDisabled)
                    .accessibilityHidden(true)
            }
            // lineLimit이 잡아 두는 빈 줄에는 줄 간격이 빠져, 처음 줄 수만큼의 높이를 숨긴 글자로 확보
            if !singleLine {
                Text(minLinesSizer)
                    .itdamTextStyle(ItdamTheme.typography.medium16)
                    .hidden()
            }
            TextField("", text: $value, axis: singleLine ? .horizontal : .vertical)
                .lineLimit(minLines...)
                .textFieldStyle(.plain)
                // 비어 있을 때만 줄 간격이 높이에 한 번 더 더해져, 값을 적으면 칸 높이가 바뀌는 것을 방지
                .transformEnvironment(\.lineSpacing) { if singleLine || (value.isEmpty && minLines == 1) { $0 = 0 } }
                .itdamTextStyle(ItdamTheme.typography.medium16)
                .foregroundStyle(isEnabled ? ItdamTheme.colors.textPrimary : ItdamTheme.colors.textDisabled)
                .tint(ItdamTheme.colors.borderBrand)
                .focused($isFocused)
                .accessibilityLabel(spokenLabel ?? label ?? placeholder ?? "")
                .accessibilityHint(spokenHint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 처음 줄 수만큼 줄을 나눈 빈 글자
    private var minLinesSizer: String {
        Array(repeating: TextFieldValue.blankLine, count: minLines).joined(separator: "\n")
    }

    /// 이름과 안내 글이 다른 빈 칸에서만 읽는 안내 글
    private var spokenHint: String {
        guard value.isEmpty, spokenLabel ?? label != nil else { return "" }
        return placeholder ?? ""
    }
}

/// 입력 상자의 지우기 × 버튼, 옅은 회색 원 안에 진회색 × 표시
private struct ClearButton: View {
    let onClick: () -> Void

    var body: some View {
        Button(action: onClick) {
            Image(.icClose)
                .resizable()
                .frame(width: ClearButtonValue.glyphSize, height: ClearButtonValue.glyphSize)
                .foregroundStyle(ItdamPalette.gray700)
                .frame(width: ClearButtonValue.circleSize, height: ClearButtonValue.circleSize)
                .background(ItdamPalette.gray300, in: Circle())
                .frame(width: ComponentDefaults.iconSize, height: ComponentDefaults.iconSize)
                .expandedTouchArea(from: ComponentDefaults.iconSize)
        }
        .dimsWhenPressed()
        .accessibilityLabel(ClearButtonValue.description)
    }
}

/// 입력 상자와 날짜 칸의 이름표, 화면 읽기는 칸이 이름까지 한 번에 읽어 제외
struct FieldLabel: View {
    let text: String

    var body: some View {
        Text(text)
            .itdamTextStyle(ItdamTheme.typography.medium14)
            .foregroundStyle(ItdamTheme.colors.textTertiary)
            .accessibilityHidden(true)
    }
}

extension View {
    /// 입력 상자와 날짜 칸의 회색 바탕 · 테두리 · 안쪽 여백
    func fieldBox(borderColor: Color = ItdamTheme.colors.borderDefault) -> some View {
        modifier(FieldBoxModifier(borderColor: borderColor))
    }
}

private struct FieldBoxModifier: ViewModifier {
    let borderColor: Color
    @Environment(\.isEnabled) private var isEnabled

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: ItdamTheme.radius.sm)
        content
            .padding(.horizontal, ItdamTheme.spacing.lg)
            .padding(.vertical, ItdamTheme.spacing.md)
            .frame(minHeight: ComponentDefaults.minTouchSize)
            .background(isEnabled ? ItdamTheme.colors.bgCanvas : ItdamTheme.colors.bgSurfaceSubtle, in: shape)
            .overlay { shape.strokeBorder(borderColor, lineWidth: ComponentDefaults.borderWidth) }
    }
}

private enum TextFieldValue {
    static let blankLine = " "
}

private enum ClearButtonValue {
    static let description = "지우기"
    static let circleSize: CGFloat = 16
    static let glyphSize: CGFloat = 10
}

private enum PreviewValue {
    static let label = "이름"
    static let value = "홍길동"
    static let unitLabel = "키"
    static let unit = "cm"
    static let memoLabel = "메모"
    static let memo = "약 먹고 머리 아팠음\n저녁에는 괜찮아짐"
    static let memoMinLines = 3
}

#Preview {
    @Previewable @State var empty = ""
    @Previewable @State var name = PreviewValue.value
    @Previewable @State var memo = PreviewValue.memo
    ComponentPreviewSurface {
        ItdamTextField(value: $empty, label: PreviewValue.label, placeholder: PreviewValue.label)
        ItdamTextField(value: $name, label: PreviewValue.label)
        ItdamTextField(value: .constant(""), label: PreviewValue.label, placeholder: PreviewValue.label)
            .disabled(true)
        ItdamTextField(
            value: $empty,
            label: PreviewValue.unitLabel,
            placeholder: PreviewValue.unitLabel,
            trailing: {
                Text(PreviewValue.unit)
                    .itdamTextStyle(ItdamTheme.typography.medium16)
                    .foregroundStyle(ItdamTheme.colors.textTertiary)
            }
        )
        ItdamTextField(value: $memo, label: PreviewValue.memoLabel, singleLine: false, minLines: PreviewValue.memoMinLines)
    }
}
