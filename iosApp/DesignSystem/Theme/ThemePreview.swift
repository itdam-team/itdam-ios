//
//  ThemePreview.swift
//  iosApp
//
//  Created by CHOI on 12/19/26.
//

import SwiftUI

// 디자인 시스템 값을 피그마 디자인 시스템 프레임과 나란히 비교하기 위한 Preview 전용 파일

/// Preview에 쓰는 문구와 크기
private enum ThemePreviewValue {
    static let sampleText = "잇담 가나다 Aa 123"
    static let lineBreakText = "복약 기록과 진료 기록을 한곳에서 관리하고 건강 카드로 정리해 보여 주는 앱"
    static let colorTitle = "용도별 색"
    static let textTitle = "글자"
    static let weightTitle = "글꼴 굵기"
    static let radiusTitle = "모서리"
    static let spacingTitle = "간격"
    static let sampleSize: CGFloat = 40
    static let sampleBorderWidth: CGFloat = 1
}

private let colorSamples: [(String, Color)] = {
    let colors = ItdamTheme.colors
    return [
        ("bg/accent", colors.bgAccent),
        ("bg/accent-subtle", colors.bgAccentSubtle),
        ("bg/brand", colors.bgBrand),
        ("bg/brand-pressed", colors.bgBrandPressed),
        ("bg/brand-subtle", colors.bgBrandSubtle),
        ("bg/canvas", colors.bgCanvas),
        ("bg/disabled", colors.bgDisabled),
        ("bg/inverse", colors.bgInverse),
        ("bg/surface", colors.bgSurface),
        ("bg/surface-subtle", colors.bgSurfaceSubtle),
        ("border/brand", colors.borderBrand),
        ("border/default", colors.borderDefault),
        ("border/error", colors.borderError),
        ("border/strong", colors.borderStrong),
        ("icon/brand", colors.iconBrand),
        ("icon/default", colors.iconDefault),
        ("icon/on-color", colors.iconOnColor),
        ("icon/secondary", colors.iconSecondary),
        ("text/brand", colors.textBrand),
        ("text/disabled", colors.textDisabled),
        ("text/error", colors.textError),
        ("text/on-color", colors.textOnColor),
        ("text/primary", colors.textPrimary),
        ("text/secondary", colors.textSecondary),
        ("text/tertiary", colors.textTertiary),
    ]
}()

private let textSamples: [(String, ItdamTextStyle)] = {
    let typography = ItdamTheme.typography
    return [
        ("Regular/12", typography.regular12),
        ("Regular/14", typography.regular14),
        ("Regular/16", typography.regular16),
        ("Regular/20", typography.regular20),
        ("Regular/24", typography.regular24),
        ("Medium/10", typography.medium10),
        ("Medium/12", typography.medium12),
        ("Medium/14", typography.medium14),
        ("Medium/16", typography.medium16),
        ("SemiBold/12", typography.semiBold12),
        ("SemiBold/14", typography.semiBold14),
        ("SemiBold/16", typography.semiBold16),
        ("SemiBold/20", typography.semiBold20),
        ("SemiBold/24", typography.semiBold24),
    ]
}()

private let radiusSamples: [(String, CGFloat)] = {
    let radius = ItdamTheme.radius
    return [
        ("radius/xs", radius.xs),
        ("radius/sm", radius.sm),
        ("radius/md", radius.md),
        ("radius/lg", radius.lg),
        ("radius/xl", radius.xl),
        ("radius/2xl", radius.xxl),
        ("radius/full", radius.full),
    ]
}()

private let spacingSamples: [(String, CGFloat)] = {
    let spacing = ItdamTheme.spacing
    return [
        ("spacing/2xs", spacing.xxs),
        ("spacing/xs", spacing.xs),
        ("spacing/sm", spacing.sm),
        ("spacing/md", spacing.md),
        ("spacing/lg", spacing.lg),
        ("spacing/xl", spacing.xl),
    ]
}()

