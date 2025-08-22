// import 'package:fitness_app/theme/themes.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/themes.dart';

class NextButton extends StatelessWidget {
  const NextButton({
    Key? key,
    required this.onTap,
    this.finalDialog = false,
    this.back = false,
    this.up = false,
  }) : super(key: key);

  final VoidCallback onTap; // Correct type
  final bool finalDialog;
  final bool back;
  final bool up;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 35,
        height: 35,
        decoration: BoxDecoration(
          color: finalDialog
              ? AppTheme.mainOrange
              : Colors.black.withOpacity(0.04),
          borderRadius: BorderRadius.circular(20),
          boxShadow: <BoxShadow>[
            finalDialog
                ? BoxShadow(
              color: AppTheme.mainOrange.withOpacity(0.5),
              blurRadius: 10,
            )
                : BoxShadow(
              color: AppTheme.mainOrange.withOpacity(0.0),
              blurRadius: 0,
            ),
          ],
        ),
        child: Icon(
          !back
              ? !up
              ? Icons.arrow_forward_rounded
              : Icons.arrow_upward_rounded
              : Icons.arrow_back_rounded,
          color: finalDialog ? Colors.white : Colors.black,
          size: 23,
        ),
      ),
    );
  }
}
