
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/themes.dart';

class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    Key? key,
    required this.bottomBarIndex,
    required this.onTap,
  }) : super(key: key);

  final int bottomBarIndex;
  final ValueChanged<int> onTap; // Correct type for BottomNavigationBar

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 30,
            offset: Offset(0, -30),
          ),
        ],
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        child: BottomNavigationBar(
          showUnselectedLabels: true,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          currentIndex: bottomBarIndex,
          onTap: onTap,
          items: [
            BottomNavigationBarItem(
              icon: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.home_outlined,
                      color: bottomBarIndex == 0
                          ? Colors.black
                          : Colors.black.withOpacity(0.3),
                      size: 30,
                    ),
                    if (bottomBarIndex == 0)
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: AppTheme.mainOrange.withOpacity(0.5),
                              blurRadius: 10,
                            ),
                          ],
                          borderRadius: BorderRadius.circular(50),
                          color: AppTheme.mainOrange,
                        ),
                      ),
                  ],
                ),
              ),
              label: '', // replaced 'title'
              backgroundColor: Colors.white,
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: AppTheme.mainOrange.withOpacity(0.5),
                        blurRadius: 10,
                      ),
                    ],
                    borderRadius: BorderRadius.circular(50),
                    color: AppTheme.mainOrange,
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 5),
                      child: SvgPicture.asset(
                        "assets/images/playButton.svg",
                        height: 20,
                      ),
                    ),
                  ),
                ),
              ),
              label: '', // replaced 'title'
              backgroundColor: Colors.white,
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.bookmark_outline,
                      color: bottomBarIndex == 2
                          ? Colors.black
                          : Colors.black.withOpacity(0.3),
                      size: 30,
                    ),
                    if (bottomBarIndex == 2)
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: AppTheme.mainOrange.withOpacity(0.5),
                              blurRadius: 10,
                            ),
                          ],
                          borderRadius: BorderRadius.circular(50),
                          color: AppTheme.mainOrange,
                        ),
                      ),
                  ],
                ),
              ),
              label: '', // replaced 'title'
              backgroundColor: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
