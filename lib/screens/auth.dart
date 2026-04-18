import 'package:auto_size_text/auto_size_text.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:solution_4_setting/models/forgetPw.dart';
import 'package:solution_4_setting/screens/modifyChannel.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String? _error;

  bool _isWide(BuildContext context) =>
      MediaQuery.of(context).size.width > 1000;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
        child: Stack(
          children: [
            Center(
              child: Stack(
                fit: StackFit.loose,
                children: [
                  Container(color: Colors.amber[200]),
                  Center(
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: SizedBox(
                        width: size.width * 0.8,
                        height: size.height * 0.8,
                        child: Column(
                          children: [
                            Container(
                              margin: EdgeInsets.only(top: size.height * 0.05),
                              height: _isWide(context)
                                  ? size.height * 0.07
                                  : size.height * 0.05,
                              child: Text(
                                '채널표 수정',
                                textAlign: TextAlign.center,
                                textScaler: TextScaler.linear(
                                  _isWide(context) ? 4 : 2,
                                ),
                              ),
                            ),
                            SingleChildScrollView(
                              scrollDirection: Axis.vertical,
                              child: Form(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [_inputForm(size)],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: size.width * 0.01,
                    right: size.width * 0.01,
                    top: 30,
                    child: _showAlert(),
                  ),
                  Positioned(
                    left: size.width * 0.01,
                    right: size.width * 0.01,
                    bottom: size.height * 0.165,
                    child: Column(
                      children: [
                        _loginButton(size),
                        SizedBox(height: size.height * 0.02),
                        _backButton(size),
                        SizedBox(height: size.height * 0.02),
                        SizedBox(
                          height: size.height * 0.03,
                          child: TextButton(
                            onPressed: () => _showForgetPwCupertinoDialog(context),
                            child: Text(
                              '비밀번호를 잊으셨나요?',
                              style: TextStyle(
                                fontSize: _isWide(context) ? 20 : 10,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputForm(Size size) {
    final wide = _isWide(context);
    return Form(
      key: _formKey,
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Card(
          elevation: 0,
          child: SizedBox(
            width: size.width * 0.65,
            height: size.height * 0.6,
            child: CupertinoScrollbar(
              child: Column(
                children: [
                  SizedBox(
                    width: size.width * 0.65,
                    child: Card(
                      elevation: 0,
                      child: Text(
                        '채널표 수정에 오신 것을 환영합니다!\n무분별한 수정으로 인한 혼란 방지 및 보안을 위해 부여받은 계정으로 로그인 해주시기 바랍니다.',
                        style: TextStyle(fontSize: wide ? 30 : 14),
                      ),
                    ),
                  ),
                  SizedBox(height: wide ? 50 : 0),
                  Container(
                    margin: const EdgeInsets.only(top: 10),
                    child: TextFormField(
                      style: TextStyle(fontSize: wide ? 30 : 14),
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        errorStyle: TextStyle(fontSize: wide ? 30 : 14),
                        labelStyle: TextStyle(fontSize: wide ? 30 : 14),
                        icon: const Icon(Icons.account_circle),
                        labelText: '이메일',
                        hintText: '관리자 전용 email',
                      ),
                      validator: (String? value) {
                        if (value == null || value.isEmpty) {
                          return '이메일을 입력해주세요!';
                        }
                        return null;
                      },
                      controller: _idController,
                    ),
                  ),
                  SizedBox(height: wide ? 50 : 0),
                  TextFormField(
                    style: TextStyle(fontSize: wide ? 30 : 14),
                    keyboardType: TextInputType.visiblePassword,
                    obscureText: true,
                    controller: _passwordController,
                    decoration: InputDecoration(
                      errorStyle: TextStyle(fontSize: wide ? 30 : 14),
                      labelStyle: TextStyle(fontSize: wide ? 30 : 14),
                      icon: const Icon(Icons.vpn_key),
                      labelText: '비밀번호',
                      hintText: '비밀번호를 입력해주세요!',
                    ),
                    validator: (String? value) {
                      if (value == null || value.isEmpty) {
                        return '비밀번호를 입력해주세요!';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _loginButton(Size size) {
    final wide = _isWide(context);
    return Container(
      margin: const EdgeInsets.only(top: 10),
      child: SizedBox(
        width: size.width * 0.65,
        height: size.height * 0.06,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber[200],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              _login(context);
            }
          },
          child: Text(
            'Log In',
            style: TextStyle(fontSize: wide ? 35 : 20, color: Colors.black),
          ),
        ),
      ),
    );
  }

  Widget _backButton(Size size) {
    final wide = _isWide(context);
    return SizedBox(
      width: size.width * 0.65,
      height: size.height * 0.06,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        onPressed: () => Navigator.pop(context),
        child: Text(
          '돌아가기',
          style: TextStyle(fontSize: wide ? 30 : 15, color: Colors.black),
        ),
      ),
    );
  }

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
        case 'invalid-email':
          ema = '이메일 주소 형식을 확인해 주세요!';
          break;
        case 'user-not-found':
          ema = '관리자가 아닌 것 같아요!';
          break;
        default:
          ema = e.message;
      }
      setState(() => _error = ema);
    }
  }

  Future<void> _showForgetPwCupertinoDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) => const ForgetPw(),
    );
  }

  Widget _showAlert() {
    final error = _error;
    if (error == null) return const SizedBox.shrink();
    final wide = _isWide(context);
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
              child: AutoSizeText(
                error,
                maxLines: 3,
                style: TextStyle(fontSize: wide ? 30 : 14),
              ),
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
