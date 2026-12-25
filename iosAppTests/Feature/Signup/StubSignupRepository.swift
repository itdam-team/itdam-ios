//
//  StubSignupRepository.swift
//  iosApp
//
//  Created by CHOI on 12/24/26.
//

import SharedLogic

/// 정해 둔 저장 결과를 돌려주고 저장한 값을 기록하는 가입 저장소
@MainActor
final class StubSignupRepository: NSObject, SignupRepository {
    static let success: ApiResult = ApiResultSuccess<KotlinUnit>(data: KotlinUnit())
    static let networkError: ApiResult = ApiResultNetworkError(cause: KotlinThrowable(message: "가상 연결 실패"))

    var result: ApiResult = StubSignupRepository.success
    /// 저장하는 도중에 할 일, 저장 중 상태를 확인할 때 사용
    var duringSave: () async -> Void = {}
    private(set) var savedConsents: [ServiceConsent] = []
    private(set) var savedInfos: [BasicInfo] = []

    func saveConsent(consent: ServiceConsent) async throws -> ApiResult {
        savedConsents.append(consent)
        await duringSave()
        return result
    }

    func saveBasicInfo(info: BasicInfo) async throws -> ApiResult {
        savedInfos.append(info)
        await duringSave()
        return result
    }

    func getBasicInfo() async throws -> ApiResult { result }
}
