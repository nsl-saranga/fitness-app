import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/themes.dart';

class WorkoutVideoBox extends StatelessWidget {
  const WorkoutVideoBox({
    Key? key,
    this.comming = false,
    this.newest = false,
    this.name = "",
    this.number = 0,
    this.image = "",
    this.bookmark = false,
    this.unlock,
  }) : super(key: key);

  final bool comming;
  final bool newest;
  final String name;
  final int number;
  final String image;
  final bool bookmark;
  final String? unlock;

  @override
  Widget build(BuildContext context) {
    double left = newest || bookmark ? 0 : 0;
    double bottom = bookmark ? 0 : 27;
    double right = bookmark ? 0 : 20;
    double? width = bookmark ? null : 223;

    return Padding(
      padding: EdgeInsets.only(top: 10, bottom: bottom, left: left, right: right),
      child: SizedBox(  // ← Ensures no unexpected expansion
        width: width,
        height: 283,   // ← Enforce exact parent height
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // VIDEO CONTAINER
            Container(
              width: width,
              height: 231,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                children: [
                  // Background Image
                  Container(
                    width: width,
                    height: 231,
                    decoration: BoxDecoration(
                      color: AppTheme.fitnessappTheme.colorScheme.secondary,
                      borderRadius: BorderRadius.circular(12),
                      image: DecorationImage(
                        image: NetworkImage(image),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  // "Nyeste workout" Tag
                  if (newest && comming)
                    Padding(
                      padding: const EdgeInsets.only(top: 13, left: 13),
                      child: Container(
                        width: 120,
                        height: 25,
                        decoration: BoxDecoration(
                          color: AppTheme.mainOrange.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Center(
                          child: Text(
                            "New workout",
                            style: AppTheme.orangeTagWhiteTS,
                          ),
                        ),
                      ),
                    ),

                  // Checkmark (Completed)
                  if (!comming || bookmark)
                    Padding(
                      padding: const EdgeInsets.only(top: 13, left: 13),
                      child: Container(
                        width: 25,
                        height: 25,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D7C59),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.check_rounded,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                  // Play Button
                  if (comming || bookmark)
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 13, bottom: 14),
                        child: Container(
                          width: 35,
                          height: 35,
                          decoration: BoxDecoration(
                            color: AppTheme.mainOrange,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 5),
                              child: SvgPicture.asset(
                                "assets/images/playButton.svg",
                                height: 20,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Lock Overlay
                  if (unlock != null && unlock != "true")
                    Container(
                      width: width,
                      height: 231,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),

                  // Lock Icon + Text
                  if (unlock != null && unlock != "true")
                    Align(
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.lock_rounded, size: 40, color: Colors.white),
                          const SizedBox(height: 8),
                          Text(unlock!, style: AppTheme.whiteLockTagTS),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // TEXT SECTION – HEIGHT REDUCED TO 42px TO FIT 283px TOTAL
            SizedBox(
              height: 42, // ← Was 47 → now 42 to fit 283px total
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly, // Better spacing
                children: [
                  Text(
                    name,
                    style: AppTheme.videoTopicBlackTS.copyWith(
                      height: 1.0, // Remove line spacing
                      fontSize: 15, // Slightly smaller if needed
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    bookmark ? 'Video $number' : 'Workout $number',
                    style: AppTheme.videoMiniTopicGrayTS.copyWith(
                      height: 1.0,
                      fontSize: 11, // Reduce if necessary
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}