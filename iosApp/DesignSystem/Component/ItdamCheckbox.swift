//
//  ItdamCheckbox.swift
//  iosApp
//
//  Created by CHOI on 12/21/26.
//

import SwiftUI

/// 체크 상자, 체크되면 파랑 바탕에 흰 체크 표시 · 안 되면 회색 테두리
///
/// 줄 전체를 눌러 바꿀 때는 `init(checked: Bool)`로 표시만 하고 줄이 누르기와 화면 읽기를 담당
struct ItdamCheckbox: View {
    private let isChecked: Bool
    private let binding: Binding<Bool>?

    /// 눌러서 바꾸는 체크 상자
    init(checked: Binding<Bool>) {
        isChecked = checked.wrappedValue
        binding = checked
    }

    /// 표시만 하는 체크 상자, 화면 읽기에서 제외
    init(checked: Bool) {
        isChecked = checked
        binding = nil
    }

    var body: some View {
        if let binding {
            Button {
                binding.wrappedValue.toggle()
            } label: {
                box.minTouchArea()
            }
            .dimsWhenPressed()
            .accessibilityRepresentation {
                Toggle(isOn: binding) { EmptyView() }
            }
        } else {
            box.accessibilityHidden(true)
        }
    }

    private var box: some View {
        RoundedRectangle(cornerRadius: CheckboxValue.radius)
            .strokeBorder(isChecked ? ItdamTheme.colors.bgBrand : ItdamTheme.colors.borderStrong, lineWidth: CheckboxValue.lineWidth)
            .background(isChecked ? ItdamTheme.colors.bgBrand : .clear, in: RoundedRectangle(cornerRadius: CheckboxValue.radius))
            .overlay {
                if isChecked {
                    Checkmark()
                        .stroke(ItdamTheme.colors.iconOnColor, style: StrokeStyle(lineWidth: CheckboxValue.lineWidth, lineCap: .square))
                }
            }
            .frame(width: CheckboxValue.size, height: CheckboxValue.size)
    }
}

/// 체크 표시 선, 꼭짓점은 상자 크기에 대한 비율
private struct Checkmark: Shape {
    private static let points = [CGPoint(x: 0.2, y: 0.5), CGPoint(x: 0.4, y: 0.7), CGPoint(x: 0.8, y: 0.3)]

    func path(in rect: CGRect) -> Path {
        Path { path in
            path.addLines(Self.points.map { CGPoint(x: rect.minX + rect.width * $0.x, y: rect.minY + rect.height * $0.y) })
        }
    }
}

private enum CheckboxValue {
    static let size: CGFloat = 20
    static let lineWidth: CGFloat = 2
    static let radius: CGFloat = 2
}

#Preview {
    @Previewable @State var checked = true
    @Previewable @State var unchecked = false
    ComponentPreviewSurface {
        HStack {
            ItdamCheckbox(checked: $checked)
            ItdamCheckbox(checked: $unchecked)
        }
    }
}
