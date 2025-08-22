import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/themes.dart';

class PageViewTextRow extends StatelessWidget {
  const PageViewTextRow({
    Key? key,
    required this.text,
    required this.check,
  }) : super(key: key);

  final String text;
  final bool check;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
            color: Color(0xFFCFCFCF).withOpacity(0.4),
          ),
          child: Icon(
            check ? Icons.check : Icons.close,
            size: 12,
            color: Color(0xFF2E86DE),
          ),
        ),
        SizedBox(
          width: 9,
        ),
        Expanded(
          child: Text(
            text,
            style:AppTheme.desciption.copyWith(
              // The key change is here
              height: 1.7, // You can adjust this value as needed
            ),
          ),
        ),
      ],
    );
  }
}