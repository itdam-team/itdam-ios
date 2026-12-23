//
//  HomeBottomBar.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import SwiftUI

/// 02-02 추가 메뉴의 버튼 하나, 아이콘과 이름
struct AddMenuItem {
    let text: String
    let icon: ImageResource
    let onClick: () -> Void
}

/// 02-01 홈 아래 영역, 건강 카드 바와 바의 위 끝 가운데에 걸친 [+]
///
/// 02-02 추가 메뉴가 열린 동안 바를 어둡게 덮고 [+] 자리에 [×], 그 위에 메뉴 버튼을 나란히 표시
struct HomeBottomBar: View {
    let userName: String?
    let isAddButtonVisible: Bool
    let isAddMenuOpen: Bool
    let addMenuItems: [AddMenuItem]
    let onAddClick: () -> Void
    let onCloseAddMenu: () -> Void
    let onOpenHealthCard: () -> Void

    var body: some View {
        HealthCardBar(userName: userName, isDimmed: isAddMenuOpen, onOpen: onOpenHealthCard)
            .accessibilityHidden(isAddMenuOpen)
            // [+] · [×]의 가운데가 바의 위 끝에 오도록 바를 버튼 반만큼 아래에 배치
            .padding(.top, BarValue.addButtonSize * BarValue.half)
            .overlay(alignment: .top) { fabButton }
            // 메뉴를 열어도 홈의 내용이 밀리지 않도록 바의 높이에 넣지 않고 바로 위에 띄워 배치
            .overlay(alignment: .top) {
                Color.clear
                    .frame(height: 0)
                    .overlay(alignment: .bottom) { addMenu }
            }
    }

    @ViewBuilder private var fabButton: some View {
        if isAddMenuOpen {
            ItdamFabButton(description: BarText.close, size: BarValue.addButtonSize, isClose: true, onClick: onCloseAddMenu)
        } else if isAddButtonVisible {
            ItdamFabButton(description: BarText.addMenu, size: BarValue.addButtonSize, onClick: onAddClick)
        }
    }

    @ViewBuilder private var addMenu: some View {
        if isAddMenuOpen {
            AddMenu(items: addMenuItems)
                .padding(.bottom, ItdamTheme.spacing.lg)
        }
    }
}

/// 02-02 추가 메뉴, 흰 버튼을 같은 너비로 나란히 표시
private struct AddMenu: View {
    let items: [AddMenuItem]

