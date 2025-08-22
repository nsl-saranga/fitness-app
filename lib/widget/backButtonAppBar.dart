import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class BackButtonAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BackButtonAppBar({
    Key? key,
    required this.onPressed,
    this.showDialog = false,
  }) : super(key: key);

  final VoidCallback? onPressed;
  final bool showDialog;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: true,
      backgroundColor:
      showDialog ? Colors.black.withOpacity(0.47) : Colors.white,
      shadowColor: Colors.transparent,
      automaticallyImplyLeading: false,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12), // adjust spacing
        child: !showDialog
            ? IconButton(
          iconSize: 20, // controls arrow size
          icon: Image.asset(
            "assets/images/back.png",
            fit: BoxFit.contain,
            width: 45, // explicitly set width
            height: 45, // explicitly set height

          ),
          onPressed: onPressed,
        )
            : Container(),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(60);
}
