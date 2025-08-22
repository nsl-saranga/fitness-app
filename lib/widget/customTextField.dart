
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/themes.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    Key? key,
    required this.height,
    required this.width,
    required this.controller,
    this.obscureText = false,
    this.error = false,
    this.errorText,
    this.suffix,
    required this.labelText,
  }) : super(key: key);

  final double height;
  final double width;
  final TextEditingController controller;
  final bool obscureText;
  final bool error;
  final String? errorText;
  final Widget? suffix;
  final String labelText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 20),
      child: Container(
        width: width * 0.8,
        height: 45,
        child: TextField(
          style: AppTheme.textFieldTS,
          controller: controller,
          obscureText: obscureText,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            labelText: labelText,
            labelStyle: AppTheme.textFieldLabel,
            errorText: error ? errorText : null,
            errorStyle: AppTheme.errorTextField,
            prefixIcon: Padding(
              padding: EdgeInsets.only(left: 1),
            ),
            prefixIconConstraints: BoxConstraints(
              minWidth: 20,
            ),
            suffixIcon: suffix,
          ),
        ),
      ),
    );
  }
}
