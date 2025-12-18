import 'package:flutter/material.dart';

class textForm extends StatefulWidget {
  const textForm({
    Key? key,
    required this.controller,
    required this.text,
    required this.textInputType,
    required this.obscure,
  }) : super(key: key);

  final TextEditingController controller;
  final String text;
  final TextInputType textInputType;
  final bool obscure;

  @override
  _textFormState createState() => _textFormState();
}

class _textFormState extends State<textForm> {
  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: 15,
        right: 15,
      ),
      child: Container(
        height: 55,
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 7,
                  offset: const Offset(3, 6))
            ]),
        child: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: Row(
            children: [
              widget.text == 'Email'
                  ? const Icon(
                      Icons.email,
                      color: Colors.grey,
                    )
                  : const Icon(
                      Icons.password,
                      color: Colors.grey,
                    ),
              const SizedBox(width: 10),
              Expanded(
                child: Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    TextFormField(
                      controller: widget.controller,
                      keyboardType: widget.textInputType,
                      obscureText: widget.obscure && !_isPasswordVisible,
                      decoration: InputDecoration(
                        hintText: widget.text,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.all(0),
                        hintStyle: const TextStyle(
                          height: 1,
                        ),
                      ),
                    ),
                    if (widget.obscure)
                      IconButton(
                        icon: Icon(
                          _isPasswordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        color: Colors.grey,
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
