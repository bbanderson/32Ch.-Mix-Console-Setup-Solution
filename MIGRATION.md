# 32Ch Mix Console — Flutter 3 마이그레이션 리포트

> **Who**: bbanderson (hyunhong-byun) + Claude Code
> **When**: 2026-04-18 세션
> **Where**: `/Users/hyunhongbyun/source/32Ch.-Mix-Console-Setup-Solution`
> **Branch**: `refactor/flutter3-migration` (master 대비 2 commits)
> **Why**: 멘토십 리포트(`~/source/career-mentorship-2026.md`) §2 "32Ch Mix Console → Flutter Clean Architecture 리팩토링 실습" 실행. 2020년 스토어 배포 이후 방치된 Dart 2.1/Firebase 0.15 코드를 현업 수준 베이스라인으로 복구하고, 이력서에 "2020년 앱 → 2026년 Clean Architecture 리팩토링"이라는 네러티브를 확보하는 것이 최종 목적.
> **How**: 4-step 계획 중 Step 0(베이스라인) + Step 1(AuthPage → Riverpod) 완료.

---

## 📊 결과 한눈에

| 지표 | Before (master) | After (refactor/flutter3-migration) |
|---|---|---|
| Dart SDK | `>=2.1.0 <3.0.0` | `>=3.5.0 <4.0.0` |
| Firebase | `firebase_auth: 0.15.4` / `cloud_firestore: 0.13.4` / `firebase_core: 0.4.4` | `^5.3.1` / `^5.4.4` / `^3.6.0` |
| Null safety | ❌ | ✅ |
| State mgmt (Auth) | raw `setState` 폭탄 | `AsyncNotifier` + `ConsumerStatefulWidget` |
| `dart analyze` 에러 | 빌드 불가 (SDK 자체가 없음) | **0 errors**, 112 info (deprecated textScaleFactor 등, Step 3에서 정리) |
| 줄 수 | 5466 Dart + 0 test | 5540 Dart + 0 test (실습 3에서 test 추가 예정) |
| 파일 구조 | `lib/{screens, models}/` flat | `lib/{features/auth/{controller, auth_page.dart}, screens, models, _legacy_widgets.dart}/` |

---

## 🎯 범위와 전략

멘토십 리포트 §2는 실습을 3단계로 쪼개놓음:
1. **Exercise 1** (1일): AuthPage → Riverpod
2. **Exercise 2** (2일): Repository 추출 + Freezed
3. **Exercise 3** (2일): ModifyChannelScreen 분해 + GoRouter

리포트에는 명시돼 있지 않지만 **선행 작업 Step 0 "베이스라인 복구"**가 필요했음. 이유:
- Dart 2.1 SDK는 이제 로컬에 설치도 안 됨 (macOS 기준 Dart 3.11.4가 현재 stable)
- Firebase 0.15는 Firebase SDK 버전 호환성이 끊긴 지 오래
- `RaisedButton`, `FlatButton`, `AuthResult`, `Firestore.instance` 등 대량의 API가 삭제됨

전략:
- **Step 0** = "모든 Dart 코드가 현재 SDK로 컴파일 되고 `dart analyze` 에러 0이 되도록 만든다" (plus iOS 프로젝트 자동 마이그, Android 일부)
- **Step 1** = 리포트 Exercise 1 정확히 실행
- **Step 3 preview**: `_legacy_widgets.dart` compat shim을 의도적으로 도입해서 `RaisedButton` ~350개 호출을 한 번에 치환 없이 컴파일만 되게 함 → Step 3에서 제대로 분해될 것

---

# Step 0 — 베이스라인 마이그레이션

## 0.1 pubspec.yaml

### Who/What/Why

| 6하 | 내용 |
|---|---|
| What | SDK 제약, 의존성, `dependency_overrides` 전면 교체 |
| Why | Dart 2.1 SDK 지원 중단, Firebase 구버전 pub.dev에서 resolve 불가, `intro_views_flutter` 개발 중단 (마지막 업데이트 2020), `flutter_riverpod` 추가로 Step 1 대비 |
| Where | `pubspec.yaml` |
| How | 전체 재작성 (diff 비율 > 80%). `publish_to: 'none'` 추가해 실수로 pub.dev 푸시되는 것 방지 |

### Before

```yaml
environment:
  sdk: ">=2.1.0 <3.0.0"

dependencies:
  flutter:
    sdk: flutter
  firebase_auth: 0.15.4
  cloud_firestore: 0.13.4
  auto_size_text: ^2.1.0
  intro_views_flutter: ^2.6.0
  shared_preferences: 0.5.6+2
  font_awesome_flutter: ^8.2.0

dependency_overrides:
  firebase_core: 0.4.4
  cupertino_icons: ^0.1.3
```

### After

```yaml
environment:
  sdk: ">=3.5.0 <4.0.0"
  flutter: ">=3.24.0"

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8

  # Firebase
  firebase_core: ^3.6.0
  firebase_auth: ^5.3.1
  cloud_firestore: ^5.4.4

  # State management (Step 1)
  flutter_riverpod: ^2.6.1

  # Utilities
  shared_preferences: ^2.3.2
  auto_size_text: ^3.0.0
  font_awesome_flutter: ^10.8.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
```

### 제거된 패키지

- `intro_views_flutter` (마지막 릴리즈 2020, null-safety 없음). 이 패키지를 쓰던 `lib/screens/intro.dart`는 삭제 (main.dart에서 인스턴스화 되지 않고 있었음 — dead code였다).

---

## 0.2 lib/main.dart

### Who/What/Why

| 6하 | 내용 |
|---|---|
| What | (1) `Firebase.initializeApp` 호출 추가, (2) `WillPopScope` → `PopScope`, (3) `primaryColorBrightness` 제거, (4) `const` 생성자, (5) `ProviderScope` 감싸기 |
| Why | (1) Firebase v5부터는 명시적 초기화 필수 (v0.4는 auto-init), (2) `WillPopScope` deprecated, (3) `primaryColorBrightness`가 Flutter 3.7에서 삭제됨, (5) Step 1에서 `flutter_riverpod` 사용할 것이므로 |
| Where | `lib/main.dart:1-25` |
| How | 파일 전체 재작성 |

### Before

```dart
import 'package:flutter/material.dart';
import 'package:solution_4_setting/screens/channel.dart';
import 'package:solution_4_setting/screens/intro.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: MaterialApp(
        title: '32nd',
        theme: ThemeData(
            primarySwatch: Colors.amber,
            primaryColor: Colors.amber,
            primaryColorBrightness: Brightness.light,  // ← 3.7에서 삭제
            fontFamily: 'qn'
        ),
        debugShowCheckedModeBanner: false,
        home: Channel(),
      ),
    );
  }
}
```

