//
//  ApiFailure.swift
//  iosApp
//
//  Created by CHOI on 12/18/26.
//

import SharedLogic

/// 공유 로직 API 호출의 실패 이유, 공유 로직 ApiResult의 실패 세 가지에 대응
enum ApiFailure: Error {
    /// 서버가 2xx가 아닌 응답을 준 경우, 서버 공통 에러 형식과 HTTP 상태 코드
    case serverError(ApiError, httpStatus: Int)
    /// 연결 실패 · 시간 초과 등 서버 응답을 받지 못한 경우
    case networkError(KotlinThrowable)
    /// 응답 파싱 실패, 기대와 다른 성공 값 등 그 밖의 경우
    case unknownError(KotlinThrowable)
}
