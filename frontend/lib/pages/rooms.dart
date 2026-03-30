import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/widget/footer.dart';
import 'package:frontend/widget/input.dart';
import 'package:provider/provider.dart';
import 'package:web_socket_channel/io.dart';

class Rooms extends StatefulWidget {
  const Rooms({super.key});

  @override
  State<Rooms> createState() => _RoomsState();
}

class _RoomsState extends State<Rooms> {
  late final IOWebSocketChannel channel;
  final _storage = FlutterSecureStorage();
  final _controller = TextEditingController();
  late final Dio _dio;

  List _rooms = [];

  Future<void> _init() async {
    final response = await _dio.get('/api/rooms');
    setState(() {
      _rooms = response.data;
    });
    print(_rooms);
    String? token = await _storage.read(key: 'token');
    channel = IOWebSocketChannel.connect(
      Uri.parse(
        Platform.isAndroid
            ? 'ws://10.0.2.2:8000/ws/room'
            : 'ws://localhost:8000/ws/room',
      ),
      headers: {'token': token},
    );
    channel.stream.listen((message) {
      final response = jsonDecode(message);
      print(response['event']);
      if (response['event'] == 'new_room') {
        setState(() {
          _rooms = response['rooms'];
        });
      } else if (response['event'] == 'you_create') {
        Navigator.pushNamed(
          context,
          '/game',
          arguments: {'id': response['id']},
        );
      }
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _dio = Provider.of(context, listen: false);
    _init();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: Footer(currentIndex: 0),
      body: SafeArea(
        child: Center(
          child: ListView.builder(
            itemCount: _rooms.length,
            itemBuilder: (context, i) {
              return GestureDetector(
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Text(_rooms[i]['name']),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black12, width: 1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        insetPadding: EdgeInsets.symmetric(horizontal: 20),
                        contentPadding: EdgeInsets.zero,
                        backgroundColor: Colors.white,
                        content: SizedBox(
                          width: double.infinity,
                          // height: MediaQuery.of(context).size.width - 40,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(
                              base64Decode(_rooms[i]['image']),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text('отмена'),
                            style: TextButton.styleFrom(
                              foregroundColor: Color.fromRGBO(223, 110, 129, 1),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              print('aaaaa');
                              Navigator.pushNamed(
                                context,
                                '/game',
                                arguments: {'id': _rooms[i]['id']},
                              );
                              // Navigator.pop(context);
                            },
                            child: Text('войти'),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.lightBlueAccent,
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          print('aaaaa');
          Navigator.pushNamed(
            context,
            '/create_room',
            arguments: {'channel': channel},
          );
        },
        backgroundColor: Colors.lightBlueAccent,
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
