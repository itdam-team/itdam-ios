//
//  ItdamRecordCard.swift
//  iosApp
//
//  Created by CHOI on 12/21/26.
//

import SwiftUI

/// 입력한 기록 하나를 보여 주는 카드, 위에 제목과 연필 수정 버튼, 아래에 회색 정보 태그 표시
///
/// `tags`는 기간처럼 기록에 딸린 짧은 정보, `onEdit`이 없으면 연필 버튼 없이 표시
struct ItdamRecordCard: View {
    let title: String
    var tags: [String] = []
    var onEdit: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: ItdamTheme.spacing.md) {
            HStack(spacing: ItdamTheme.spacing.sm) {
                Text(title)
                    .itdamTextStyle(ItdamTheme.typography.medium16)
                    .foregroundStyle(ItdamTheme.colors.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let onEdit {
                    EditButton(onClick: onEdit)
                }
            }
            if !tags.isEmpty {
                FlowRow {
                    ForEach(tags.indices, id: \.self) { index in
                        ItdamInfoTag(text: tags[index])
                    }
                }
            }
        }
        .padding(ItdamTheme.spacing.lg)
        .outlinedBox(borderColor: ItdamTheme.colors.borderDefault, radius: ItdamTheme.radius.md)
    }
}

/// 회색 정보 태그, 기록 카드 아래 기간 같은 정보 표시
struct ItdamInfoTag: View {
    let text: String

    var body: some View {
        Text(text)
            .itdamTextStyle(ItdamTheme.typography.medium12)
            .foregroundStyle(ItdamPalette.gray800)
            .padding(ItdamTheme.spacing.xs)
            .background(ItdamTheme.colors.bgCanvas, in: RoundedRectangle(cornerRadius: ItdamTheme.radius.xs))
    }
}

/// 기록 카드 오른쪽 위 연필 수정 버튼
private struct EditButton: View {
    let onClick: () -> Void

    var body: some View {
        Button(action: onClick) {
            Image(.icEdit)
                .resizable()
                .frame(width: EditButtonValue.iconSize, height: EditButtonValue.iconSize)
                .foregroundStyle(ItdamPalette.gray300)
                .frame(width: ComponentDefaults.iconSize, height: ComponentDefaults.iconSize)
                .expandedTouchArea(from: ComponentDefaults.iconSize)
        }
        .dimsWhenPressed()
        .accessibilityLabel(EditButtonValue.description)
    }
}

private enum EditButtonValue {
    static let description = "수정"
    static let iconSize: CGFloat = 20
}

private enum PreviewValue {
    static let title = "맹장수술"
    static let period = "2024년 1월 1일 ~ 2024년 1월 3일"
}

#Preview {
    ComponentPreviewSurface {
        ItdamRecordCard(title: PreviewValue.title, tags: [PreviewValue.period]) {}
        ItdamRecordCard(title: PreviewValue.title)
        ItdamInfoTag(text: PreviewValue.period)
    }
}
