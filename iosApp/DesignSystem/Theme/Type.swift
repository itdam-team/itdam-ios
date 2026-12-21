//
//  Type.swift
//  iosApp
//
//  Created by CHOI on 12/19/26.
//

import SwiftUI
import UIKit

/// 디자인 시스템 글꼴 Pretendard의 굵기, 가변 글꼴 하나에 이름 붙은 Thin(100) ~ Black(900) 9가지
enum PretendardWeight: String, CaseIterable {
    case thin = "PretendardVariable-Thin"
    case extraLight = "PretendardVariable-ExtraLight"
    case light = "PretendardVariable-Light"
    case regular = "PretendardVariable-Regular"
    case medium = "PretendardVariable-Medium"
    case semiBold = "PretendardVariable-SemiBold"
    case bold = "PretendardVariable-Bold"
    case extraBold = "PretendardVariable-ExtraBold"
    case black = "PretendardVariable-Black"

    /// 이 굵기의 Pretendard 글꼴, 글꼴을 찾지 못하면 같은 크기의 시스템 글꼴
    func font(size: CGFloat) -> UIFont {
        UIFont(name: rawValue, size: size) ?? .systemFont(ofSize: size)
    }
}

/// 디자인 시스템 글자 스타일 하나, 피그마 글자 스타일의 굵기와 크기(pt)
struct ItdamTextStyle {
    let weight: PretendardWeight
    let size: CGFloat

    /// 시스템 글자 크기 설정에 맞춘 글자 크기, 모든 스타일이 iOS 본문(body) 기준 같은 비율로 확대
    func scaledSize(for dynamicTypeSize: DynamicTypeSize) -> CGFloat {
        let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(dynamicTypeSize))
        return UIFontMetrics(forTextStyle: .body).scaledValue(for: size, compatibleWith: traits)
    }
}

/// 디자인 시스템 글자 스타일, 피그마 이름(예: SemiBold/20)을 굵기와 크기로 이어 쓴 이름
struct ItdamTypography {
    let regular12 = ItdamTextStyle(weight: .regular, size: FontSize.size12)
    let regular14 = ItdamTextStyle(weight: .regular, size: FontSize.size14)
    let regular16 = ItdamTextStyle(weight: .regular, size: FontSize.size16)
    let regular20 = ItdamTextStyle(weight: .regular, size: FontSize.size20)
    let regular24 = ItdamTextStyle(weight: .regular, size: FontSize.size24)
    let medium10 = ItdamTextStyle(weight: .medium, size: FontSize.size10)
    let medium12 = ItdamTextStyle(weight: .medium, size: FontSize.size12)
    let medium14 = ItdamTextStyle(weight: .medium, size: FontSize.size14)
    let medium16 = ItdamTextStyle(weight: .medium, size: FontSize.size16)
    let semiBold12 = ItdamTextStyle(weight: .semiBold, size: FontSize.size12)
    let semiBold14 = ItdamTextStyle(weight: .semiBold, size: FontSize.size14)
    let semiBold16 = ItdamTextStyle(weight: .semiBold, size: FontSize.size16)
    let semiBold20 = ItdamTextStyle(weight: .semiBold, size: FontSize.size20)
    let semiBold24 = ItdamTextStyle(weight: .semiBold, size: FontSize.size24)
}

extension View {
    /// 디자인 시스템 글자 스타일 적용, Pretendard · 줄 높이 140% · 늘어난 높이를 위아래에 똑같이 나눠 글자 가운데 · 시스템 글자 크기 반영
    func itdamTextStyle(_ style: ItdamTextStyle) -> some View {
        modifier(ItdamTextStyleModifier(style: style))
    }
}

/// 글자 스타일을 글꼴 · 줄 간격 · 위아래 여백으로 바꿔 적용하는 modifier
private struct ItdamTextStyleModifier: ViewModifier {
    let style: ItdamTextStyle
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func body(content: Content) -> some View {
        let size = style.scaledSize(for: dynamicTypeSize)
        let font = style.weight.font(size: size)
        // 글꼴 기본 줄 높이에서 140%까지 늘어난 만큼을 줄 사이에 넣고, 첫 줄 위 · 마지막 줄 아래에 절반씩 둬 피그마와 같은 줄 높이로 표시
        let extraHeight = max(0, size * LineHeight.ratio - font.lineHeight)
        content
            .font(Font(font))
            .lineSpacing(extraHeight)
            .padding(.vertical, extraHeight * LineHeight.halfShare)
    }
}

/// 디자인 시스템 글자 크기(pt), 시스템 글자 크기 설정에 맞춰 커지기 전 값
private enum FontSize {
    static let size10: CGFloat = 10
    static let size12: CGFloat = 12
    static let size14: CGFloat = 14
    static let size16: CGFloat = 16
    static let size20: CGFloat = 20
    static let size24: CGFloat = 24
}

/// 디자인 시스템 줄 높이 140%와 늘어난 높이를 위아래에 나누는 비율
private enum LineHeight {
    static let ratio: CGFloat = 1.4
    static let halfShare: CGFloat = 0.5
}
