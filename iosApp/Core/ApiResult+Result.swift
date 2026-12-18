//
//  ApiResult+Result.swift
//  iosApp
//
//  Created by CHOI on 12/18/26.
//

import SharedLogic

/// 공유 로직 ApiResult를 Swift Result로 바꾸는 변환, 화면 · ViewModel은 이 변환으로만 결과를 받음
extension ApiResult {
    /// 성공 값을 `type`으로 꺼낸 Result, 성공 값의 타입이 다르면 unknownError
    func toResult<T>(_ type: T.Type) -> Result<T, ApiFailure> {
        switch self {
        case let success as ApiResultSuccess<AnyObject>:
            guard let data = success.data as? T else {
                return .failure(.unknownError(KotlinThrowable(message: "\(ApiResultMessage.unexpectedData) \(T.self)")))
            }
            return .success(data)
        case let failure as ApiResultServerError:
            return .failure(.serverError(failure.error, httpStatus: Int(failure.httpStatus)))
        case let failure as ApiResultNetworkError:
            return .failure(.networkError(failure.cause))
        case let failure as ApiResultUnknownError:
            return .failure(.unknownError(failure.cause))
        default:
            return .failure(.unknownError(KotlinThrowable(message: "\(ApiResultMessage.unknownCase) \(Self.self)")))
        }
    }
}

/// 변환 실패를 알리는 오류 메시지, 화면에 보이지 않고 로그 · 디버깅용
private enum ApiResultMessage {
    static let unexpectedData = "성공 값의 타입이 기대와 다름:"
    static let unknownCase = "알 수 없는 ApiResult 경우:"
}
