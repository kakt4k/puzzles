import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/pages/create_room.dart';
import 'package:frontend/pages/entrance.dart';
import 'package:frontend/pages/game.dart';
import 'package:frontend/pages/profile.dart';
import 'package:frontend/pages/rooms.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dio = Dio(
    BaseOptions(
      baseUrl: Platform.isAndroid
          ? 'http://10.0.2.2:8000'
          : 'http://localhost:8000',
    ),
  );
  final _storage = FlutterSecureStorage();
  String? token = await _storage.read(key: 'token');
  runApp(
    Provider(
      create: (context) => dio,
      child: MaterialApp(
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/':
              if (token == null) {
                return PageRouteBuilder(
                  pageBuilder: (_, __, ___) => Entrance(),
                );
              } else {
                return PageRouteBuilder(pageBuilder: (_, __, ___) => Profile());
              }
            case '/profile':
              return PageRouteBuilder(pageBuilder: (_, __, ___) => Profile());
            case '/entrance':
              return PageRouteBuilder(pageBuilder: (_, __, ___) => Entrance());
            case '/rooms':
              return PageRouteBuilder(pageBuilder: (_, __, ___) => Rooms());
            case '/create_room':
              final args = settings.arguments as Map;
              return PageRouteBuilder(
                pageBuilder: (_, __, ___) =>
                    CreateRoom(channel: args['channel']),
              );
            case '/game':
              final args = settings.arguments as Map;
              return PageRouteBuilder(
                pageBuilder: (_, __, ___) =>
                    Game(id: args['id']),
              );
          }
        },
      ),
    ),
  );
}