### After

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solution_4_setting/screens/channel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: MaterialApp(
        title: '32nd',
        theme: ThemeData(
          primarySwatch: Colors.amber,
          primaryColor: Colors.amber,
          fontFamily: 'qn',
          useMaterial3: false,  // 기존 Material 2 스타일 보존 (Step 3에서 M3 고려)
        ),
        debugShowCheckedModeBanner: false,
        home: Channel(),
      ),
    );
  }
}
```

### 주요 차이점 해설

| 변경 | 이유 |
|---|---|
| `void main()` → `Future<void> main() async` + `await Firebase.initializeApp()` | v5 FlutterFire는 plugin side에서 자동 초기화 안 해줌. `google-services.json` / `GoogleService-Info.plist` 가 있어도 `initializeApp()` 호출은 명시적으로 해야 함 |
| `WidgetsFlutterBinding.ensureInitialized()` | `runApp` 전에 플랫폼 채널 쓰려면 필요 (Firebase.initializeApp가 플랫폼 채널 호출) |
| `ProviderScope(child: MyApp())` | flutter_riverpod 사용 전제 조건 |
| `WillPopScope(onWillPop: () async => false)` → `PopScope(canPop: false)` | Flutter 3.12에서 `WillPopScope` deprecated, `PopScope`가 `PredictiveBackGesture` 대응이 됨 |
| `const MyApp({super.key})` | 생성자 super parameter syntax (Dart 2.17+) |

---

## 0.3 lib/models/crud.dart

### Who/What/Why

| 6하 | 내용 |
|---|---|
| What | Firestore API 전면 교체: `Firestore.instance` → `FirebaseFirestore.instance`, `.document(x)` → `.doc(x)`, `.updateData(data)` → `.update(data)`, `FirebaseAuth.instance.currentUser()` 메서드 호출 → `.currentUser` 프로퍼티 접근. 클래스 이름을 `crudMethods`(lower-camel, Dart 명명 규칙 위반) → `CrudMethods`로 교정하고 `typedef`으로 legacy 이름 호환 유지 |
| Why | (1) Cloud Firestore SDK v2에서 클래스 이름 `Firestore` → `FirebaseFirestore`로 변경, method 이름도 `document`→`doc`, `updateData`→`update`, `documents`→`docs`, `documentID`→`id`로 전면 개편됨. (2) `FirebaseAuth.instance.currentUser`는 v0.15까지 `Future<User>` 반환 메서드였으나 v3+ 이후 `User?` 동기 프로퍼티로 바뀜. (3) `crudMethods`는 Dart 린트 규칙 `camel_case_types` 위반 |
| Where | `lib/models/crud.dart` 전체 |
| How | 전체 재작성. sed로 대량 변경 전에 여기서 먼저 시그니처 확정 → 이후 channel/modifyChannel 수정 시 자동 호환되게 |

### Before

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class crudMethods{
  bool isLoggedIn() {
    if (FirebaseAuth.instance.currentUser() != null) {  // ← 메서드 호출
      return true;
    } else {
      return false;
    }
  }

  getData() async {
    return await Firestore.instance.document('E.G 1').snapshots();
    //            ^^^^^^^^^            ^^^^^^^^
  }

  updateData(selectedDoc, newValues) {
    Firestore.instance.collection('channels').document(selectedDoc).updateData(
        newValues).catchError((e) {
      print(e);
    });
  }
}

deleteData(docId) {
  Firestore.instance.collection('channels').document(docId)
      .delete()
      .catchError((e) {
    print(e);
  });
}
```

### After

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CrudMethods {
  bool isLoggedIn() => FirebaseAuth.instance.currentUser != null;
  //                                         ^^^^^^^^^^^ property

  Stream<DocumentSnapshot<Map<String, dynamic>>> getData() {
    return FirebaseFirestore.instance.doc('E.G 1').snapshots();
    //     ^^^^^^^^^^^^^^^^^          ^^^
  }

  Future<void> update(String selectedDoc, Map<String, Object?> newValues) {
    return FirebaseFirestore.instance
        .collection('channels')
        .doc(selectedDoc)
        .update(newValues);
  }
}

// 기존 호출 사이트들이 `crudMethods`, `new crudMethods()`로 많이 씀.
// 일시적 compat. Step 2에서 Repository 패턴으로 대체될 때 함께 제거.
// ignore: camel_case_types
typedef crudMethods = CrudMethods;

Future<void> deleteData(String docId) {
  return FirebaseFirestore.instance
      .collection('channels')
      .doc(docId)
      .delete();
}
```

### 설계 결정: `typedef crudMethods = CrudMethods`

channel.dart / modifyChannel.dart 에 `crudMethods crudObj = new crudMethods();` 호출이 2군데 있음. 두 곳만 `CrudMethods`로 이름 변경하면 typedef 필요 없지만:
- 처음 sed 돌릴 때 이름 안 바꾸고 API만 바꿔 → 나중에 `CrudMethods crudObj = CrudMethods();`로 수동 교체
- typedef은 Step 2 Repository 추출 시 `CrudMethods` 자체가 삭제될 때 함께 제거 예정

`.catchError` 없앤 이유: Firebase v5는 예외를 typed FirebaseException으로 throw 함. print로 삼키는 것은 안티패턴 → 호출자가 try/catch 하도록 위임.

---

## 0.4 lib/models/slide.dart

### Who/What/Why

| 6하 | 내용 |
|---|---|
| What | `@required` → `required` 키워드, `Slide().appTitle` 순환 참조 회피 |
| Why | (1) Dart null-safety에서 named 필수 파라미터는 `@required` annotation이 아니라 `required` 키워드로 표현. (2) 기존 `Slide(... description: Slide().appTitle + ...)` 는 `Slide()`를 인자 없이 호출해서 non-null 필드 초기화 실패 |
| Where | `lib/models/slide.dart` 전체 |
| How | private 생성자 `Slide._empty`를 만들어 appTitle 참조용으로만 사용 |

### Before

```dart
class Slide {
  final String appTitle = '채널표';
  final String imageUrl;
  final String title;
  final String description;

  Slide(
      {@required this.imageUrl,     // ← annotation
       @required this.title,
       @required this.description});
}

final slideList = [
  Slide(
    imageUrl: 'assets/slide/1.png',
    title: 'Hello',
    description: Slide().appTitle+'는 직관적 UI로 ...',
    //           ^^^^^^^ 인자 없이 생성 불가 (null-safe)
  ),
  ...
];
```

### After

```dart
class Slide {
  final String appTitle = '채널표';
  final String imageUrl;
  final String title;
  final String description;

  Slide({
    required this.imageUrl,     // ← keyword
    required this.title,
    required this.description,
  });

  Slide._empty()
      : imageUrl = '',
        title = '',
        description = '';
}

final _sampleTitle = Slide._empty().appTitle;

final slideList = [
  Slide(
    imageUrl: 'assets/slide/1.png',
    title: 'Hello',
    description: '$_sampleTitle 는 직관적 UI로 ...',
  ),
  ...
];
```

참고: `appTitle`이 final static 상수라면 instance 생성 자체가 무의미함. 사실상 `static const String appTitle = '채널표'`로 고치는 게 더 깔끔하지만 2020년 설계 의도 보존 차원에서 최소 수정.

---

## 0.5 lib/models/confirmLogOut.dart

### Who/What/Why

| 6하 | 내용 |
|---|---|
| What | `FlatButton` → `TextButton`, `StatefulWidget` 유지하면서 `const` 생성자 추가, navigator pop 인자 제거, unused variables 제거 |
| Why | `FlatButton`은 Flutter 2.0에서 deprecated, 3.0에서 제거. `Navigator.of(context).pop(context)`는 pop의 result 인자에 context를 넣는 오류 사용 (원래는 `pop<T>([T? result])`, BuildContext를 result로 넘기면 unexpected) |
| Where | `lib/models/confirmLogOut.dart` 전체 |
| How | 전체 재작성, StatelessWidget으로 바꿀까 고민했지만 `defaultTextInput` 상태 필드 때문에 StatefulWidget 유지 |

### Before (요지)

```dart
class ConfirmLogOut extends StatefulWidget { ... }

