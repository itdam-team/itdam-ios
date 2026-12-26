//
//  StubQuestionnaireRepository.swift
//  iosApp
//
//  Created by CHOI on 12/26/26.
//

import SharedLogic

/// 정해 둔 항목 상태를 돌려주는 문진 저장소, 답 조회와 저장은 늘 성공
@MainActor
final class StubQuestionnaireRepository: NSObject, QuestionnaireRepository {
    static let networkError: ApiResult = ApiResultNetworkError(cause: KotlinThrowable(message: "가상 연결 실패"))

    var itemStatuses: ApiResult
    /// 항목 상태를 조회하는 도중에 할 일, 불러오는 중 상태를 확인할 때 사용
    var duringLoad: () -> Void = {}

    init(statuses: [QuestionnaireItem: QuestionnaireItemStatus] = [:]) {
        itemStatuses = Self.success(statuses)
    }

    static func success(_ statuses: [QuestionnaireItem: QuestionnaireItemStatus]) -> ApiResult {
        ApiResultSuccess<NSDictionary>(data: statuses as NSDictionary)
    }

    func getItemStatuses() async throws -> ApiResult {
        duringLoad()
        return itemStatuses
    }

    func getCurrentMedicationAnswer() async throws -> ApiResult { ApiResultSuccess<PresenceAnswer>(data: .no) }
    func getDiagnosedDiseases() async throws -> ApiResult { saved }
    func getDrugReactions() async throws -> ApiResult { saved }
    func getHospitalizations() async throws -> ApiResult { saved }
    func getMedicalDevices() async throws -> ApiResult { saved }
    func getSurgeries() async throws -> ApiResult { saved }
    func saveCurrentMedicationAnswer(presence: PresenceAnswer) async throws -> ApiResult { saved }
    func saveDiagnosedDiseases(presence: PresenceAnswer, diseaseNames: [String]) async throws -> ApiResult { saved }
    func saveDiseaseRecords(records: [DiseaseRecord]) async throws -> ApiResult { saved }
    func saveDrugReactions(answer: RecordAnswer<DrugReactionRecord>) async throws -> ApiResult { saved }
    func saveHospitalizations(answer: RecordAnswer<HospitalizationRecord>) async throws -> ApiResult { saved }
    func saveMedicalDevices(answer: RecordAnswer<MedicalDeviceRecord>) async throws -> ApiResult { saved }
    func saveSurgeries(answer: RecordAnswer<SurgeryRecord>) async throws -> ApiResult { saved }
    func skipItem(item: QuestionnaireItem) async throws -> ApiResult { saved }

    private var saved: ApiResult { ApiResultSuccess<KotlinUnit>(data: KotlinUnit()) }
}

extension QuestionnaireStatusLoader {
    /// 정해 둔 항목 상태와 mock 약 묶음으로 만든 조회
    @MainActor
    static func stub(_ repository: StubQuestionnaireRepository) -> QuestionnaireStatusLoader {
        let container = SharedContainer(config: AppConfig(baseUrl: "", useMock: true, enableNetworkLog: false))
        return QuestionnaireStatusLoader(
            questionnaireRepository: repository,
            medicationBundleRepository: container.medicationBundleRepository
        )
    }
}
