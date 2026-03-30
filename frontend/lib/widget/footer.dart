import 'package:flutter/material.dart';

class Footer extends StatelessWidget {
  const Footer({super.key, required this.currentIndex});

  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      backgroundColor: Colors.white,
      currentIndex: currentIndex,
      fixedColor: Colors.lightBlueAccent,
      onTap: (index){
        if (index == 1){
          Navigator.pushNamed(context, '/profile');
        } else {
          Navigator.pushNamed(context, '/rooms');
        }
      },
      items: [
        BottomNavigationBarItem(icon: Icon(Icons.roofing), label: 'Комнаты'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Профиль'),
      ],
    );
  }
}
