//
//  ApiResultResultTests.swift
//  iosApp
//
//  Created by CHOI on 12/18/26.
//

import SharedLogic
import Testing

@testable import Itdam

/// 공유 로직 결과가 맞는 Swift Result로 바뀌는지 확인하는 단위 테스트
struct ApiResultResultTests {
    @Test func success_returnsDataAsExpectedType() throws {
        let result = ApiResultSuccess<NSString>(data: Sample.data as NSString).toResult(String.self)

        #expect(try result.get() == Sample.data)
    }

    @Test func success_withUnexpectedType_returnsUnknownError() {
        let result = ApiResultSuccess<NSString>(data: Sample.data as NSString).toResult(KotlinInt.self)

        guard case .failure(.unknownError) = result else {
            Issue.record("unknownError가 아님: \(result)")
            return
        }
    }

    @Test func serverError_keepsApiErrorAndHttpStatus() {
        let error = ApiError(code: Sample.errorCode, message: Sample.errorMessage, fields: Sample.fields, details: [:])
        let result = ApiResultServerError(error: error, httpStatus: Sample.httpStatus).toResult(String.self)

        guard case .failure(.serverError(let received, let httpStatus)) = result else {
            Issue.record("serverError가 아님: \(result)")
            return
        }
        #expect(received.code == Sample.errorCode)
        #expect(received.fields == Sample.fields)
        #expect(httpStatus == Int(Sample.httpStatus))
    }

    @Test func networkError_keepsCause() {
        let cause = KotlinThrowable(message: Sample.causeMessage)
        let result = ApiResultNetworkError(cause: cause).toResult(String.self)

        guard case .failure(.networkError(let received)) = result else {
            Issue.record("networkError가 아님: \(result)")
            return
        }
        #expect(received === cause)
    }

    @Test func unknownError_keepsCause() {
        let cause = KotlinThrowable(message: Sample.causeMessage)
        let result = ApiResultUnknownError(cause: cause).toResult(String.self)

        guard case .failure(.unknownError(let received)) = result else {
            Issue.record("unknownError가 아님: \(result)")
            return
        }
        #expect(received === cause)
    }
}

/// 테스트용 가상 값
private enum Sample {
    static let data = "가상 응답"
    static let errorCode = "VALIDATION_FAILED"
    static let errorMessage = "입력 형식 오류"
    static let fields = ["name": "missing"]
    static let httpStatus: Int32 = 400
    static let causeMessage = "가상 연결 실패"
}
