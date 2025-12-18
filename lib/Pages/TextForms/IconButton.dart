// ignore_for_file: sort_child_properties_last

import 'package:dailyduroodshareef/Pages/Home/recite_page.dart';
import 'package:dailyduroodshareef/Pages/Home/top_reciters.dart';
import 'package:flutter/material.dart';

class iconButton extends StatelessWidget {
  const iconButton({
    super.key,
    required this.buttonText,
  });

  final String buttonText;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration:
          BoxDecoration(borderRadius: BorderRadius.circular(20), boxShadow: [
        BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 7,
            offset: const Offset(3, 9)),
      ]),
      width: MediaQuery.of(context).size.width / 2.2,
      height: MediaQuery.of(context).size.height / 13,
      child: Material(
        color: const Color.fromARGB(255, 20, 108, 99),
        child: InkWell(
          splashColor: Colors.blue[900],
          onTap: () {
            if (buttonText == 'Recite') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const recitePage()),
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const topReciters()),
              );
            }
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              Text(
                buttonText,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20),
              ),
              Container(
                child: SizedBox(
                  height: 40,
                  child: buttonText == 'Recite'
                      ? Image.asset('assets/tasbih3.png')
                      : Image.asset('assets/top.png'),
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
