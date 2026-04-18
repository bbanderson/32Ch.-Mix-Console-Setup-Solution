import 'package:auto_size_text/auto_size_text.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ForgetPw extends StatefulWidget {
  const ForgetPw({super.key, this.formKey});

  final GlobalKey<FormState>? formKey;

  @override
  State<ForgetPw> createState() => _ForgetPwState();
}

class _ForgetPwState extends State<ForgetPw> {
  final TextEditingController _resetPwController = TextEditingController();

  String? _error;

  String defaultMessage =
      '비밀번호를 잊어버리셨다면, 등록된 이메일로 비밀번호 초기화 안내를 받으실 수 있습니다.\n이메일을 입력해주세요.';
  final String changedMessage = '이메일이 성공적으로 전송되었습니다!';

  bool defaultTextInput = true;

  late IconButton defaultIcon = IconButton(
    onPressed: null,
    icon: const Text(
      '비밀번호 초기화',
      style: TextStyle(
        color: Colors.red,
        fontFamily: 'qn',
        fontWeight: FontWeight.bold,
        fontSize: 18,
      ),
    ),
  );
  final IconButton changedIcon = const IconButton(
    onPressed: null,
    icon: Icon(Icons.check_circle, color: Colors.green),
  );

  bool _isWide(BuildContext context) =>
      MediaQuery.of(context).size.width > 1000;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final wide = _isWide(context);

    return SizedBox(
      width: size.width * 0.8,
      child: CupertinoAlertDialog(
        title: Material(color: Colors.transparent, child: defaultIcon),
        content: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  defaultMessage,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    fontFamily: 'qn',
                    fontSize: wide ? 20 : 14,
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: TextField(
                    style: TextStyle(fontSize: wide ? 20 : 14),
                    enabled: defaultTextInput,
                    keyboardType: TextInputType.emailAddress,
                    controller: _resetPwController,
                    decoration: const InputDecoration(hintText: '관리자 email'),
                  ),
                ),
                const SizedBox(height: 5.0),
              ],
            ),
            Positioned(
              left: size.width * 0.0001,
              right: size.width * 0.0001,
              bottom: size.height * 0.01,
              child: _showAlert(context),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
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
            },
            child: Text(
              '초기화',
              style: TextStyle(
                color: Colors.redAccent,
                fontSize: wide ? 20 : 14,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('닫기', style: TextStyle(fontSize: wide ? 20 : 14)),
          ),
        ],
      ),
    );
  }

  Widget _showAlert(BuildContext context) {
    final error = _error;
    if (error == null) return const SizedBox.shrink();
    return Card(
      color: Colors.redAccent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: Row(
          children: [
            const Padding(
              padding: EdgeInsets.only(right: 8.0),
              child: Icon(Icons.error_outline),
            ),
            Expanded(
              child: AutoSizeText(error, maxLines: 3),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => setState(() => _error = null),
            ),
          ],
        ),
      ),
    );
  }
}
