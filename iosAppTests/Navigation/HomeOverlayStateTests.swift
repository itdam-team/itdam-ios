//
//  HomeOverlayStateTests.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

import Testing

@testable import Itdam

/// 홈 위에 겹치는 메뉴 · 시트 · 팝업이 규칙대로 열리고 닫히는지 확인하는 단위 테스트
struct HomeOverlayStateTests {
    private let expanded = makeState { $0.expandHealthCard() }
    private let menuOpen = makeState { $0.openAddMenu() }
    private let popupOpen = makeState {
        $0.expandHealthCard()
        $0.openPopupOnSheet()
    }

    @Test func startsAllClosed() {
        let state = HomeOverlayState()

        #expect(!state.isAddMenuOpen)
        #expect(!state.isHealthCardExpanded)
        #expect(!state.isPopupOnSheetOpen)
        #expect(state.isAddButtonVisible)
    }

    @Test func addButton_hiddenWhileSheetExpanded() {
        #expect(!expanded.isAddButtonVisible)
    }

    @Test func openAddMenu_whenSheetCollapsed_opensMenu() {
        #expect(menuOpen.isAddMenuOpen)
    }

    @Test func openAddMenu_whenSheetExpanded_staysSame() {
        var state = expanded
        state.openAddMenu()

        #expect(state == expanded)
    }

    @Test func closeAddMenu_closesMenu() {
        var state = menuOpen
        state.closeAddMenu()

        #expect(state == HomeOverlayState())
    }

    @Test func expandHealthCard_whenCollapsed_expandsSheet() {
        #expect(expanded.isHealthCardExpanded)
    }

    @Test func expandHealthCard_whenAddMenuOpen_staysSame() {
        var state = menuOpen
        state.expandHealthCard()

        #expect(state == menuOpen)
    }

    @Test func healthCardBar_whenAllClosed_expandsSheet() {
        var state = HomeOverlayState()
        state.openFromHealthCardBar()

        #expect(state == expanded)
    }

    @Test func healthCardBar_whenAddMenuOpen_onlyClosesMenu() {
        var state = menuOpen
        state.openFromHealthCardBar()

        #expect(state == HomeOverlayState())
    }

    @Test func openPopupOnSheet_whenSheetExpanded_opensPopup() {
        #expect(popupOpen.isPopupOnSheetOpen)
    }

    @Test func openPopupOnSheet_whenSheetCollapsed_staysSame() {
        var state = HomeOverlayState()
        state.openPopupOnSheet()

        #expect(state == HomeOverlayState())
    }

    @Test func closePopupOnSheet_keepsSheetExpanded() {
        var state = popupOpen
        state.closePopupOnSheet()

        #expect(state == expanded)
    }

    @Test func collapseHealthCard_closesPopupToo() {
        var state = popupOpen
        state.collapseHealthCard()

        #expect(state == HomeOverlayState())
    }

    @Test func arriveFromOtherScreen_closesEverything() {
        for opened in [menuOpen, expanded, popupOpen] {
            var state = opened
            state.arriveFromOtherScreen()

            #expect(state == HomeOverlayState())
        }
    }
}

private func makeState(_ change: (inout HomeOverlayState) -> Void) -> HomeOverlayState {
    var state = HomeOverlayState()
    change(&state)
    return state
}
