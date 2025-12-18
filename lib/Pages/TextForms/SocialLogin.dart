import 'package:flutter/material.dart';

class socialLogin extends StatelessWidget {
  const socialLogin({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: MediaQuery.of(context).size.width * 0.6,
          alignment: Alignment.center,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  '__________',
                  style: TextStyle(color: Colors.grey[900]),
                ),
              ),
              Text(
                ' Or sign in with ',
                style: TextStyle(color: Colors.grey[900]),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  '__________',
                  style: TextStyle(color: Colors.grey[900]),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(
          height: 30,
        ),
        Row(
          children: [
            Expanded(
                child: Padding(
              padding: const EdgeInsets.only(left: 15, right: 15),
              child: Container(
                alignment: Alignment.center,
                child: Image(image: AssetImage("assets/google.png")),
                height: 55,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: Offset(3, 6))
                    ]),
              ),
            )),
            Expanded(
                child: Padding(
              padding: const EdgeInsets.only(left: 15, right: 15),
              child: Container(
                alignment: Alignment.center,
                child: Image(image: AssetImage("assets/facebook.png")),
                height: 55,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: Offset(3, 6))
                    ]),
              ),
            )),
            Expanded(
                child: Padding(
              padding: const EdgeInsets.only(left: 15, right: 15),
              child: Container(
                alignment: Alignment.center,
                child: Image(image: AssetImage("assets/twitterx.png")),
                height: 55,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: Offset(3, 6)),
                    ]),
              ),
            )),
          ],
        )
      ],
    );
  }
}
