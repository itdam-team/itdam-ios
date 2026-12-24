# 잇담 - iOS App
> 복약·진료 기록과 건강 카드를 한곳에서 관리하는 iOS 앱


### 📱 프로젝트 소개

**잇담**은 환자 본인이 복약·진료 기록을 남기고, 의료정보를 바탕으로 한 건강 카드를 관리하는 앱입니다. <br>
화면은 iOS 네이티브 SwiftUI로 만들고, 네트워크·도메인 규칙 같은 공유 로직은 [itdam-android](https://github.com/itdam-team/itdam-android)에서 배포한 버전을 받아 씁니다.

---

### 🏗️ 폴더 구조

| 폴더 | 내용 |
|------|------|
| [`iosApp`](./iosApp) | iOS 앱 - SwiftUI 화면, 현재는 공유 로직만 연결한 최소 화면 |
| [`Packages/SharedLogic`](./Packages/SharedLogic) | 배포된 공유 로직을 받아 오는 Swift 패키지 - 사용할 버전과 체크섬 |
| [`Configuration`](./Configuration) | 앱 이름, 번들 ID, 버전 설정 |

---

### ⚒️ 기술 스택

| 분류 | 기술 |
|------|------|
| **Language** | Swift |
| **UI** | SwiftUI |
| **Shared Logic** | Kotlin Multiplatform (XCFramework) |
| **Dependency** | Swift Package Manager |

---

### 🔧 실행

Xcode에서 `iosApp.xcodeproj`를 열어 실행합니다. 공유 로직은 처음 열 때 자동으로 내려받으므로 JDK나 안드로이드 레포가 필요하지 않습니다.

- 최소 iOS 버전: 18.0

---

### 🔀 mock · 서버 저장소

| 빌드 | 사용하는 저장소 |
|------|------|
| Debug | 기본은 mock 저장소(가상 데이터), 아래 방법으로 서버 저장소로 변경 가능 |
| Release | 항상 서버 저장소, 서버 저장소가 아직 없는 기능은 mock 저장소 |

debug 앱에서 서버 저장소를 쓰려면 `Configuration/Local.xcconfig` 파일을 만들어 아래 한 줄을 적고 다시 빌드 (커밋 대상에서 제외)

```xcconfig
ITDAM_USE_MOCK=NO
```

debug 앱의 가입 단계 바꾸기 화면은 mock 저장소일 때만 표시

---

### 🧹 코드 형식

Xcode에 포함된 swift-format을 쓰므로 따로 설치하지 않습니다. 규칙은 [`.swift-format`](./.swift-format)에 있고, 한 줄 최대 140자와 들여쓰기 4칸 외에는 기본값입니다.

**검사**

```bash
xcrun swift-format lint --strict --recursive iosApp iosAppTests Packages/SharedLogic/Package.swift
```

**자동 수정**

```bash
xcrun swift-format format --in-place --recursive iosApp iosAppTests Packages/SharedLogic/Package.swift
```

타입 이름처럼 자동으로 고쳐지지 않는 항목은 검사 결과를 보고 직접 고칩니다.

---

### 🔄 공유 로직

원본은 [itdam-android의 `sharedLogic`](https://github.com/itdam-team/itdam-android/tree/develop/sharedLogic) 하나이며, 이 레포에서는 고치지 않습니다.

**버전 올리기**

1. [itdam-android Releases](https://github.com/itdam-team/itdam-android/releases)에서 `shared-x.y.z` 릴리스를 확인
2. 릴리스 본문의 `version`, `checksum` 두 줄을 [`Package.swift`](./Packages/SharedLogic/Package.swift)에 교체
3. 빌드를 확인하고 작업할 이슈의 첫 커밋으로 추가

| 바뀐 자리 | 예시 | 필요한 작업 |
|------|------|------|
| 끝자리 | `0.1.0` → `0.1.1` | 버전만 교체 |
| 가운데 자리 | `0.1.0` → `0.2.0` | 버전 교체와 iOS 코드 수정 |

**iOS에서 로직이 먼저 필요할 때**

1. itdam-android에 로직만 다루는 이슈를 만들어 수정하고 `develop`에 병합
2. 병합하면 새 버전이 자동으로 배포
3. 이 레포에서 버전을 올린 뒤 화면 작업

새 로직이 필요 없으면 이 레포에서 바로 작업합니다.

**병합 전에 시험할 때**

1. itdam-android에서 `./gradlew :sharedLogic:assembleSharedLogicReleaseXCFramework` 실행
2. `sharedLogic/build/XCFrameworks/release/SharedLogic.xcframework`를 `Packages/SharedLogic/local/`에 복사
3. `Package.swift`의 `useLocal`을 `true`로 변경 (커밋하지 않음)

---
## 📌 브랜치 전략

| 브랜치 | 용도 | 병합 대상 |
|--------|------|------|
| `main` | 앱스토어 출시용 | - |
| `release` | 출시 준비 | `main`, `develop` |
| `hotfix` | 배포 버전 버그 수정 | `main`, `develop` |
| `develop` | 개발 완료 | `release` |
| `feature` | 기능 개발 | `develop` |
| `fix` | 버그 수정 | `develop` |
| `refactor` | 코드 리팩토링 | `develop` |
| `chore` | 빌드, 패키지 등 기타 작업 | `develop` |

## 📌 커밋 컨벤션

| 태그 | 설명 |
|------|------|
| `feat` | 새로운 기능 추가 |
| `fix` | 버그 수정 |
| `chore` | 빌드, 패키지 등 기타 작업 |
| `refactor` | 코드 리팩토링 |
| `docs` | 문서 수정 |
| `test` | 테스트 코드 작성·수정|