class _ConfirmLogOutState extends State<ConfirmLogOut> {
  String message = '채널 수정을 마치고 로그아웃하시겠습니까?';
  bool defaultTextInput = true;  // ← 사용 안됨

  actions: <Widget>[
    FlatButton(
      child: Text('확인', style: TextStyle(color: Colors.redAccent),),
      onPressed: () async {
        print('pressed LogOut');
        Navigator.pop(context);
        Navigator.pop(context);
        await FirebaseAuth.instance.signOut();
      },
    ),
    FlatButton(
      child: Text('취소'),
      onPressed: (){
        Navigator.of(context).pop(context);  // ← pop(context) 오류
      },
    )
  ],
```

### After (요지)

```dart
class ConfirmLogOut extends StatefulWidget {
  const ConfirmLogOut({super.key});

  @override
  State<ConfirmLogOut> createState() => _ConfirmLogOutState();
}

class _ConfirmLogOutState extends State<ConfirmLogOut> {
  final String message = '채널 수정을 마치고 로그아웃하시겠습니까?';

  actions: [
    TextButton(
      onPressed: () async {
        Navigator.pop(context);
        Navigator.pop(context);
        await FirebaseAuth.instance.signOut();
      },
      child: const Text('확인', style: TextStyle(color: Colors.redAccent)),
    ),
    TextButton(
      onPressed: () => Navigator.of(context).pop(),
      child: const Text('취소'),
    ),
  ],
```

---

## 0.6 lib/models/forgetPw.dart

### Who/What/Why

| 6하 | 내용 |
|---|---|
| What | (1) `FlatButton` → `TextButton`, (2) null-safety (String? _error), (3) `catch (e) { e.message == '...' }` → `on FirebaseAuthException catch (e) { switch (e.code) }`, (4) `super.key`, (5) `GlobalKey<FormState> formKey` 명명 충돌 정리 |
| Why | v0.15 FirebaseAuth는 dynamic exception을 던지며 `message` 문자열로 분기 (fragile + 현지화 의존적). v5는 `FirebaseAuthException`을 typed로 던지고 code 상수(`'wrong-password'`, `'invalid-email'`, `'user-not-found'`, `'missing-email'` 등)로 식별 |
| Where | `lib/models/forgetPw.dart` 전체 |
| How | 기존 UI 구조 유지, `_showAlert` / `ShowAlert` 중복 함수 정리 |

### Before (에러 처리만)

```dart
try {
  await FirebaseAuth.instance
      .sendPasswordResetEmail(email: _resetPwController.text);
  setState(() { ... });
}
catch (e) {
  print(e);
  String ema;
  if (e.message ==
      'The password is invalid or the user does not have a password.') {
    ema = '비밀번호가 틀리네요!';
  } else if (e.message == 'The email address is badly formatted.') {
    ema = '이메일 주소 형식을 확인해 주세요!';
  } else if (e.message ==
      'There is no user record corresponding to this identifier. The user may have been deleted.') {
    ema = '관리자가 아닌 것 같아요!';
  } else if (e.message ==
      'An email address must be provided.') {
    ema = '이메일을 입력해 주세요!';
  }
  setState(() {
    _error = ema;
  });
}
```

### After

```dart
try {
  await FirebaseAuth.instance
      .sendPasswordResetEmail(email: _resetPwController.text);
  setState(() {
    defaultMessage = changedMessage;
    defaultIcon = changedIcon;
    defaultTextInput = false;
  });
} on FirebaseAuthException catch (e) {
  String? ema;
  switch (e.code) {
    case 'wrong-password':
      ema = '비밀번호가 틀리네요!';
      break;
    case 'invalid-email':
      ema = '이메일 주소 형식을 확인해 주세요!';
      break;
    case 'user-not-found':
      ema = '관리자가 아닌 것 같아요!';
      break;
    case 'missing-email':
      ema = '이메일을 입력해 주세요!';
      break;
    default:
      ema = e.message;
  }
  setState(() => _error = ema);
}
```

### 왜 code 기반이 더 나은가?

1. **언어 독립**: Firebase가 UI 메시지 문자열을 바꿔도 `e.code`는 안 바뀜
2. **컴파일 시 검증**: `FirebaseAuthException` 타입이 있으므로 IDE 자동완성 가능
3. **폴백**: `default`에서 `e.message`로 안전하게 처리 (unknown code)

---

## 0.7 lib/models/slide_widget.dart

### 변경 요점

| Before | After |
|---|---|
| `class SlideItem extends StatelessWidget { final int currentIndex; SlideItem(this.currentIndex); ...` | `class SlideItem extends StatelessWidget { final int currentIndex; const SlideItem(this.currentIndex, {super.key}); ...` |

const 생성자 추가(성능) + `super.key`(표준).

---

## 0.8 lib/screens/channelStatus.dart

### Before

```dart
class ChannelStatus extends StatefulWidget {
  @override
  _ChannelStatusState createState() => _ChannelStatusState();
}

class _ChannelStatusState extends State<ChannelStatus> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
        stream: Firestore.instance.collection('channels').snapshots(),
        builder: (context, snapshot){
          if (snapshot == null || !snapshot.hasData) {  // ← null 체크 무의미
            return Scaffold(...);
          }
          ...
```

### After

```dart
class ChannelStatus extends StatefulWidget {
  const ChannelStatus({super.key});

  @override
  State<ChannelStatus> createState() => _ChannelStatusState();
}

class _ChannelStatusState extends State<ChannelStatus> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('channels').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {  // snapshot 자체는 non-null
          return const Scaffold(...);
        }
        ...
```

### 개선점

- `StreamBuilder<QuerySnapshot<Map<String, dynamic>>>`로 **타입 파라미터 명시** → snapshot.data의 타입이 `Map<String, dynamic>`으로 좁혀져 linting 개선
- `snapshot == null` 체크 제거 — null-safety에서 `AsyncSnapshot` non-null이 보장되므로 dead code

---

## 0.9 lib/screens/help.dart

### Who/What/Why

| 6하 | 내용 |
|---|---|
| What | `BottomNavigationBarItem`의 `title: Text('...')` → `label: '...'` 3곳, 사용 안하는 `AutoSizeText` import + `_height` 변수 + `appName` static 필드 제거 |
| Why | Flutter 1.19에서 `BottomNavigationBarItem.title`이 deprecated되고 `label` (String)로 바뀜. 2.0에서 제거 |
| Where | `lib/screens/help.dart:1,30,419-421` |
| How | sed로는 값을 `Text('X')` → `'X'`로 벗기기 까다로워 Edit로 3군데 수동 처리 |

### 예시

```dart
// Before
BottomNavigationBarItem(icon: Icon(Icons.info_outline), title: Text('Hello')),

// After
BottomNavigationBarItem(icon: Icon(Icons.info_outline), label: 'Hello'),
```

---

## 0.10 lib/screens/helpForModCh.dart

### Who/What/Why

| 6하 | 내용 |
|---|---|
| What | `class HelpForModCh extends StatelessWidget` + `Text appName = Text(...)` (non-final field) 조합이 Flutter의 `@immutable` 규약 위반 → `static const Text appName`로 고치고 const 생성자 추가. 사용 안하는 import 제거. |
| Why | StatelessWidget은 `@immutable` 가정하고 prod 최적화 (const subtree rebuilds skip). 인스턴스 final이 아닌 필드는 빌드 캐시 무효화 가능성 |
| Where | `lib/screens/helpForModCh.dart:1-11` |
| How | |

### Before

```dart
class HelpForModCh extends StatelessWidget {
  Text appName = Text('채널표', style: TextStyle(fontWeight: FontWeight.bold));
  // warning - must_be_immutable

  @override
  Widget build(BuildContext context) { ... }
}
```

### After

```dart
class HelpForModCh extends StatelessWidget {
  const HelpForModCh({super.key});

  static const Text appName = Text(
    '채널표',
    style: TextStyle(fontWeight: FontWeight.bold),
  );

  @override
  Widget build(BuildContext context) { ... }
}
```

---

## 0.11 lib/screens/channel.dart (1786줄)

### Who/What/Why

| 6하 | 내용 |
|---|---|
| What | 7종류의 일괄 변경 + 필드 null-safety 변경 + ScaffoldMessenger 전환 |
| Why | Firestore v2 API, null-safety, ScaffoldState.showSnackBar deprecated |
| Where | `lib/screens/channel.dart:1-80` (imports + fields + _showSnackBar), plus 160+ 줄에 걸친 sed로 API 이름 변경 |
| How | sed 여러 패스 + targeted Edit로 fields/showSnackBar |

### 변경 1: imports

```dart
// Before
import 'package:auto_size_text/auto_size_text.dart';  // 사용 안 함
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:solution_4_setting/models/crud.dart';
import 'package:solution_4_setting/screens/auth.dart';     // Step 1에서 경로 변경
import 'package:solution_4_setting/screens/help.dart';
import 'package:solution_4_setting/screens/intro.dart';    // 사용 안 함, 파일 삭제

// After (Step 0)
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solution_4_setting/_legacy_widgets.dart';  // RaisedButton/FlatButton compat
import 'package:solution_4_setting/models/crud.dart';
import 'package:solution_4_setting/screens/auth.dart';     // Step 1에서 변경
import 'package:solution_4_setting/screens/help.dart';
```

### 변경 2: 필드 null-safety

```dart
// Before
class _ChannelState extends State<Channel> {
  crudMethods crudObj = new crudMethods();      // ← camelCase 위반
  QuerySnapshot loadedChannel;                   // ← non-null이지만 late init 아님

  int channelIndex = 0;
  List channels;                                  // ← null-safety 위반
  Color tabColor;
  Color unSelectedTabColor;
  bool isSelect;
  String input;
  String monitor;
  Color selectedChannelColor;
  Color unselectedChannelColor;
  String status;
  String currentChannel;
  int themeIndex = 0;
  Color themeColor;
  bool colorIndex = true;

  Color defaultTheme = Colors.amber[200];        // ← amber[200]은 Color? 반환
  Color defaultFontColor = Colors.black;
  ...

  @override
  void initState() {
    super.initState();
    ...
    channels = [singerList(), ...];              // initState에서 세팅
    tabColor = Colors.amber;
    unSelectedTabColor = Colors.grey[200];       // ← Color? → Color 대입 불가
    isSelect = false;
    input = '채널을 선택해주세요!';
    monitor = '채널을 선택해주세요!';
    selectedChannelColor = null;                 // ← non-null에 null 대입 불가
    status = '채널을 선택해주세요!';
    currentChannel = '';
    themeColor = Colors.amber[200];
  }
```

```dart
// After
class _ChannelState extends State<Channel> {
  CrudMethods crudObj = CrudMethods();           // camelCase 교정, new 제거
  QuerySnapshot? loadedChannel;                   // nullable

  int channelIndex = 0;
  late List channels;                             // late init (initState 보장)
  Color? tabColor;                                 // nullable
  Color? unSelectedTabColor;
  bool isSelect = false;                           // inline default
  String input = '채널을 선택해주세요!';            // inline default
  String monitor = '채널을 선택해주세요!';
  Color? selectedChannelColor;                     // null 대입 가능
  Color? unselectedChannelColor;
  String status = '채널을 선택해주세요!';
  String currentChannel = '';
  int themeIndex = 0;
  Color? themeColor;
  bool colorIndex = true;

  Color? defaultTheme = Colors.amber[200];         // Color?로 받음
  Color defaultFontColor = Colors.black;
  ...

  @override
  void initState() {
    super.initState();
    ...
    channels = [singerList(), ...];                // late 필드이므로 OK
    tabColor = Colors.amber;
    unSelectedTabColor = Colors.grey[200];
    selectedChannelColor = null;
    themeColor = Colors.amber[200];
  }
```

### 변경 3: ScaffoldState.showSnackBar → ScaffoldMessenger

```dart
// Before
GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

_showSnackBar() {
  final snackBar = SnackBar(
    content: Text('채널을 수정하려면 로그인이 필요합니다.', ...),
    action: SnackBarAction(
      label: '로그인하기',
      onPressed: () {
        Navigator.push(
            context, MaterialPageRoute(builder: (context) => AuthPage()));
      },
    ),
  );
  _scaffoldKey.currentState.showSnackBar(snackBar);
  //                                      ^^^^^^^^^^^ 1.19에서 deprecated
}
```

```dart
// After
final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

void _showSnackBar() {
  final snackBar = SnackBar(
    content: Text('채널을 수정하려면 로그인이 필요합니다.', ...),
    action: SnackBarAction(
      label: '로그인하기',
      onPressed: () {
        Navigator.push(
            context, MaterialPageRoute(builder: (context) => const AuthPage()));
      },
    ),
  );
  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}
```

**왜 ScaffoldMessenger인가?** Navigator 계층과 독립적으로 SnackBar를 관리하도록 분리된 singleton. 여러 Scaffold 사이를 이동해도 SnackBar가 이어짐.

### 변경 4: 일괄 sed 변경 (모든 Firestore API + 위젯 쉼)

```bash
sed -i '' \
  -e 's/Firestore\.instance/FirebaseFirestore.instance/g' \
  -e 's/\.documents/.docs/g' \
  -e 's/\.document(/.doc(/g' \
  -e 's/\.updateData(/.update(/g' \
  -e 's/resizeToAvoidBottomPadding: false,//g' \
  -e 's/brightness: Brightness\.light,//g' \
  -e 's/validator: (String value)/validator: (String? value)/g' \
  -e 's/\.currentState\.validate()/.currentState?.validate() ?? false/g' \
  -e 's/\.documentID/.id/g' \
  -e 's/snapshot\.data\.docs/snapshot.data!.docs/g' \
  lib/screens/channel.dart lib/screens/modifyChannel.dart
```

| sed 패턴 | 이유 |
|---|---|
| `Firestore.instance` → `FirebaseFirestore.instance` | 클래스 이름 개편 |
| `.documents` → `.docs` | QuerySnapshot 프로퍼티 이름 |
| `.document(` → `.doc(` | CollectionReference 메서드 이름 |
| `.updateData(` → `.update(` | DocumentReference 메서드 이름 |
| `resizeToAvoidBottomPadding: false,` → 삭제 | Scaffold의 해당 프로퍼티 deprecated, 새 `resizeToAvoidBottomInset`로 대체됨 (이미 양쪽 다 있어서 old만 제거) |
| `brightness: Brightness.light,` → 삭제 (AppBar) | AppBar.brightness deprecated, 이제 `systemOverlayStyle`로 제어 |
| `validator: (String value)` → `validator: (String? value)` | FormFieldValidator\<T\>의 nullable T signature |
| `.currentState.validate()` → `.currentState?.validate() ?? false` | GlobalKey.currentState가 nullable |
| `.documentID` → `.id` | QueryDocumentSnapshot 프로퍼티 이름 |
| `snapshot.data.docs` → `snapshot.data!.docs` | AsyncSnapshot.data가 nullable (hasData 체크 후 접근) |

### 변경 5: 다줄 패턴 perl 처리

sed는 줄 끝에서 멈추므로 `snapshot.data\n  .docs[N]` 같이 개행 포함 패턴은 perl로:

```bash
perl -i -0777 -pe 's/snapshot\.data\s*\n\s*\.docs/snapshot.data!.docs/g' \
  lib/screens/modifyChannel.dart
```

---

## 0.12 lib/screens/modifyChannel.dart (2156줄)

위의 channel.dart 변경사항 + 아래 추가:

### 변경 1: `static BuildContext get context => null;` 제거

```dart
// Before
class ModifyChannel extends StatefulWidget {
  ModifyChannel({this.email});

  final String email;

  static BuildContext get context => null;  // ← 항상 null 반환하는 bogus getter

  @override
  _ModifyChannelState createState() => _ModifyChannelState();
}
```

```dart
// After
class ModifyChannel extends StatefulWidget {
  const ModifyChannel({super.key, required this.email});

  final String email;

  @override
  State<ModifyChannel> createState() => _ModifyChannelState();
}
```

**왜 이게 존재했는지 추정**: 2020년 당시 `Auth._login` 안에서 `MaterialPageRoute(builder: (context) => ModifyChannel(email: ...))`를 만들다가 실수로 클래스에 static getter를 만들어놓고 방치한 것으로 추측. null-safety에서는 BuildContext 반환 타입이 non-null이라 컴파일 에러가 나서 드러남.

### 변경 2: 필드 null-safety

```dart
// Before
int _selectedIndex = 0;
IconData _icon;                          // uninitialized
String modifiedChannel;                   // uninitialized
crudMethods crudObj = new crudMethods(); // lowerCamel class, new keyword
String _error;                            // uninitialized

// After
int _selectedIndex = 0;
IconData? _icon;                          // nullable
String modifiedChannel = '';              // default
CrudMethods crudObj = CrudMethods();     // 교정
String? _error;                           // nullable
```

### 변경 3: Future\<bool\> 반환 타입 불일치

```dart
// Before
Future<bool> updateDialogName(BuildContext context, selectedDoc) async {
  return showDialog(            // showDialog<T>는 Future<T?> 반환
      context: context,
      ...
  );
}
```

`showDialog`가 `Future<T?>`를 반환하지만 선언이 `Future<bool>`이라 타입 불일치.

```dart
// After
Future<bool?> updateDialogName(BuildContext context, selectedDoc) async {
  return showDialog(...);
}
```

`Future<bool?>`로 바꿔서 T? 허용. (더 깔끔한 fix는 아예 `Future<void>` 선언하고 showDialog를 `await`만 하는 것이지만 최소 수정 원칙 유지.)

### 변경 4: validator null-safe

sed가 이미 `validator: (String value)` → `validator: (String? value)`로 바꿨지만, body의 `value.isEmpty`는 여전히 non-null 전제:

```dart
// Before (sed 이후)
validator: (String? value) {
  if (value.isEmpty) {       // ← value is String? but accessed as non-null
    return "이름을 입력해주세요!";
  }
  return null;
},
```

```bash
sed -i '' 's/if (value\.isEmpty)/if (value == null || value.isEmpty)/g' \
  lib/screens/modifyChannel.dart
```

```dart
// After
validator: (String? value) {
  if (value == null || value.isEmpty) {
    return "이름을 입력해주세요!";
  }
  return null;
},
```

### 변경 5: BottomNavigationBarItem.title (4곳)

```dart
// Before
BottomNavigationBarItem(
  icon: Image.asset('assets/icons/leader.png', width: 33, height: 33,
    color: Colors.grey[850],),
  title: Text('Singer'),  // ← deprecated
),
```

```dart
// After (perl로 정규식 치환)
BottomNavigationBarItem(
  icon: Image.asset('assets/icons/leader.png', width: 33, height: 33,
    color: Colors.grey[850],),
  label: 'Singer',  // String
),
```

```bash
perl -i -0777 -pe 's/color: Colors\.grey\[850\],\), title: Text\(([^)]+)\),/color: Colors.grey[850],), label: $1,/g' \
  lib/screens/modifyChannel.dart
```

### 변경 6: `print(result)` where result is void

`CrudMethods.update`가 `Future<void>` 반환하므로 `.then((result) { print(result); })`는 `use_of_void_result` 에러.

```dart
// Before
crudObj.update(selectedDoc, {
  'Out': this.modifiedChannel,
}).then((result) {
  print(result);
//  dialogTrigger(context);
}).catchError((e) {
  print(e);
});
```

```dart
// After
crudObj.update(selectedDoc, {
  'Out': this.modifiedChannel,
}).then((_) {
//  dialogTrigger(context);
}).catchError((e) {
  print(e);
});
```

---

## 0.13 lib/_legacy_widgets.dart (신규)

### Who/What/Why

| 6하 | 내용 |
|---|---|
| What | Flutter 3에서 제거된 `RaisedButton`, `FlatButton`을 동일 생성자 API로 쓸 수 있게 compat shim 제공 |
| Why | channel.dart + modifyChannel.dart 합쳐 약 350개의 `RaisedButton(color: X, shape: Y, splashColor: Z, child: W)` 호출이 있음. `ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: X, shape: Y, overlayColor: Z))`로 일일이 변환하면 엄청난 boilerplate. 멘토십 리포트 §2 Exercise 3에서 ModifyChannel을 Atomic 컴포넌트로 분해할 예정이라, 지금은 shim만 두고 Step 3에서 제대로 리팩토링. |
| Where | `lib/_legacy_widgets.dart` 신규 파일 |
| How | `StatelessWidget` 래퍼로 old API 그대로 받고 내부에서 `ElevatedButton.styleFrom(...)` 변환 |

### 전체 코드

```dart
// Compat shims for widgets removed in Flutter 3.x.
// Keeps Step 0 baseline migration mechanical; these usages get refactored
// away in Step 3 (ModifyChannel 분해 + GoRouter).

import 'package:flutter/material.dart';

class RaisedButton extends StatelessWidget {
  const RaisedButton({
    super.key,
    this.onPressed,
    this.color,
    this.shape,
    this.splashColor,
    this.textColor,
    this.padding,
    this.elevation,
    required this.child,
  });

  final VoidCallback? onPressed;
  final Color? color;
  final OutlinedBorder? shape;
  final Color? splashColor;
  final Color? textColor;
  final EdgeInsetsGeometry? padding;
  final double? elevation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor ?? Colors.black,
        shape: shape,
        padding: padding,
        elevation: elevation,
        overlayColor: splashColor,
      ),
      child: child,
    );
  }
}

class FlatButton extends StatelessWidget {
  const FlatButton({
    super.key,
    this.onPressed,
    this.color,
    this.textColor,
    this.shape,
    this.padding,
    required this.child,
  });

  final VoidCallback? onPressed;
  final Color? color;
  final Color? textColor;
  final OutlinedBorder? shape;
  final EdgeInsetsGeometry? padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor,
        shape: shape,
        padding: padding,
      ),
      child: child,
    );
  }
}
```

### 트레이드오프

**장점**: 350개 호출 사이트를 건들지 않고 컴파일 가능. diff가 깔끔.

**단점**: 클래스 이름이 Flutter 프레임워크 것과 같아 혼동 가능. 다른 파일에서 `import 'package:flutter/material.dart'`만 import 하면 이 shim 못 보고 빌드 에러. → `_legacy_widgets.dart`를 확실히 import 해야 함.

**언제 제거**: Step 3에서 ModifyChannel을 분해할 때 `ChannelButton`, `CategoryTab` 같은 전용 위젯으로 대체하면서 완전 삭제.

---

## 0.14 lib/screens/intro.dart (삭제)

### Why 삭제

1. `main.dart:3` 이 `import`하지만 `Intro()` 위젯을 생성하지도 연결하지도 않음 — **dead code**
2. 이 파일이 의존하던 `intro_views_flutter` 패키지가 개발 중단 + null-safety 미지원
3. `channel.dart:9`에도 import 있지만 사용 안 함 (제거)

### 삭제 방법

```bash
rm lib/screens/intro.dart
```

그리고 `channel.dart`의 해당 import 라인도 제거.

---

## 0.15 iOS 플랫폼 (Flutter가 자동 마이그)

`flutter build ios` 최초 실행 시 Flutter CLI가 자동으로 다음을 수행:

```
Upgrading project.pbxproj
Project base configurations detected, removing.
Upgrading contents.xcworkspacedata
Updating minimum iOS deployment target to 13.0.
Upgrading project.pbxproj
Upgrading AppFrameworkInfo.plist
Upgrading Podfile
Updating project for Xcode compatibility.
Upgrading Runner.xcscheme
Upgrading Info.plist
Removing script build phase dependency analysis.
Adding input path to Thin Binary build phase.
ios/Runner/AppDelegate.swift uses the deprecated @UIApplicationMain attribute, updating.
Upgrading Runner.xcscheme
Finished migration to UIScene lifecycle.
```

### 영향받은 파일 (git diff에 보임)

- `ios/Flutter/AppFrameworkInfo.plist` (bundle 정보)
- `ios/Podfile`
- `ios/Runner.xcodeproj/project.pbxproj` (Xcode 프로젝트)
- `ios/Runner.xcodeproj/project.xcworkspace/contents.xcworkspacedata`
- `ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme`
- `ios/Runner/AppDelegate.swift` (`@UIApplicationMain` → `@main`)
- `ios/Runner/Info.plist`

이는 Flutter CLI가 자동 처리한 것이라 수작업 없음. 사용자 검토 필요 항목: `Info.plist`에 추가된 UIScene lifecycle 관련 키.

---

## 0.16 Android 플랫폼 (부분 작업, 미완)

### 완료

| 변경 | 파일 | 이유 |
|---|---|---|
| `compileSdkVersion 28 → 34` | `android/app/build.gradle` | Firebase v5는 compileSdk 33+ 요구 |
| `ndkVersion "27.0.12077973"` 추가 | 상동 | AGP 8 + Flutter 3.24+ 요구 |
| `minSdkVersion 16 → 23` | 상동 | Firebase Auth v5 + google_services_plugin 요구 |
| `targetSdkVersion 28 → 34` | 상동 | Android 14 대응 |
| Delete `android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java` | 파일 | Flutter v1 embedding leftover — v2로 넘어간 지 오래 |

### **미완: Step 0b로 미룸**

| 미완 항목 | 현재 값 | 필요 값 | 이유 |
|---|---|---|---|
| Gradle wrapper | 5.6.2 | 8.7+ | AGP 8 호환 |
| Android Gradle Plugin | 3.5.0 | 8.3+ | Gradle 8, compileSdk 34 지원 |
| Kotlin | 1.3.50 | 1.9+ (or 2.0) | AGP 8, 최신 Android API |
| jcenter 제거 | 있음 | google() / mavenCentral() | jcenter 2022년 셧다운 |
| `apply plugin:` 구문 | 사용 중 | `plugins { }` DSL | 레거시 |
| google-services plugin | 4.3.3 | 4.4+ | 최신 Firebase BoM 호환 |

이 작업은 보통 `flutter create . --platforms=android --org=com.bbanpro .` 로 android/ 디렉토리를 재생성하고 `google-services.json`과 Firebase plugin 라인만 복구하는 식으로 하는 것이 빠름. 하지만 **작업 범위가 넓고 멘토십 리포트 exercise에 없는 보조작업**이라 별도 세션으로 미룸.

### 결과

현재 `flutter build apk --debug` 실행 시:
```
Build failed due to use of deleted Android v1 embedding.
```

⇒ 실기기 Android 빌드는 Step 0b 완료 후 가능. iOS는 Flutter 자동 마이그로 빌드 거의 되지만, Podfile 재생성 후 `pod install` 필요.

---

# Step 1 — AuthPage → Riverpod

> 멘토십 리포트 §2 Exercise 1 정확 실행.
> **목표 구조 (리포트 명시)**:
> ```
> Before: lib/screens/auth.dart (327줄, setState 폭탄)
> After:
>   lib/features/auth/controller/auth_provider.dart (AuthNotifier)
>   lib/features/auth/auth_page.dart (ConsumerStatefulWidget)
> ```

## 1.1 lib/features/auth/controller/auth_provider.dart (신규)

### 전체 코드

```dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Firebase Auth 인스턴스를 provider로 노출. 테스트에서 override 가능.
final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

/// 앱 전역에서 로그인 상태 스트림을 구독할 때 사용.
/// Step 3에서 GoRouter redirect에 연결할 예정.
final authStateChangesProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

/// 로그인/로그아웃/비밀번호 재설정을 담당하는 AsyncNotifier.
///
/// state = AsyncValue<User?>:
///   - AsyncData(null)        : 로그아웃 상태
///   - AsyncData(User)        : 로그인 완료
///   - AsyncLoading           : 로그인/로그아웃 진행 중
///   - AsyncError             : 직전 시도 실패
class AuthController extends AsyncNotifier<User?> {
  FirebaseAuth get _auth => ref.read(firebaseAuthProvider);

  @override
  Future<User?> build() async => _auth.currentUser;

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    });
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _auth.signOut();
      return null;
    });
  }

  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, User?>(AuthController.new);

