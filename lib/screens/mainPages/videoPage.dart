import 'package:chewie/chewie.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import '../../controller/UserController.dart';
import '../../theme/themes.dart';
import '../../utils/sharedWidgets.dart';
import '../../widget/backButtonAppBar.dart';
import '../../widget/navigationBar.dart';
import '../../widget/newWorkoutTag.dart';
import '../../widget/timeStampRecord.dart';
import '../../widget/videoContainer.dart';
import '../../widget/videoDescriptionTopic.dart';

class VideoPage extends StatefulWidget {
  VideoPage({this.index = 1, this.watched = false});

  final index;
  final bool watched;

  @override
  _VideoPageState createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  UserController userController = Get.find<UserController>();

  late VideoPlayerController _videoPlayerController1;
  late ChewieController _chewieController;

  late double width, height;
  late int bottomBarIndex;
  bool watched = false;
  bool loading = false;
  bool pointsAdded = false;

  @override
  void initState() {
    super.initState();
    this.bottomBarIndex = widget.index;
    watched = widget.watched;
    initializePlayer();
  }

  @override
  void dispose() {
    _videoPlayerController1.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  Future<void> initializePlayer() async {
    final videoLink = userController.watchingExercise.value.videoLink;

    if (videoLink != null && videoLink.isNotEmpty) {
      _videoPlayerController1 = VideoPlayerController.network(videoLink);
      await _videoPlayerController1.initialize();
    } else {
      debugPrint("No video link available");
      // Optionally show an error or fallback UI
    }

    await Future.wait([
      _videoPlayerController1.initialize(),
    ]);
    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController1,
      autoPlay: false,
      looping: false,
    );

    if (!watched) {
      await addPoints(watched);
      setState(() {
        pointsAdded = true;
      });
    } else {
      debugPrint("already added");
    }
    setState(() {});
  }

  Future addPoints(bool watched) async {
    try {
      await userController.updateLevel();
    } on FirebaseException catch (e) {
      debugPrint("Firebase error code :: " + e.code);
      if (e.code == 'network-request-failed') {
        Get.snackbar("Loading failed!", "Please check your network connection.",
            colorText: Colors.white,
            backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
      } else {
        Get.snackbar("Loading failed!", "${e.message}.",
            colorText: Colors.white,
            backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
      }
    } catch (e) {
      debugPrint("Error : " + e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    height = size.height;
    width = size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      appBar: BackButtonAppBar(
        onPressed: () {
          if (bottomBarIndex == 1 && pointsAdded) {
            Navigator.of(context).pushReplacement(createRoute(3));
          } else {
            Navigator.of(context).pushReplacement(createRoute(bottomBarIndex));
          }
        },
      ),
      body: SafeArea(
        child: Container(
          height: height,
          width: width,
          child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(30)),
              elevation: 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      physics: BouncingScrollPhysics(),
                      child: Container(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Padding(
                              padding: const EdgeInsets.only(left: 40),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Obx(() {
                                    return userController
                                                .watchingWorkout.value.newest &&
                                            !userController
                                                .watchingWorkout.value.watched
                                        ? Padding(
                                            padding: const EdgeInsets.only(
                                                top: 10, bottom: 10),
                                            child: NewWorkoutTag(),
                                          )
                                        : Container();
                                  }),
                                  Text(
                                    userController.watchingWorkout.value.workoutName ?? '',
                                    style: AppTheme.popUpMainTitle,
                                  ),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  Obx(() {
                                    return VideoContainer(
                                      width: width,
                                      isVideo: true,
                                        time: userController.watchingExercise.value.videoLength ?? '',
                                        videoLink: userController.watchingExercise.value.videoLink ?? '',
                                      imageLink: userController.watchingExercise.value.imageLink??'',
                                      loading: loading,
                                      onTap: () async {
                                        if (!loading) {
                                          setState(() {
                                            loading = true;
                                          });

                                          try {
                                            await userController.addBookMark();
                                          } on FirebaseException catch (e) {
                                            debugPrint(
                                                "Firebase error code :: " +
                                                    e.code);
                                            if (e.code ==
                                                'network-request-failed') {
                                              Get.snackbar(
                                                  "Failed to add bookmark!",
                                                  "Please check your network connection.",
                                                  colorText: Colors.white,
                                                  backgroundColor: AppTheme
                                                      .fitnessappTheme
                                                      .colorScheme.secondary);
                                            } else {
                                              Get.snackbar(
                                                  "Failed to add bookmark!",
                                                  "${e.message}.",
                                                  colorText: Colors.white,
                                                  backgroundColor: AppTheme
                                                      .fitnessappTheme
                                                      .colorScheme.secondary);
                                            }
                                          } catch (e) {
                                            debugPrint("Error code :: " + e.toString());
                                            Get.snackbar(
                                                "Failed to add bookmark!",
                                                "Try again later!",
                                                colorText: Colors.white,
                                                backgroundColor: AppTheme
                                                    .fitnessappTheme
                                                    .colorScheme.secondary);
                                          }
                                        }

                                        setState(() {
                                          loading = false;
                                        });
                                      },
                                      chewieController: _chewieController,
                                      bookmark: (userController.user.value.bookmarks ?? [])
                                          .contains(userController.watchingExercise.value.id ?? ''),
                                    );
                                  }),
                                  SizedBox(
                                    height: 14,
                                  ),
                                  VideoDescriptionTopic(
                                    icon: Icons.access_time,
                                    topic: 'Videoens program',
                                  ),
                                  SizedBox(
                                    height: 5,
                                  ),
                                  Container(
                                    width: width * 0.7,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 5),
                                      child: Column(
                                        children: (userController.watchingExercise.value.programList ?? [])
                                            .map((item) {
                                          final parts = item.split("-");
                                          return TimeStampRecord(
                                            time: parts.isNotEmpty ? parts[0] : '',
                                            description: parts.length > 1 ? parts[1] : '',
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: 14,
                                  ),
                                  VideoDescriptionTopic(
                                    icon: Icons.info_outline_rounded,
                                    topic: 'Videoens program',
                                  ),
                                  SizedBox(
                                    height: 5,
                                  ),
                                  Column(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 2, horizontal: 5),
                                        child: Row(
                                          children: [
                                            Text(
                                              'Videonr',
                                              style: AppTheme.black14BoldTS,
                                            ),
                                            SizedBox(
                                              width: 5,
                                            ),
                                            Text(
                                              userController.watchingExercise
                                                  .value.exerciseNumber
                                                  .toString(),
                                              style: AppTheme.black14NormalTS,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 2, horizontal: 5),
                                        child: Row(
                                          children: [
                                            Text(
                                              'Videodato',
                                              style: AppTheme.black14BoldTS,
                                            ),
                                            SizedBox(
                                              width: 5,
                                            ),
                                            Text(
                                              '4. Marts',
                                              style: AppTheme.black14NormalTS,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  AppNavigationBar(
                    bottomBarIndex: bottomBarIndex,
                    onTap: (index) {
                      setState(() {
                        bottomBarIndex = index;
                        Navigator.of(context)
                            .pushReplacement(createRoute(index));
                      });
                    },
                  ),
                ],
              )),
        ),
      ),
    );
  }
}
