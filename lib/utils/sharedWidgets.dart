
import 'package:flutter/material.dart';

import '../screens/mainPages/bookmarkPage.dart';
import '../screens/mainPages/homePage.dart';
import '../screens/mainPages/playListPage.dart';
import '../theme/themes.dart';
import '../widget/linearProgressBar.dart';
import '../widget/nextButton.dart';

Route pageRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return child;
    },
  );
}

Widget myText({
  required String text,
  Color color = Colors.black,       // default color
  FontWeight weight = FontWeight.normal,  // default weight
  double size = 14.0,               // default font size
  TextAlign align = TextAlign.start, // default alignment
}) {
  return Text(
    text,
    textAlign: align,
    style: AppTheme.customTS(color, weight, size),
  );
}


final List<Widget> pages = [
  HomePage(index: 0),
  PlayListPage(index: 1),
  BookmarkPage(index: 2),
  PlayListPage(
    index: 1,
    showPointsDialog: true,
  ),
];

Route createRoute(int index) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => pages[index],
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return child;
    },
  );
}

Future<Object?> dropDownDialogBox(
    BuildContext context,
    double width, {
      required int start,
      required int end,
      required double percentage,
    }) {
  return showGeneralDialog(
    barrierLabel: "Barrier",
    barrierDismissible: true,
    barrierColor: Colors.black.withOpacity(0.47),
    transitionDuration: const Duration(milliseconds: 500),
    context: context,
    pageBuilder: (_, __, ___) {
      return SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Container(
            height: 180,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 50,
                  offset: const Offset(0, 0),
                ),
              ],
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 36),
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      LinearProgressBar(
                        width: (width * 0.8 - 100),
                        start: start,
                        end: end,
                        percentage: percentage,
                      ),
                      const SizedBox(height: 21),
                      Material(
                        child: Text(
                          'You are missing ${end - (percentage * end).toInt()} Workouts to ',
                          style: AppTheme.dropDownNormalTS,
                        ),
                      ),
                      Material(
                        child: Text.rich(
                          TextSpan(
                            text: 'achieve',
                            style: AppTheme.dropDownNormalTS,
                            children: <InlineSpan>[
                              TextSpan(
                                text: ' Level $end.',
                                style: AppTheme.dropDownBoldTS,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 26),
                      NextButton(
                        up: true,
                        onTap: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, anim, __, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: Offset.zero,
        ).animate(anim),
        child: child,
      );
    },
  );
}
