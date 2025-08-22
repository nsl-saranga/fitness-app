
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/themes.dart';

class VideoDescriptionTopic extends StatelessWidget {
  const VideoDescriptionTopic({
    Key? key,
    required this.topic,
    required this.icon,
  }) : super(key: key);

  final String topic;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              height: 25,
              width: 25,
              decoration: BoxDecoration(
                color: Color(0xFF2E86DE).withOpacity(0.1),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Icon(
                this.icon,
                color: Color(0xFF2E86DE),
                size: 22,
              ),
            ),
            SizedBox(
              width: 10,
            ),
            Text(this.topic, style: AppTheme.videoDescriptionTopicBlackTS),
          ],
        ),
      ],
    );
  }
}
