//
//  TermsFullTextSheet.swift
//  iosApp
//
//  Created by CHOI on 12/24/26.
//

import SwiftUI

/// 약관 · 방침 전문 시트, 01-01 약관 링크와 01-02 동의 줄 화살표에서 열고 제목은 `term`의 이름
struct TermsFullTextSheet: View {
    let term: ConsentTerm

    var body: some View {
        ItdamBottomSheet(title: term.label) {
            Text(FullTextValue.placeholder)
                .itdamTextStyle(ItdamTheme.typography.regular16)
                .foregroundStyle(ItdamTheme.colors.textPrimary)
        }
    }
}

private enum FullTextValue {
    // 임시 - 약관 전문 나오면 교체
    static let placeholder = "전문은 준비 중이에요"
}

#Preview {
    TermsFullTextSheet(term: .termsOfService)
}

#Preview("글자 최대") {
    TermsFullTextSheet(term: .healthInformation)
        .dynamicTypeSize(.accessibility5)
}
