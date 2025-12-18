// ignore_for_file: sort_child_properties_last

import 'package:flutter/material.dart';

class button extends StatelessWidget {
  const button(
      {super.key,
      required this.buttonText,
      required this.onPressed,
      this.isLoading = false});
  final bool? isLoading;
  final String buttonText;
  final void Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: isLoading == true
          ? const CircularProgressIndicator()
          : Container(
              width: MediaQuery.of(context).size.width / 1.3,
              height: MediaQuery.of(context).size.height / 14,
              child: TextButton(
                  onPressed: onPressed,
                  child: Text(
                    buttonText,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 24),
                  )),
              decoration: BoxDecoration(
                  color: Colors.blue[900],
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        offset: const Offset(0, 6),
                        blurRadius: 7),
                  ]),
            ),
    );
    //
  }
}
