
import 'package:flutter/cupertino.dart';

import '../theme/themes.dart';

class MiniContainer extends StatelessWidget {
  const MiniContainer({
    Key? key,
    required this.width,
    required this.color,
    required this.text,
  }) : super(key: key);

  final double width;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Container(
        width: width,
        height: 18,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Container(
                  width: 3,
                  height: 3,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: color.withOpacity(0.4),
                        blurRadius: 2,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
              Text(text, style: AppTheme.miniContainerTS(color)),
            ],
          ),
        ),
      ),
    );
  }
}
