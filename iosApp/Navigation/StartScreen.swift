//
//  StartScreen.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SwiftUI

/// 번호 없는 시작 화면, 가입 단계를 확인해 첫 화면으로 이동
struct StartScreen: View {
    @Environment(ItdamNavigator.self) private var navigator
    @Environment(SignupStageHolder.self) private var signup

    var body: some View {
        ItdamTheme.colors.bgSurface
            .ignoresSafeArea()
            .task { navigator.navigateFromStart(signup.stage) }
    }
}
