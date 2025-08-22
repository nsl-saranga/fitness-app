
import 'package:flutter/cupertino.dart';

import '../theme/themes.dart';

class NewWorkoutTag extends StatelessWidget {
  const NewWorkoutTag({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 25,
      decoration: BoxDecoration(
        color: Color(0xFF2E86DE).withOpacity(0.09),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Center(
        child: Text("New workout", style: AppTheme.orangeTagTS),
      ),
    );
  }
}
