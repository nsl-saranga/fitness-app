import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/themes.dart';

class MainButton extends StatelessWidget {
  const MainButton({
    Key? key,
    required this.width,
    required this.height,
    required this.onPressed,
    required this.text,
    this.loading = false,
  }) : super(key: key);

  final double width;
  final double height;
  final VoidCallback onPressed; // updated type
  final String text;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width * 0.8,
      height: height * 0.06,
      decoration: BoxDecoration(
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppTheme.mainOrange.withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 10,
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: loading ? null : onPressed, // disabled when loading
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: loading
            ? SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            strokeWidth: 2,
          ),
        )
            : Text(
          text,
          style: AppTheme.mainButtonTS,
        ),
      ),
    );
  }
}
