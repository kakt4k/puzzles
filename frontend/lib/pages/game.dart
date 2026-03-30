import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/widget/primary_button.dart';
import 'package:image/image.dart' as imglib;
import 'package:flutter/material.dart';
import 'package:web_socket_channel/io.dart';

class Game extends StatefulWidget {
  const Game({super.key, required this.id});

  final String id;

  @override
  State<Game> createState() => _GameState();
}

class _GameState extends State<Game> {
  List _boxesImages = [];
  int? _chooseBox = null;
  late int _time;
  late List _rightPuzzle;
  bool _ready = false;
  late Map _room;
  late IOWebSocketChannel channel;
  final _storage = FlutterSecureStorage();
  int _score = 0;
  late Timer _myTimer;
  bool _sent = false;

  Future<void> _init() async {
    String? token = await _storage.read(key: 'token');
    channel = IOWebSocketChannel.connect(
      Uri.parse(
        Platform.isAndroid
            ? 'ws://10.0.2.2:8000/ws/room/${widget.id}'
            : 'ws://localhost:8000/ws/room/${widget.id}',
      ),
      headers: {'token': token},
    );
    channel.stream.listen((message) {
      final response = jsonDecode(message);
      if (response['event'] == 'ready') {
        setState(() {
          _room = response['room'];
          _time = response['room']['time'];
          _ready = true;
        });
        _myTimer = Timer.periodic(Duration(seconds: 1), (_) {
          if (_time == 0) {
            channel.sink.add(jsonEncode({'score': _score, 'left_time': _time}));
            setState(() {
              _sent = true;
            });
            _myTimer.cancel();
          } else {
            setState(() {
              _time -= 1;
            });
          }
        });
      } else if (response['event'] == 'end') {
        late String text;
        if (response['score'] > _score) {
          text = 'Поражение';
        } else if (response['score'] == _score) {
          if (response['left_time'] > _score){
            text = 'Поражение';
          } else if (response['left_time'] < _score){
            text = 'Победа';
          } else {
            text = 'Ничья';
          }
        } else {
          text = 'Победа';
        }
        showDialog(
          context: context,
          builder: (context) =>
              AlertDialog(
                backgroundColor: Colors.white,
                content: IntrinsicHeight(
                  child: Column(
                    children: [
                      Text(text),
                      Text('ТЫ Противник'),
                      Text('Счёт: $_score ${response['score']}'),
                      Text('Оставшееся время: $_time ${response['left_time']}'),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/rooms');
                    },
                    child: Text('ок'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.lightBlueAccent
                    ),
                  ),
                ],
              ),
        );
      }
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _init();
  }

  @override
  Widget build(BuildContext context) {
    if (_boxesImages.isEmpty && _ready) {
      final width = MediaQuery
          .of(context)
          .size
          .width - 40;
      int sizeBox = (width / 3).floor();
      imglib.Image? image = imglib.decodeImage(base64Decode(_room['image']));
      image = imglib.copyResize(
        image!,
        width: width.toInt(),
        height: width.toInt(),
      );
      if (image != null) {
        int widthBox = (width / 3).floor();
        int heightBox = (width / 3).floor();
        int x = 0,
            y = 0;
        int n = 0;
        for (int i = 0; i < 3; ++i) {
          for (int j = 0; j < 3; ++j) {
            final boxImage = imglib.copyCrop(
              image,
              x: x,
              y: y,
              width: widthBox,
              height: heightBox,
            );
            _boxesImages.add(Image.memory(imglib.encodePng(boxImage)));
            x += widthBox;
            ++n;
          }
          x = 0;
          y += heightBox;
        }
      }
      _rightPuzzle = List.from(_boxesImages);
      _boxesImages.shuffle();
    }

    return _ready
        ? Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          children: [
            SizedBox(height: 20),
            Center(
              child: Text(
                'Таймер ${_time}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 24,
                ),
              ),
            ),
            SizedBox(height: 20),
            Container(
              width: double.infinity,
              // height: MediaQuery.of(context).size.width - 34,
              margin: EdgeInsets.symmetric(horizontal: 20),
              child: GridView.builder(
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: _boxesImages.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 2,
                  crossAxisSpacing: 2,
                ),
                itemBuilder: (context, i) {
                  return GestureDetector(
                    child: Stack(
                      children: [
                        _boxesImages[i],
                        Container(
                          width: double.infinity,
                          color: _chooseBox == i
                              ? Colors.blue.withAlpha(127)
                              : null,
                        ),
                      ],
                    ),
                    onTap: () {
                      if (_chooseBox == null) {
                        setState(() {
                          _chooseBox = i;
                        });
                      } else {
                        setState(() {
                          final t = _boxesImages[_chooseBox!];
                          _boxesImages[_chooseBox!] = _boxesImages[i];
                          _boxesImages[i] = t;
                          _chooseBox = null;
                        });
                      }
                    },
                  );
                },
              ),
            ),
            SizedBox(height: 20),
            Container(
              height: 60,
              margin: EdgeInsets.symmetric(horizontal: 20),
              child: PrimaryButton(
                text: 'Отправить',
                onPressed: _sent
                    ? null
                    : () {
                  _score = 0;
                  for (int i = 0; i < _rightPuzzle.length; ++i) {
                    if (_rightPuzzle[i] == _boxesImages[i]) {
                      _score += 1;
                    }
                  }
                  channel.sink.add(
                    jsonEncode({
                      'score': _score,
                      'left_time': _time,
                    }),
                  );
                  setState(() {
                    _sent = true;
                  });
                  _myTimer.cancel();
                },
              ),
            ),
          ],
        ),
      ),
    )
        : Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Ожидание другого игрока'),
            SizedBox(height: 20),
            CircularProgressIndicator(color: Colors.lightBlueAccent),
          ],
        ),
      ),
    );
  }
}
