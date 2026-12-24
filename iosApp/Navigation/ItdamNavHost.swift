//
//  ItdamNavHost.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SwiftUI

/// 앱 전체의 화면 이동, 시작 화면에서 가입 단계를 확인해 첫 화면으로 이동
struct ItdamNavHost: View {
    @State private var navigator = ItdamNavigator()
    @State private var edgeSwipeInterceptor = EdgeSwipeInterceptor()

    var body: some View {
        NavigationStack(path: $navigator.stack.path) {
            RouteScreen(route: navigator.stack.root)
                .id(navigator.stack.root)
                .edgeSwipeBackEnabled(interceptor: edgeSwipeInterceptor)
                .navigationDestination(for: ItdamRoute.self) { RouteScreen(route: $0) }
        }
        .id(navigator.stackGeneration)
        .environment(navigator)
        .environment(\.edgeSwipeInterceptor, edgeSwipeInterceptor)
    }
}

/// 라우트에 맞는 화면, 머리글은 화면마다 직접 그려 시스템 머리글은 숨김 처리
private struct RouteScreen: View {
    let route: ItdamRoute

    var body: some View {
        screen
            .toolbar(.hidden, for: .navigationBar)
    }

    @ViewBuilder private var screen: some View {
        switch route {
        case .start: StartScreen()
        case .login, .serviceConsent, .basicInfoInput, .questionnaireChecklist, .diagnosedDisease, .diseaseRecord, .drugReaction, .surgery,
            .hospitalization, .medicalDevice, .currentMedication, .questionnaireStepDone:
            SignupGraph(route: route)
        case .home: HomeGraph()
        case .visitList, .visitScheduleInput, .visitScheduleDone, .visitSelect, .cheatSheet, .visitSummary, .visitDone:
            VisitGraph(route: route)
        case .medicationRecord, .medicationList, .medicationRegister, .envelopeCapture, .medicationConfirm, .medicationRegisterDone:
            MedicationGraph(route: route)
        case .healthCardSharing, .more, .basicInfoEdit, .notificationSettings, .notifications:
            SettingsGraph(route: route)
        #if DEBUG
            case .debugSignupStage: DebugSignupStageScreen()
        #endif
        }
    }
}
