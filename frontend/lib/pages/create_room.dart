import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:frontend/widget/input.dart';
import 'package:frontend/widget/primary_button.dart';
import 'package:image_picker/image_picker.dart';
import 'package:web_socket_channel/io.dart';

class CreateRoom extends StatefulWidget {
  const CreateRoom({super.key, required this.channel});

  final IOWebSocketChannel channel;

  @override
  State<CreateRoom> createState() => _CreateRoomState();
}

class _CreateRoomState extends State<CreateRoom> {
  final _controllerName = TextEditingController();
  final _controllerTime = TextEditingController();
  final _picker = ImagePicker();
  bool _isCan = false;
  var _bytes;

  void _checkCan() {
    if (_controllerName.text.isNotEmpty &&
        _controllerTime.text.isNotEmpty &&
        _bytes != null) {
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
    _controllerName.addListener(() => _checkCan());
    _controllerTime.addListener(() => _checkCan());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  Container(
                    margin: EdgeInsets.only(left: 20, right: 20, bottom: 10),
                    child: Text(
                      'Создание комнаты',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 24,
                      ),
                    ),
                  ),
                  Container(
                    height: 60,
                    margin: EdgeInsets.symmetric(horizontal: 20),
                    child: Input(
                      controller: _controllerName,
                      hintText: 'Название',
                    ),
                  ),
                  SizedBox(height: 10),
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 20),
                    height: 60,
                    child: Input(
                      controller: _controllerTime,
                      hintText: 'Время',
                    ),
                  ),
                  SizedBox(height: 10),
                  GestureDetector(
                    child: Container(
                      width: double.infinity,
                      margin: EdgeInsets.symmetric(horizontal: 20),
                      height: MediaQuery.of(context).size.width - 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.black12,
                      ),
                      child: _bytes != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.memory(_bytes, fit: BoxFit.cover),
                            )
                          : Center(child: Icon(Icons.add, color: Colors.grey)),
                    ),
                    onTap: () async {
                      final XFile? file = await _picker.pickImage(
                        source: ImageSource.gallery,
                      );
                      if (file != null) {
                        _bytes = await file.readAsBytes();
                        setState(() {
                          _bytes;
                        });
                        _checkCan();
                      }
                    },
                  ),
                  SizedBox(height: 10),
                ],
              ),
            ),
            SizedBox(height: 20,),
            Container(
              height: 60,
              width: double.infinity,
              margin: EdgeInsets.symmetric(horizontal: 20),
              child: PrimaryButton(
                text: 'Создать',
                onPressed: _isCan ? (){
                  widget.channel.sink.add(jsonEncode({
                    'name': _controllerName.text,
                    'time': int.parse(_controllerTime.text),
                    'image': base64Encode(_bytes)
                  }));
                } : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
