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
    func edgeSwipeBackEnabled(interceptor: EdgeSwipeInterceptor) -> some View {
        background(EdgeSwipeBackEnabler(interceptor: interceptor).accessibilityHidden(true))
    }

    /// `isActive`인 동안 왼쪽 끝을 밀면 뒤로 가지 않고 `action` 호출, 적던 내용이 있어 나가기 전에 물어볼 화면에 지정
    func interceptsEdgeSwipeBack(when isActive: Bool, perform action: @escaping () -> Void) -> some View {
        modifier(EdgeSwipeInterceptModifier(isActive: isActive, action: action))
    }
}

extension EnvironmentValues {
    /// 끝 밀기를 가로챌 화면이 등록하는 곳, 화면 이동이 없는 Preview에서는 nil
    @Entry var edgeSwipeInterceptor: EdgeSwipeInterceptor?
}

/// 지금 보이는 화면이 끝 밀기 대신 할 일
@MainActor
final class EdgeSwipeInterceptor {
    fileprivate var action: (() -> Void)?
    private var owner: UUID?

    fileprivate func register(_ action: @escaping () -> Void, owner: UUID) {
        self.action = action
        self.owner = owner
    }

    /// 다른 화면이 이미 등록했으면 그대로 유지
    fileprivate func unregister(owner: UUID) {
        guard self.owner == owner else { return }
        action = nil
        self.owner = nil
    }
}

private struct EdgeSwipeInterceptModifier: ViewModifier {
    let isActive: Bool
    let action: () -> Void
    @Environment(\.edgeSwipeInterceptor) private var interceptor
    @State private var owner = UUID()

    func body(content: Content) -> some View {
        content
            .onAppear { update(isActive: isActive) }
            .onChange(of: isActive) { _, isActive in update(isActive: isActive) }
            .onDisappear { update(isActive: false) }
    }

    private func update(isActive: Bool) {
        if isActive {
            interceptor?.register(action, owner: owner)
        } else {
            interceptor?.unregister(owner: owner)
        }
    }
}

private struct EdgeSwipeBackEnabler: UIViewControllerRepresentable {
    let interceptor: EdgeSwipeInterceptor

    func makeUIViewController(context: Context) -> EdgeSwipeBackController { EdgeSwipeBackController(interceptor: interceptor) }

    func updateUIViewController(_ controller: EdgeSwipeBackController, context: Context) {}
}

/// 시스템은 머리글이 숨겨지면 끝 밀기를 끄므로, 쌓인 화면이 있으면 시작하도록 끝 밀기의 판단을 대신 처리
private final class EdgeSwipeBackController: UIViewController, UIGestureRecognizerDelegate {
    private let interceptor: EdgeSwipeInterceptor

    init(interceptor: EdgeSwipeInterceptor) {
        self.interceptor = interceptor
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        navigationController?.interactivePopGestureRecognizer?.delegate = self
    }

    /// 맨 아래 화면이나 화면이 바뀌는 중에 시작하면 이동이 멈춰, 이때는 제외
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let navigationController else { return false }
        guard navigationController.viewControllers.count > 1, navigationController.transitionCoordinator == nil else { return false }
        guard let action = interceptor.action else { return true }
        action()
        return false
    }
}
