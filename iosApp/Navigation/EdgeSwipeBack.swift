//
//  EdgeSwipeBack.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SwiftUI
import UIKit

extension View {
    /// 시스템 머리글을 숨긴 NavigationStack에서도 왼쪽 끝을 밀어 뒤로 가도록 설정, 맨 아래 화면에 지정
    func edgeSwipeBackEnabled() -> some View {
        background(EdgeSwipeBackEnabler().accessibilityHidden(true))
    }
}

private struct EdgeSwipeBackEnabler: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> EdgeSwipeBackController { EdgeSwipeBackController() }

    func updateUIViewController(_ controller: EdgeSwipeBackController, context: Context) {}
}

/// 시스템은 머리글이 숨겨지면 끝 밀기를 끄므로, 쌓인 화면이 있으면 시작하도록 끝 밀기의 판단을 대신 처리
private final class EdgeSwipeBackController: UIViewController, UIGestureRecognizerDelegate {
    override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        navigationController?.interactivePopGestureRecognizer?.delegate = self
    }

    /// 맨 아래 화면이나 화면이 바뀌는 중에 시작하면 이동이 멈춰, 이때는 제외
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let navigationController else { return false }
        return navigationController.viewControllers.count > 1 && navigationController.transitionCoordinator == nil
    }
}