/// FirebaseAuthException 코드를 한국어 메시지로 변환.
String firebaseAuthErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'wrong-password':
      case 'invalid-credential':
        return '비밀번호가 틀리네요!';
      case 'invalid-email':
        return '이메일 주소 형식을 확인해 주세요!';
      case 'user-not-found':
        return '관리자가 아닌 것 같아요!';
      case 'missing-email':
        return '이메일을 입력해 주세요!';
      default:
        return error.message ?? '로그인에 실패했습니다.';
    }
  }
  return '로그인에 실패했습니다.';
}
```

### 설계 결정 6가지

1. **`firebaseAuthProvider`를 따로 뽑은 이유**: 테스트에서 mock FirebaseAuth를 inject하려면 DI 지점이 필요. `ProviderContainer(overrides: [firebaseAuthProvider.overrideWith(...)])`로 가능. 만약 `AuthController` 내부에서 `FirebaseAuth.instance`를 직접 쓰면 테스트 불가.

2. **`authStateChangesProvider`**: 지금은 AuthPage가 안 쓰지만 Step 3에서 `GoRouter.redirect`가 이걸 watch해서 `/login` ↔ `/home` 분기를 자동 처리할 것.

3. **`AsyncNotifier<User?>` vs `StateNotifier<AuthState>`**: Riverpod 2.x부터 `AsyncNotifier`가 권장. `AsyncValue<T>`는 loading/data/error 3상태를 일급 표현. `StateNotifier`는 수동으로 sealed class 정의 필요.

4. **`AsyncValue.guard`**: `try { ... return AsyncData(x); } catch (e, st) { return AsyncError(e, st); }`의 sugar. 예외를 AsyncError로 안전하게 변환 + stackTrace도 보존.

5. **`build()`이 `_auth.currentUser` 반환**: 앱 cold start 시 Firebase가 persisted credential 있으면 자동 로그인 → `state = AsyncData(user)`. 없으면 `AsyncData(null)`.

6. **error mapper 분리**: Controller 책임은 auth 실행, UI 문자열 생성은 책임 분리. View(AuthPage)에서 `firebaseAuthErrorMessage(error)` 호출. 나중에 i18n 라이브러리 붙일 때 한 곳만 수정.

---

## 1.2 lib/features/auth/auth_page.dart (신규, Step 0 auth.dart 대체)

### 주요 차이점 표

| 관점 | Before (Step 0 auth.dart) | After (Step 1 auth_page.dart) |
|---|---|---|
| 베이스 클래스 | `StatefulWidget` / `State` | `ConsumerStatefulWidget` / `ConsumerState` |
| 로그인 실행 | 내부 `_login()` 메서드에서 `FirebaseAuth.instance.signIn...` 직접 호출 | `ref.read(authControllerProvider.notifier).signIn(...)` 위임 |
| 에러 상태 | `String? _error` 로컬, try/catch 안에서 setState | `ref.listen(authControllerProvider, ...)` 로 provider state 변화 수신, error만 로컬 `_dismissibleError`로 복사 (dismiss UI 유지용) |
| 로딩 상태 | 없음 (로그인 버튼에 스피너 X) | `ref.watch(authControllerProvider).isLoading` → 버튼에 `CircularProgressIndicator` 표시, 버튼 disable |
| 네비게이션 | `_login` 성공 후 `Navigator.push(...ModifyChannel)` 직접 | `ref.listen`의 `data` 콜백에서 `Navigator.pushReplacement` (뒤로가기로 login 복귀 방지) |
| dispose | 없음 | `_idController.dispose()`, `_passwordController.dispose()` |
| 에러 문자열 | try/catch의 `e.message` 분기 | `firebaseAuthErrorMessage(error)` 호출 (provider 파일에 캡슐화) |

### 핵심 코드 snippets

#### Before (Step 0, setState 기반 로그인)

```dart
class _AuthPageState extends State<AuthPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String? _error;

  Future<void> _login(BuildContext context) async {
    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _idController.text,
        password: _passwordController.text,
      );
      final user = credential.user;
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ModifyChannel(email: user?.email ?? ''),
        ),
      );
    } on FirebaseAuthException catch (e) {
      String? ema;
      switch (e.code) {
        case 'wrong-password':
        case 'invalid-credential':
          ema = '비밀번호가 틀리네요!';
          break;
        // ...
        default:
          ema = e.message;
      }
      setState(() => _error = ema);
    }
  }
  ...
}
```

문제:
- View에 business logic + 에러 매핑이 섞여 있음
- 로그인 중 loading 상태 표현 안 됨
- FirebaseAuth를 mock할 방법 없음 (SwiftUI의 `@EnvironmentObject` 같은 수단 없음)

#### After (Step 1, Riverpod)

```dart
class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // 사용자가 "닫기"로 dismiss 할 수 있게 provider 에러를 로컬로 복사.
  // ref.listen 에서 동기화, dismiss 버튼에서 null 로 되돌림.
  String? _dismissibleError;

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleAuthChange(
    AsyncValue<dynamic>? previous,
    AsyncValue<dynamic> next,
  ) {
    next.when(
      loading: () {},
      error: (error, _) {
        setState(() => _dismissibleError = firebaseAuthErrorMessage(error));
      },
      data: (user) {
        if (user == null) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => ModifyChannel(email: user.email ?? ''),
          ),
        );
      },
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref.read(authControllerProvider.notifier).signIn(
          email: _idController.text,
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authControllerProvider, _handleAuthChange);

    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;

    // ... UI (아래는 buttons만)
    ElevatedButton(
      onPressed: isLoading ? null : _submit,
      child: isLoading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text('Log In', ...),
    ),
  }
}
```

개선점 요약:
| 관점 | 개선 내용 |
|---|---|
| **분리** | View에서 FirebaseAuth 직접 호출 없음 |
| **테스트** | `authControllerProvider.overrideWith(() => FakeAuthController())` 한 줄로 mock 가능 |
| **loading UX** | 버튼 스피너 + disable로 중복 탭 방지 |
| **네비게이션** | `pushReplacement`로 로그인 후 back-stack에서 login 제거 |
| **리소스 leak** | `dispose()`에서 controller 정리 |
| **listen vs watch** | `listen`으로 side effect (navigation), `watch`로 build (button UI) 구분 |

---

## 1.3 lib/screens/channel.dart (import 경로)

### 변경

```dart
// Before
import 'package:solution_4_setting/screens/auth.dart';

