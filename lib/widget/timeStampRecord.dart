
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/themes.dart';

class TimeStampRecord extends StatelessWidget {
  const TimeStampRecord({
    Key? key,
    required this.time,
    required this.description,
  }) : super(key: key);

  final String time;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Text(time, style: AppTheme.black14BoldTS),
              SizedBox(
                width: 5,
              ),
              Text(description, style: AppTheme.black14NormalTS),
            ],
          ),
        ),
      ],
    );
  }
}
