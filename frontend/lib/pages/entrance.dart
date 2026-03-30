import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/alerts/alerts.dart';
import 'package:frontend/widget/input.dart';
import 'package:frontend/widget/input_password.dart';
import 'package:frontend/widget/primary_button.dart';
import 'package:provider/provider.dart';

class Entrance extends StatefulWidget {
  const Entrance({super.key});

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance> {
  final _controllerUsername = TextEditingController();
  final _controllerPassword = TextEditingController();
  final _storage = FlutterSecureStorage();
  bool _isCan = false;
  late final _dio;

  void _checkCan() {
    if (_controllerUsername.text.isNotEmpty &&
        _controllerPassword.text.isNotEmpty) {
      setState(() {
        _isCan = true;
      });
    } else {
      setState(() {
        _isCan = false;
      });
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _dio = Provider.of<Dio>(context, listen: false);
    _controllerPassword.addListener(() => _checkCan());
    _controllerUsername.addListener(() => _checkCan());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          children: [
            Container(
              margin: EdgeInsets.only(left: 20, top: 150, bottom: 10),
              child: Text(
                'Вход',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
            ),
            Container(
              height: 60,
              margin: EdgeInsets.symmetric(horizontal: 20),
              child: Input(
                controller: _controllerUsername,
                hintText: 'Username',
              ),
            ),
            SizedBox(height: 10),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 20),
              child: InputPassword(
                controller: _controllerPassword,
                hintText: 'Пароль',
              ),
            ),
            SizedBox(height: 12),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 20),
              height: 60,
              child: PrimaryButton(
                text: 'Войти',
                onPressed: _isCan
                    ? () async {
                        try {
                          final response = await _dio.post(
                            '/api/auth/entrance',
                            data: jsonEncode({
                              'username': _controllerUsername.text,
                              'password': _controllerPassword.text,
                            }),
                          );
                          String token = response.data['token'];
                          print(token);
                          await _storage.write(key: 'token', value: token);
                          Navigator.pushNamed(context, '/profile');
                        } on DioException catch (e) {
                          print(e.response?.data['detail']);
                          final textError = e.response?.data['detail'];
                          Alerts.showError(context, textError);
                        }
                      }
                    : null,
              ),
            ),
            SizedBox(height: 5),
            Center(
              child: TextButton(
                onPressed: () {},
                child: Text('Зарегистрироватсья'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.lightBlueAccent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