// After
import 'package:solution_4_setting/features/auth/auth_page.dart';
```

`AuthPage` 클래스 이름은 그대로 유지 → 호출 사이트(`AuthPage()`) 변경 불필요.

---

## 1.4 lib/screens/auth.dart (삭제)

Step 1에서 `lib/features/auth/auth_page.dart`로 이동했으므로 삭제.

```bash
rm lib/screens/auth.dart
```

git 관점에서는 `R  lib/screens/auth.dart -> lib/features/auth/auth_page.dart` 로 rename + 대규모 수정으로 기록됨.

---

# 남은 작업

## A. Step 0b: Android 플랫폼 툴체인 (~1 세션)

멘토십 리포트 exercise 목록에 없는 보조 작업. Dart 영역은 끝났으니 핵심 학습 가치는 적지만, 실제 실기기 빌드를 위해 필요.

**할 일**:
1. `android/gradle/wrapper/gradle-wrapper.properties`: Gradle 5.6.2 → 8.7
2. `android/build.gradle`: AGP 3.5.0 → 8.3, Kotlin 1.3.50 → 1.9.24, google_services 4.3.3 → 4.4.2, jcenter 제거
3. `android/app/build.gradle`: `apply plugin:` → `plugins { }` DSL (선택적), namespace 선언 추가 (AGP 8 요구)
4. Android Studio 열어서 Gradle sync → 잔여 이슈 수정
5. `flutter build apk --debug` 성공 확인 → 실기기 설치 확인

**권장 방법**: `flutter create . --platforms=android --org=com.bbanpro .`로 android/ 디렉토리 전체 재생성 후:
- `google-services.json`을 `android/app/`에 복사 (master branch에서 가져옴)
- `android/app/build.gradle` 하단에 `apply plugin: 'com.google.gms.google-services'` 추가
- `android/build.gradle`의 buildscript/dependencies에 `classpath 'com.google.gms:google-services:4.4.2'` 추가

## B. Step 2: Repository 추출 + Freezed (~2 세션)

멘토십 리포트 §2 Exercise 2.

**목표 구조**:
```
lib/features/channel/
├── domain/
│   ├── entity/
│   │   └── channel.dart            # @freezed Channel entity
│   ├── repository/
│   │   └── channel_repository.dart # abstract interface
│   └── usecase/
│       ├── watch_channels.dart
│       └── update_channel_name.dart
└── data/
    └── repository/
        └── firestore_channel_repository_impl.dart  # Firestore 구현체
