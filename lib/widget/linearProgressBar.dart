
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

import '../theme/themes.dart';

class LinearProgressBar extends StatelessWidget {
  const LinearProgressBar({
    Key? key,
    required this.width,
    this.start = 0,
    this.end = 1,
    this.percentage = 0.0,
  }) : super(key: key);

  final double width;
  final double percentage;
  final int start;
  final int end;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              color: Color(0xFF0D7C59),
            ),
            child: Center(
              child: Icon(
                Icons.check_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(
            width: 13,
          ),
          Material(
            child: Text(start.toString(),
                style: AppTheme.linearProgressBarStartTS),
          ),
          SizedBox(
            width: 13,
          ),
          LinearPercentIndicator(
            width: width,
            animation: true,
            lineHeight: 15.0,
            animationDuration: 2000,
            percent: percentage,
            linearStrokeCap: LinearStrokeCap.roundAll,
            linearGradient: LinearGradient(
                colors: [Color(0xFF26896A), Color(0xFF67C6A8)],
                tileMode: TileMode.clamp),
            backgroundColor: Color(0xFFF0F0F0),
          ),
          SizedBox(
            width: 13,
          ),
          Material(
            child: Text(end.toString(), style: AppTheme.linearProgressBarEndTS),
          ),
        ],
      ),
    );
  }
}
