import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/widget/footer.dart';
import 'package:provider/provider.dart';
import 'package:web_socket_channel/status.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final _storage = FlutterSecureStorage();
  late final Dio _dio;
  String username = '';

  Future<void> _init() async{
    String? token = await _storage.read(key: 'token');
    final response = await _dio.get('/api/auth/me', options: Options(
      headers: {
        'authorization': 'Bearer $token'
      }
    ));
    print(response.data);
    setState(() {
      username = response.data['username'];
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _dio = Provider.of<Dio>(context, listen: false);
    _init();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(child: Text(username, style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700
            ),)),
            Center(
              child: TextButton(
                onPressed: () async {
                  await _storage.delete(key: 'token');
                  Navigator.pushNamed(context, '/entrance');
                },
                child: Text('Выйти'),
                style: TextButton.styleFrom(
                  foregroundColor: Color.fromRGBO(223, 110, 129, 1),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Footer(currentIndex: 1,),
    );
  }
}