```

**준비 작업**:
1. `pubspec.yaml`에 추가:
   - `freezed_annotation: ^2.4.4`
   - `json_annotation: ^4.9.0`
   - dev: `build_runner: ^2.4.13`, `freezed: ^2.5.7`, `json_serializable: ^6.8.0`
2. `Channel` 모델 정의 (현재 Firestore는 `{name, In, Out}` 필드만 있는 것으로 추정 — 실제 구조 확인 필요)
3. `ChannelRepository` interface: `Stream<List<Channel>> watchAll()`, `Future<void> updateName(String id, String name)` 등
4. `FirestoreChannelRepository` 구현
5. Riverpod provider로 노출: `channelRepositoryProvider`, `channelsStreamProvider`

**효과**:
- channel.dart / modifyChannel.dart에서 `FirebaseFirestore.instance` 직접 호출 → repository interface 호출로 전환
- `_legacy_widgets.dart`의 `crudMethods` 의존 제거 단계 진입

## C. Step 3: ModifyChannel 분해 + GoRouter (~2 세션)

멘토십 리포트 §2 Exercise 3.

**목표**:
- 2156줄 God Widget을 Atomic 컴포넌트로 분해 (목표 ≤ 300줄/file):
  - `modify_channel_screen.dart` (레이아웃만)
  - `widgets/channel_list_item.dart`
  - `widgets/channel_edit_dialog.dart` (기존 `updateDialogName/In/Out` 3 메서드 통합)
  - `widgets/channel_category_tab.dart`
- `go_router: ^14.x` 도입, 선언형 라우팅:
  - `/` → `Channel`
  - `/auth` → `AuthPage`
  - `/modify` → `ModifyChannel`
  - `authStateChangesProvider` 로 redirect
- `_legacy_widgets.dart` 완전 제거 (모든 `RaisedButton`/`FlatButton` 사라짐)
- 이 단계 완료 시 **채널표 수정 화면 1개를 Clean Architecture로 완결** → 리포트에 언급된 "강력한 네러티브" 확보

## D. Nice-to-have (우선순위 낮음)

- `forgetPw.dart`를 `authControllerProvider.sendPasswordReset` 사용하도록 리팩토링
- `ConfirmLogOut`을 `CupertinoAlertDialog` 유지하되 `authControllerProvider.signOut` 호출
- 한글 네이밍 (`비만도`, `스톱워치`) 없음 확인 + 파일명을 snake_case로 (Dart 관례)
- Dart 테스트 추가: `auth_controller_test.dart` (mockito로 FirebaseAuth mock)

---

# 통계

## 커밋

```
3fac7cf  Step 1: AuthPage → Riverpod (mentorship report §2 Exercise 1)
349ac22  Step 0: Baseline migration (Dart 3 + null safety + Firebase v5)
bd386a9  final commit  ← master tip
```

## 변경 규모

| 카테고리 | 파일 수 | +줄 | -줄 |
|---|---|---|---|
| Step 0 | 25 (iOS 자동 마이그 포함) | 1,445 | 1,541 |
| Step 1 | 3 (rename 포함) | 230 | 126 |
| **합계** | **28** | **1,675** | **1,667** |

## 분석 지표 변화

| 시점 | errors | warnings | infos | total |
|---|---|---|---|---|
| master (Dart 2.1 SDK 기준, 현재 분석 불가) | (N/A) | (N/A) | (N/A) | (N/A) |
| Step 0 직전 (pubspec 교체만 한 상태) | **174** | ~20 | ~10 | 204+ |
| Step 0 완료 직후 | **0** | 11 | 101 | 112 |
| Step 1 완료 직후 | **0** | 11 | 101 | 112 |

*Step 1은 Dart 분석 건수에 영향 없음 (auth.dart 전체가 신규 auth_page.dart로 교체됐고 둘 다 에러 없음).*

## 재현 스크립트

마이그레이션의 "mechanical" 부분을 재현하려면:

```bash
# master branch 에서 시작
git checkout master
git checkout -b refactor/flutter3-migration

