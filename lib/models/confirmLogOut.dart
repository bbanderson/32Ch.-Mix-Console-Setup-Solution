import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ConfirmLogOut extends StatefulWidget {
  const ConfirmLogOut({super.key});

  @override
  State<ConfirmLogOut> createState() => _ConfirmLogOutState();
}

class _ConfirmLogOutState extends State<ConfirmLogOut> {
  final String message = '채널 수정을 마치고 로그아웃하시겠습니까?';

  @override
  Widget build(BuildContext context) {
    return CupertinoAlertDialog(
      title: const Text(
        '메인화면으로 나가기',
        style: TextStyle(fontFamily: 'qn', color: Colors.red),
      ),
      content: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message,
            textAlign: TextAlign.start,
            style: const TextStyle(fontFamily: 'qn'),
          ),
          const SizedBox(height: 5.0),
        ],
      ),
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
    );
  }
}
