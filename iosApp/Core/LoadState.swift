//
//  LoadState.swift
//  iosApp
//
//  Created by CHOI on 12/26/26.
//

/// 화면에 들어올 때 불러오는 값의 상태
enum LoadState<Value> {
    case loading
    case failed
    case loaded(Value)

    /// 불러온 값, 불러오는 중이거나 실패했으면 nil
    var value: Value? {
        if case .loaded(let value) = self { value } else { nil }
    }
}

extension LoadState: Equatable where Value: Equatable {}
