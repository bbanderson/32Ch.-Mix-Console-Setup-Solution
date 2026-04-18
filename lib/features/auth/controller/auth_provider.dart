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
/// 기존 auth.dart의 e.message 문자열 매칭을 code 기반으로 교체.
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