    var body: some View {
        HStack(spacing: ItdamTheme.spacing.lg) {
            ForEach(items, id: \.text) { item in
                Button(action: item.onClick) { label(item) }
                    .dimsWhenPressed()
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, BarValue.menuHorizontalPadding)
    }

    private func label(_ item: AddMenuItem) -> some View {
        VStack(spacing: ItdamTheme.spacing.md) {
            // 두 아이콘의 크기가 달라도 이름 줄이 맞도록 같은 칸에 가운데 정렬
            Image(item.icon)
                .frame(width: BarValue.menuIconBoxSize, height: BarValue.menuIconBoxSize)
            Text(item.text)
                .itdamTextStyle(ItdamTheme.typography.medium14)
                .foregroundStyle(ItdamTheme.colors.textBrand)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, ItdamTheme.spacing.lg)
        .padding(.top, BarValue.menuTopPadding)
        .padding(.bottom, BarValue.menuBottomPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(ItdamTheme.colors.bgSurface, in: RoundedRectangle(cornerRadius: ItdamTheme.radius.xl))
    }
}

/// 02-01 홈 아래에 고정된 건강 카드 바, 누르거나 위로 밀면 05-01 건강 카드 시트 펼치기
///
/// 왼쪽에 기본 정보의 이름, 이름을 불러오기 전이나 못 불러오면 이름 자리만 비우고 표시
private struct HealthCardBar: View {
    let userName: String?
    let isDimmed: Bool
    let onOpen: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: ItdamTheme.spacing.md) {
                name
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(BarText.open)
                    .itdamTextStyle(ItdamTheme.typography.regular16)
                    .foregroundStyle(ItdamTheme.colors.textSecondary)
            }
            .padding(.horizontal, BarValue.horizontalPadding)
            .padding(.top, ItdamTheme.spacing.xl)
            .padding(.bottom, ItdamTheme.spacing.lg)
            .frame(minHeight: BarValue.minHeight)
            .background { background.ignoresSafeArea(edges: .bottom) }
            .contentShape(Rectangle())
        }
        .dimsWhenPressed()
        // 끌기로 인식된 뒤에는 누르기가 취소되도록 끌기를 우선 처리
        .highPriorityGesture(
            DragGesture().onEnded { drag in
                if drag.translation.height < 0 { onOpen() }
            }
        )
    }

    // 이름과 "님"의 글자 크기가 달라도 긴 이름이 한 글처럼 줄바꿈되도록 이어서 표시
    @ViewBuilder private var name: some View {
        if let userName {
            let honorificStyle = ItdamTheme.typography.regular14
            let honorificFont = Font(honorificStyle.weight.font(size: honorificStyle.scaledSize(for: dynamicTypeSize)))
            let honorific = Text(BarText.honorific).font(honorificFont).foregroundStyle(ItdamTheme.colors.textSecondary)
            Text("\(userName) \(honorific)")
                .itdamTextStyle(ItdamTheme.typography.semiBold20)
                .foregroundStyle(ItdamTheme.colors.textPrimary)
        } else {
            Color.clear.frame(height: 0)
        }
    }

    private var background: some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: ItdamTheme.radius.xxl, topTrailingRadius: ItdamTheme.radius.xxl)
        return
            shape
            .fill(ItdamPalette.primary100)
            .overlay {
                // 추가 메뉴가 열린 동안 바도 뒤 화면과 같은 정도로 어둡게 표시
                if isDimmed { shape.fill(HomeOverlayStyle.scrimColor) }
            }
    }
}

/// 홈 위에 메뉴나 시트가 겹칠 때 함께 쓰는 값
enum HomeOverlayStyle {
    /// 뒤 화면을 어둡게 덮는 색, 검정 32%
    static let scrimColor = Color.black.opacity(0.32)
}

/// 디자인 시스템에 없는 High fi 값
private enum BarValue {
    static let half: CGFloat = 0.5
    static let addButtonSize: CGFloat = 51
    static let minHeight: CGFloat = 73
    static let horizontalPadding: CGFloat = 28
    static let menuHorizontalPadding: CGFloat = 36
    static let menuTopPadding: CGFloat = 32
    static let menuBottomPadding: CGFloat = 24
    static let menuIconBoxSize: CGFloat = 28
}

private enum BarText {
    static let open = "건강카드 열기"
    static let honorific = "님"
    static let addMenu = "추가 메뉴"
    static let close = "닫기"
}

private enum PreviewValue {
    static let name = "홍길동"
    static let items = [
        AddMenuItem(text: "일정 등록", icon: .icCalendarMenu) {},
        AddMenuItem(text: "먹는 약 추가", icon: .icPillMenu) {},
    ]

    static func bar(isAddMenuOpen: Bool) -> some View {
        ItdamTheme.colors.bgSurface
            .safeAreaInset(edge: .bottom) {
                HomeBottomBar(
                    userName: name,
                    isAddButtonVisible: true,
                    isAddMenuOpen: isAddMenuOpen,
                    addMenuItems: items,
                    onAddClick: {},
                    onCloseAddMenu: {},
                    onOpenHealthCard: {}
                )
            }
    }
}

#Preview("건강 카드 바") {
    PreviewValue.bar(isAddMenuOpen: false)
}

#Preview("추가 메뉴 · 글자 최대") {
    PreviewValue.bar(isAddMenuOpen: true)
        .dynamicTypeSize(.accessibility5)
}