/// 제목과 값 목록을 묶는 Preview 구역
private struct ThemeSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: ItdamTheme.spacing.sm) {
            Text(title)
                .itdamTextStyle(ItdamTheme.typography.semiBold20)
                .foregroundStyle(ItdamTheme.colors.textPrimary)
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(ItdamTheme.spacing.lg)
        .background(ItdamTheme.colors.bgCanvas)
    }
}

/// 견본과 피그마 이름을 나란히 두는 줄
private struct SampleRow<Sample: View>: View {
    let name: String
    @ViewBuilder let sample: Sample

    var body: some View {
        HStack(spacing: ItdamTheme.spacing.md) {
            sample
            Text(name)
                .itdamTextStyle(ItdamTheme.typography.regular14)
                .foregroundStyle(ItdamTheme.colors.textSecondary)
        }
    }
}

/// 용도별 색 25개
private struct ColorValues: View {
    var body: some View {
        ThemeSection(title: ThemePreviewValue.colorTitle) {
            ForEach(colorSamples, id: \.0) { name, color in
                SampleRow(name: name) {
                    RoundedRectangle(cornerRadius: ItdamTheme.radius.xs)
                        .fill(color)
                        .strokeBorder(ItdamTheme.colors.borderDefault, lineWidth: ThemePreviewValue.sampleBorderWidth)
                        .frame(width: ThemePreviewValue.sampleSize, height: ThemePreviewValue.sampleSize)
                }
            }
        }
    }
}

/// 글자 스타일 14개와 한글 줄바꿈 견본
private struct TextValues: View {
    var body: some View {
        ThemeSection(title: ThemePreviewValue.textTitle) {
            ForEach(textSamples, id: \.0) { name, style in
                Text("\(name)  \(ThemePreviewValue.sampleText)")
                    .itdamTextStyle(style)
                    .foregroundStyle(ItdamTheme.colors.textPrimary)
            }
            Text(ThemePreviewValue.lineBreakText)
                .itdamTextStyle(ItdamTheme.typography.regular16)
                .foregroundStyle(ItdamTheme.colors.textPrimary)
        }
    }
}

/// Pretendard 가변 글꼴의 9가지 굵기
private struct WeightValues: View {
    private let sampleStyleSize = ItdamTheme.typography.regular16.size

    var body: some View {
        ThemeSection(title: ThemePreviewValue.weightTitle) {
            ForEach(PretendardWeight.allCases, id: \.self) { weight in
                Text("\(weight.rawValue)  \(ThemePreviewValue.sampleText)")
                    .itdamTextStyle(ItdamTextStyle(weight: weight, size: sampleStyleSize))
                    .foregroundStyle(ItdamTheme.colors.textPrimary)
            }
        }
    }
}

/// 모서리 7개와 간격 6개
private struct RadiusAndSpacingValues: View {
    var body: some View {
        ThemeSection(title: ThemePreviewValue.radiusTitle) {
            ForEach(radiusSamples, id: \.0) { name, radius in
                SampleRow(name: name) {
                    RoundedRectangle(cornerRadius: radius)
                        .fill(ItdamTheme.colors.bgBrand)
                        .frame(width: ThemePreviewValue.sampleSize, height: ThemePreviewValue.sampleSize)
                }
            }
        }
        ThemeSection(title: ThemePreviewValue.spacingTitle) {
            ForEach(spacingSamples, id: \.0) { name, spacing in
                SampleRow(name: name) {
                    Rectangle()
                        .fill(ItdamTheme.colors.bgBrand)
                        .frame(width: spacing, height: ThemePreviewValue.sampleSize)
                }
            }
        }
    }
}

#Preview("용도별 색") {
    ScrollView { ColorValues() }
}

#Preview("글자") {
    ScrollView { TextValues() }
}

#Preview("글자 · 최대 크기") {
    ScrollView { TextValues() }
        .dynamicTypeSize(.accessibility5)
}

#Preview("글꼴 굵기") {
    ScrollView { WeightValues() }
}

#Preview("모서리 · 간격") {
    ScrollView { RadiusAndSpacingValues() }
}
