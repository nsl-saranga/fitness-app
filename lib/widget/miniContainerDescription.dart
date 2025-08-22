
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/themes.dart';
import 'miniContainer.dart';

class MiniContainerDescription extends StatelessWidget {
  const MiniContainerDescription({
    Key? key,
    required this.color,
    required this.text,
    required this.textDescription,
  }) : super(key: key);

  final Color color;
  final String text;
  final String textDescription;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Container(
        height: 46,
        width: 175,
        decoration: BoxDecoration(
          color: Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              MiniContainer(
                color: color,
                width: 50,
                text: text,
              ),
              SizedBox(width: 20),
              Text(textDescription, style: AppTheme.miniContainerDescriptionTS),
            ],
          ),
        ),
      ),
    );
  }
}
