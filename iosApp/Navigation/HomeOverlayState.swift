//
//  HomeOverlayState.swift
//  iosApp
//
//  Created by CHOI on 12/23/26.
//

/// 02-01 홈 위에 겹치는 상태, 02-02 추가 메뉴 · 05-01 건강 카드 시트 · 시트 위에 뜨는 팝업
///
/// 시트는 홈 안에 그려 다른 화면으로 가도 펼친 채로 두고, 뒤로 돌아오면 그대로 표시
struct HomeOverlayState: Equatable {
    private(set) var isAddMenuOpen = false
    private(set) var isHealthCardExpanded = false
    private(set) var isPopupOnSheetOpen = false

    /// [+]는 건강 카드 시트가 접혀 있을 때만 표시
    var isAddButtonVisible: Bool { !isHealthCardExpanded }

    /// 시트가 펼쳐져 있으면 [+]가 없어 그대로 유지
    mutating func openAddMenu() {
        guard !isHealthCardExpanded else { return }
        isAddMenuOpen = true
    }

    /// 추가 메뉴의 [×]나 바깥을 누르면 메뉴만 닫기
    mutating func closeAddMenu() {
        isAddMenuOpen = false
    }

    /// 건강 카드 바를 누르거나 위로 밀면 시트 펼치기, 추가 메뉴가 열린 동안은 바도 바깥이라 메뉴만 닫기
    mutating func openFromHealthCardBar() {
        if isAddMenuOpen {
            closeAddMenu()
        } else {
            expandHealthCard()
        }
    }

    /// 추가 메뉴가 열린 동안은 펼치지 않고 그대로 유지
    mutating func expandHealthCard() {
        guard !isAddMenuOpen else { return }
        isHealthCardExpanded = true
    }

    /// 시트를 접으면 시트 위의 팝업도 함께 닫기
    mutating func collapseHealthCard() {
        isHealthCardExpanded = false
        isPopupOnSheetOpen = false
    }

    /// 03-03 진료 확인 팝업은 펼쳐진 시트 위에서만 열기
    mutating func openPopupOnSheet() {
        guard isHealthCardExpanded else { return }
        isPopupOnSheetOpen = true
    }

    /// 팝업을 닫으면 펼쳐진 시트로 돌아가기
    mutating func closePopupOnSheet() {
        isPopupOnSheetOpen = false
    }

    /// 다른 화면에서 홈으로 가는 버튼([홈으로] · 알림 · 일정 저장)으로 오면 모두 닫힌 상태로 시작
    mutating func arriveFromOtherScreen() {
        self = HomeOverlayState()
    }
}
