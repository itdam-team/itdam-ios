//
//  ItdamChoiceGroup.swift
//  iosApp
//
//  Created by CHOI on 12/21/26.
//

import SwiftUI

/// 선택지 중 하나를 고르는 칩 묶음(예: 있어요 / 없어요), 폭이 모자라면 다음 줄에 배치
///
/// `.disabled(_:)`로 끄면 고른 칩을 그대로 보여 주고 누르기만 차단
struct ItdamChoiceGroup<Option: Hashable>: View {
    let options: [Option]
    let selected: Option?
    let label: (Option) -> String
    let onSelect: (Option) -> Void

    var body: some View {
        FlowRow {
            ForEach(options, id: \.self) { option in
                ItdamChip(text: label(option), selected: option == selected) { onSelect(option) }
            }
        }
        .accessibilityElement(children: .contain)
    }
}

private enum PreviewValue {
    static let options = ["있어요", "없어요", "건너뛰기"]
}

#Preview {
    @Previewable @State var selected: String? = PreviewValue.options.first
    ComponentPreviewSurface {
        ItdamChoiceGroup(options: PreviewValue.options, selected: selected, label: { $0 }, onSelect: { selected = $0 })
        ItdamChoiceGroup(options: PreviewValue.options, selected: nil, label: { $0 }, onSelect: { _ in })
        ItdamChoiceGroup(options: PreviewValue.options, selected: selected, label: { $0 }, onSelect: { _ in })
            .disabled(true)
    }
}
