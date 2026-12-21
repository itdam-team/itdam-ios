//
//  Color.swift
//  iosApp
//
//  Created by CHOI on 12/19/26.
//

import SwiftUI

/// 디자인 시스템(잇담 DS) 원색표, 화면에서는 `ItdamColors`를 쓰고 원색이 직접 필요할 때만 사용
enum ItdamPalette {
    static let white = Color(hex: 0xFFFFFF)

    static let gray100 = Color(hex: 0xF4F5F8)
    static let gray200 = Color(hex: 0xEEEEEE)
    static let gray300 = Color(hex: 0xD3D4DA)
    static let gray400 = Color(hex: 0xA3A3A3)
    static let gray500 = Color(hex: 0x858585)
    static let gray600 = Color(hex: 0x767676)
    static let gray700 = Color(hex: 0x4E505B)
    static let gray800 = Color(hex: 0x2C2C2C)
    static let gray900 = Color(hex: 0x111111)
    static let gray950 = Color(hex: 0x21212F)

    static let primary50 = Color(hex: 0xE4EDFC)
    static let primary100 = Color(hex: 0xBFD7FF)
    static let primary200 = Color(hex: 0x9EC2FF)
    static let primary300 = Color(hex: 0x78AAFF)
    static let primary400 = Color(hex: 0x4188FE)
    static let primary500 = Color(hex: 0x0A63FD)

    static let secondary50 = Color(hex: 0xFFFBE6)
    static let secondary100 = Color(hex: 0xFDF0CC)
    static let secondary200 = Color(hex: 0xFCE199)
    static let secondary300 = Color(hex: 0xFAD266)
    static let secondary400 = Color(hex: 0xF9C332)
    static let secondary500 = Color(hex: 0xF8B400)

    static let red500 = Color(hex: 0xE5484D)
}

/// 디자인 시스템 용도별 색, 피그마 이름(예: text/tertiary)에서 / · - 를 빼고 이어 쓴 이름
struct ItdamColors {
    let bgAccent: Color
    let bgAccentSubtle: Color
    let bgBrand: Color
    let bgBrandPressed: Color
    let bgBrandSubtle: Color
    let bgCanvas: Color
    let bgDisabled: Color
    let bgInverse: Color
    let bgSurface: Color
    let bgSurfaceSubtle: Color
    let borderBrand: Color
    let borderDefault: Color
    let borderError: Color
    let borderStrong: Color
    let iconBrand: Color
    let iconDefault: Color
    let iconOnColor: Color
    let iconSecondary: Color
    let textBrand: Color
    let textDisabled: Color
    let textError: Color
    let textOnColor: Color
    let textPrimary: Color
    let textSecondary: Color
    let textTertiary: Color
}

extension ItdamColors {
    /// 라이트 모드 용도별 색, 디자인 시스템에 라이트 모드만 있어 다크 색은 두지 않음
    static let light = ItdamColors(
        bgAccent: ItdamPalette.secondary500,
        bgAccentSubtle: ItdamPalette.secondary50,
        bgBrand: ItdamPalette.primary500,
        bgBrandPressed: ItdamPalette.primary400,
        bgBrandSubtle: ItdamPalette.primary50,
        bgCanvas: ItdamPalette.gray100,
        bgDisabled: ItdamPalette.gray500,
        bgInverse: ItdamPalette.gray950,
        bgSurface: ItdamPalette.white,
        bgSurfaceSubtle: ItdamPalette.gray200,
        borderBrand: ItdamPalette.primary500,
        borderDefault: ItdamPalette.gray300,
        borderError: ItdamPalette.red500,
        borderStrong: ItdamPalette.gray400,
        iconBrand: ItdamPalette.primary500,
        iconDefault: ItdamPalette.gray900,
        iconOnColor: ItdamPalette.white,
        iconSecondary: ItdamPalette.gray600,
        textBrand: ItdamPalette.primary500,
        textDisabled: ItdamPalette.gray400,
        textError: ItdamPalette.red500,
        textOnColor: ItdamPalette.white,
        textPrimary: ItdamPalette.gray900,
        textSecondary: ItdamPalette.gray700,
        textTertiary: ItdamPalette.gray600
    )
}

extension Color {
    /// 피그마 표기와 같은 0xRRGGBB 값으로 만드는 sRGB 색
    fileprivate init(hex: UInt32) {
        self.init(
            .sRGB,
            red: HexComponent.value(hex, shift: HexComponent.redShift),
            green: HexComponent.value(hex, shift: HexComponent.greenShift),
            blue: HexComponent.value(hex, shift: HexComponent.blueShift)
        )
    }
}

/// 0xRRGGBB 값에서 빨강 · 초록 · 파랑 한 칸(0 ~ 255)을 꺼내 0 ~ 1로 바꾸는 값
private enum HexComponent {
    static let redShift: UInt32 = 16
    static let greenShift: UInt32 = 8
    static let blueShift: UInt32 = 0
    static let mask: UInt32 = 0xFF
    static let maxValue = 255.0

    static func value(_ hex: UInt32, shift: UInt32) -> Double {
        Double((hex >> shift) & mask) / maxValue
    }
}