# 1. pubspec 교체 (수동, 위 섹션 0.1 참조)
# 2. flutter pub get

# 3. 일괄 sed 변환
sed -i '' \
  -e 's/Firestore\.instance/FirebaseFirestore.instance/g' \
  -e 's/\.documents/.docs/g' \
  -e 's/\.document(/.doc(/g' \
  -e 's/\.updateData(/.update(/g' \
  -e 's/resizeToAvoidBottomPadding: false,//g' \
  -e 's/brightness: Brightness\.light,//g' \
  -e 's/validator: (String value)/validator: (String? value)/g' \
  -e 's/\.currentState\.validate()/.currentState?.validate() ?? false/g' \
  -e 's/\.documentID/.id/g' \
  -e 's/snapshot\.data\.docs/snapshot.data!.docs/g' \
  -e 's/if (value\.isEmpty)/if (value == null || value.isEmpty)/g' \
  lib/screens/channel.dart lib/screens/modifyChannel.dart

# 4. perl로 다줄 패턴
perl -i -0777 -pe 's/snapshot\.data\s*\n\s*\.docs/snapshot.data!.docs/g' lib/screens/modifyChannel.dart
perl -i -0777 -pe 's/color: Colors\.grey\[850\],\), title: Text\(([^)]+)\),/color: Colors.grey[850],), label: $1,/g' lib/screens/modifyChannel.dart

