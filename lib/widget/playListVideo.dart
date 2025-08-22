
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:new_test_gym/widget/videoContainer.dart';

import '../theme/themes.dart';
import 'miniContainer.dart';

class PlayListVideo extends StatelessWidget {
  const PlayListVideo({
    Key? key,
    required this.width,
    required this.exerciseNumber,
    required this.exerciseName,
    required this.muscleBuildingReps,
    required this.weightLossReps,
    required this.healthyLSReps,
    required this.onTap,
    required this.imageLink,
    this.watched = false,
  }) : super(key: key);

  final double width;
  final int exerciseNumber;
  final String exerciseName;
  final int muscleBuildingReps;
  final int weightLossReps;
  final int healthyLSReps;
  final VoidCallback onTap;

  final bool watched;

  final String imageLink;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: (width * 0.7) + 33,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                width: 25,
                height: 25,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50),
                  color: watched ? Colors.black : Colors.white,
                  border: Border.all(
                    color: Colors.black,
                  ),
                ),
                child: Center(
                  child: watched
                      ? Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: Colors.white,
                        )
                      : Container(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Text('Exercise $exerciseNumber',
                    style: AppTheme.videoTopicBlackTS),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 13),
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: Color(0xFF707070),
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 20, top: 10, bottom: 50),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      child: VideoContainer(
                        width: width,
                        isDialog: false,
                        imageLink: imageLink,
                       // Pass onTap as a parameter to VideoContainer
                      ),
                      onTap: onTap,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(exerciseName, style: AppTheme.videoTopicBlackTS),
                          Text('Exercise $exerciseNumber',
                              style: AppTheme.videoMiniTopicGrayTS),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        MiniContainer(
                          color: Color(0xFFD00000),
                          width: 50,
                          text: "$muscleBuildingReps Reps",
                        ),
                        MiniContainer(
                          color: Color(0xFF1F487E),
                          width: 50,
                          text: "$weightLossReps Reps",
                        ),
                        MiniContainer(
                          color: Color(0xFF4CB944),
                          width: 50,
                          text: "$healthyLSReps Reps",
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