# 5. 나머지 수작업 (각 파일별 Before/After 섹션 참조)
# - main.dart
# - _legacy_widgets.dart 신규
# - crud.dart
# - auth.dart (Step 0 기준, Step 1에서 재이동)
# - channel.dart: 필드 nullability + ScaffoldMessenger
# - modifyChannel.dart: required email + static getter 제거 + 필드 nullability
# - models/* (slide, forgetPw, confirmLogOut, slide_widget)
# - screens/* (channelStatus, help, helpForModCh)
# - intro.dart 삭제

# 6. Step 1 (새 파일 생성)
mkdir -p lib/features/auth/controller
# auth_provider.dart + auth_page.dart 작성 (섹션 1.1, 1.2 참조)
rm lib/screens/auth.dart
# channel.dart의 import 경로 변경

# 7. 확인
dart analyze lib/  # 0 errors 목표
```

---

# 부록: 이 문서의 용도

- **next session 재개용**: 브랜치 체크아웃 → 이 문서 읽기 → "남은 작업" 섹션의 Step 0b 또는 Step 2부터 시작
- **이력서 / 포트폴리오용**: 프로젝트 README에 "2020년 Flutter 앱을 2026년 Clean Architecture로 리팩토링" 링크 걸 때 이 문서가 기술적 근거
- **블로그 글감**: 멘토십 리포트 §4의 블로그 글감 중 "Express → NestJS 마이그레이션 체크리스트"와 같은 포맷으로 Flutter 버전 쓸 때 원 소스

---

*문서 버전: v1.0 (2026-04-18)*
*작성자: bbanderson + Claude Code (Opus 4.7)*
*라이선스: 저장소 내부 문서*
