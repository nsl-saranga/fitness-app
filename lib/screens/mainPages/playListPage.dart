import 'dart:io';

import 'package:chewie/chewie.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import '../../controller/UserController.dart';
import '../../modals/exercise.dart';
import '../../theme/themes.dart';
import '../../utils/sharedWidgets.dart';
import '../../widget/linearProgressBar.dart';
import '../../widget/navigationBar.dart';
import '../../widget/nextButton.dart';
import '../../widget/playListVideo.dart';
import '../../widget/videoContainer.dart';
import 'videoPage.dart';
import '../../widget/backButtonAppBar.dart';

class PlayListPage extends StatefulWidget {
  PlayListPage({
    this.index = 1,
    this.showPointsDialog = false,
  });

  final index;
  final bool showPointsDialog;

  @override
  _PlayListPageState createState() => _PlayListPageState();
}

class _PlayListPageState extends State<PlayListPage> {
  var userController = Get.find<UserController>();

  late double width, height, statusBarHeight, appBarHeight;
  late int bottomBarIndex;

  late bool showDialog;
  bool showPointsDialog = false;

  bool loading = false;

  bool showVideo = false;
  bool videoLoading = false;

  // Changed from late to nullable - only initialize when needed
  VideoPlayerController? _videoPlayerController1;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    this.bottomBarIndex = widget.index;
    this.showDialog = widget.showPointsDialog;

    // Debug the workout data
    debugPrint("=== PlayListPage initState ===");
    debugPrint("Workout: ${userController.watchingWorkout.value}");
    debugPrint("Workout name: ${userController.watchingWorkout.value.workoutName}");
    debugPrint("Exercises: ${userController.watchingWorkout.value.exercises}");
  }
  @override
  void dispose() {
    // Safe disposal with better cleanup
    _chewieController?.dispose();
    _videoPlayerController1?.dispose();
    super.dispose();
  }

  void showDialogBox(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;

    showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.8), // Darker background for better video viewing
      transitionDuration: Duration(milliseconds: 300),
      context: context,
      pageBuilder: (_, __, ___) {
        return Align(
          alignment: Alignment.center,
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: width * 0.9,
              height: height * 0.7,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Video Container with proper sizing
                  Container(
                    width: width * 0.9,
                    height: height * 0.6,
                    child: Chewie(
                      controller: _chewieController!,
                    ),
                  ),
                  SizedBox(height: 20),
                  // Close button
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      // Pause video when dialog closes
                      _chewieController?.pause();
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.close,
                          color: Colors.black,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, anim, __, child) {
        return ScaleTransition(
          scale: Tween(begin: 0.7, end: 1.0).animate(
            CurvedAnimation(parent: anim, curve: Curves.easeOut),
          ),
          child: child,
        );
      },
    );
  }
  Future<bool> initializePlayer(bool watched) async {
    bool connectivity = false;
    try {
      debugPrint('🔄 Starting video initialization');

      final videoLink = userController.watchingExercise.value.videoLink ?? '';

      if (videoLink.isEmpty) {
        debugPrint('❌ Video link is empty');
        Get.snackbar("Error", "No video available for this exercise",
            colorText: Colors.white,
            backgroundColor: AppTheme.fitnessappTheme.colorScheme.error);
        return false;
      }

      debugPrint('📹 Initializing video: $videoLink');

      // Dispose previous controllers if they exist
      _videoPlayerController1?.dispose();
      _chewieController?.dispose();

      // Initialize new video controller
      _videoPlayerController1 = VideoPlayerController.network(videoLink);

      // Add error listener
      _videoPlayerController1!.addListener(() {
        if (_videoPlayerController1!.value.hasError) {
          debugPrint('❌ Video error: ${_videoPlayerController1!.value.errorDescription}');
        }
      });

      await _videoPlayerController1!.initialize().then((_) {
        debugPrint('✅ Video initialized successfully');

        _chewieController = ChewieController(
          videoPlayerController: _videoPlayerController1!,
          autoPlay: true, // Auto-play when ready
          looping: false,
          showControls: true,
          materialProgressColors: ChewieProgressColors(
            playedColor: Color(0xFF2E86DE),
            handleColor: Color(0xFF2E86DE),
            backgroundColor: Colors.grey,
            bufferedColor: Colors.grey.shade400,
          ),
          placeholder: Container(
            color: Colors.grey.shade900,
            child: Center(child: CircularProgressIndicator()),
          ),
          errorBuilder: (context, errorMessage) {
            return Center(
              child: Text(
                'Error loading video: $errorMessage',
                style: TextStyle(color: Colors.white),
              ),
            );
          },
        );

        // Add completion listener
        _chewieController!.addListener(() {
          if (_chewieController!.isFullScreen) return;
        });

        connectivity = true;

        if (!watched) {
          addPoints(watched).then((_) {
            setState(() {
              showDialog = true;
            });
          });
        } else {
          debugPrint("✅ Points already added for this exercise");
        }

        setState(() {}); // Update UI after successful initialization

      }).catchError((error) {
        debugPrint('❌ Video initialization failed: $error');
        Get.snackbar("Video Error", "Failed to load video",
            colorText: Colors.white,
            backgroundColor: AppTheme.fitnessappTheme.colorScheme.error);
        connectivity = false;
        setState(() {}); // Also call setState on error
      });

    } on SocketException catch (_) {
      debugPrint('❌ Network error occurred');
      Get.snackbar("Network Error", "Please check your internet connection",
          colorText: Colors.white,
          backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
      connectivity = false;
      setState(() {}); // Call setState on network error
    } catch (e) {
      debugPrint('❌ Unexpected error in initializePlayer: $e');
      connectivity = false;
      setState(() {}); // Call setState on any other error
    }

    return connectivity;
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
    statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      appBar: BackButtonAppBar(
        onPressed: () {
          Navigator.of(context).pushReplacement(createRoute(0));
        },
        showDialog: showDialog || videoLoading,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Container(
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
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Obx(() {
                                        return userController.watchingWorkout
                                            .value.newest &&
                                            !userController.watchingWorkout
                                                .value.watched
                                            ? Padding(
                                          padding: const EdgeInsets.only(
                                              top: 10, bottom: 10),
                                          child: Container(
                                            width: 120,
                                            height: 25,
                                            decoration: BoxDecoration(
                                              color: Color(0xFF2E86DE)
                                                  .withOpacity(0.09),
                                              borderRadius:
                                              BorderRadius.circular(
                                                  15),
                                            ),
                                            child: Center(
                                              child: Text(
                                                  "Latest workout",
                                                  style: AppTheme
                                                      .orangeTagTS),
                                            ),
                                          ),
                                        )
                                            : Container();
                                      }),
                                      Obx(() => userController.watchingWorkout
                                          .value.workoutName ==
                                          null
                                          ? Container()
                                          : Text(
                                        userController.watchingWorkout.value.workoutName ?? '',
                                        style: AppTheme.mainBlackBoldTitleTS,
                                      )),
                                      SizedBox(
                                        height: 10,
                                      ),
                                      Obx(() {
                                        // Add debugging
                                        debugPrint("Workout exercises: ${userController.watchingWorkout.value.exercises}");
                                        debugPrint("Exercises length: ${userController.watchingWorkout.value.exercises?.length}");

                                        final exercises = userController.watchingWorkout.value.exercises;

                                        if (exercises == null) {
                                          debugPrint("Exercises is null");
                                          return Container(
                                            height: 200,
                                            child: Center(
                                              child: Text("No exercises found - exercises is null"),
                                            ),
                                          );
                                        }

                                        if (exercises.isEmpty) {
                                          debugPrint("Exercises is empty");
                                          return Container(
                                            height: 200,
                                            child: Center(
                                              child: Text("No exercises found - exercises list is empty"),
                                            ),
                                          );
                                        }

                                        debugPrint("Showing ${exercises.length} exercises");
                                        return Container(
                                          height: height - 250,
                                          width: (width * 0.7) + 33,
                                          child: ListView.builder(
                                              itemCount: exercises.length,
                                              scrollDirection:
                                              Axis.vertical,
                                              itemBuilder:
                                                  (BuildContext context,
                                                  int index) {
                                                debugPrint("Building exercise $index: ${exercises[index].exerciseName}");
                                                return PlayListVideo(
                                                  width: width,
                                                  imageLink:exercises[index].imageLink ?? '',
                                                  watched: userController.watchingWorkout.value.watched == true
                                                      ? true
                                                      : exercises[index].watched ?? false,
                                                  exerciseName:
                                                  exercises[index].exerciseName ?? 'Unknown Exercise',
                                                  exerciseNumber:
                                                  exercises[index].exerciseNumber ?? 0,
                                                  healthyLSReps: exercises[index].healthyLSReps ?? 0,
                                                  muscleBuildingReps: exercises[index].muscleBuildingReps ?? 0,
                                                  weightLossReps: exercises[index].weightLossReps ?? 0,

                                                  onTap: () async {
                                                    setState(() {
                                                      videoLoading = true;
                                                      showDialog = false;
                                                      showPointsDialog = false;
                                                    });

                                                    userController.watchingExercise.value = exercises[index];
                                                    bool watched = exercises[index].watched ?? false;

                                                    debugPrint('🎬 Starting video for: ${exercises[index].exerciseName}');
                                                    debugPrint('📹 Video URL: ${exercises[index].videoLink}');

                                                    bool connectivity = await initializePlayer(watched);

                                                    if (!connectivity) {
                                                      debugPrint('❌ No connectivity, delaying retry...');
                                                      await Future.delayed(Duration(seconds: 2));
                                                      setState(() {
                                                        videoLoading = false;
                                                      });
                                                      return;
                                                    }

                                                    setState(() {
                                                      videoLoading = false;
                                                    });

                                                    // Show the video dialog after a small delay to ensure controllers are ready
                                                    await Future.delayed(Duration(milliseconds: 300));

                                                    if (_chewieController != null && _chewieController!.videoPlayerController.value.isInitialized) {
                                                      showDialogBox(context);
                                                    } else {
                                                      debugPrint('❌ Chewie controller not ready');
                                                      Get.snackbar("Error", "Video not ready yet",
                                                          colorText: Colors.white,
                                                          backgroundColor: AppTheme.fitnessappTheme.colorScheme.error);
                                                    }
                                                  },
                                                );
                                              }),
                                        );
                                      }),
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
            showDialog
                ? Obx(() {
              final level = userController.user.value.level ?? 0;
              final points = userController.user.value.points ?? 0.0;

              return SingleChildScrollView(
                child: Container(
                  width: width,
                  height: height - statusBarHeight - 60,
                  color: Colors.black.withOpacity(0.47),
                  child: Center(

                    child: PointsProgressDialogBox(
                      dialogWidth: MediaQuery.of(context).size.width * 0.7,
                      width: (width * 0.5 - 100),
                      start: ((points - level * 100) / 100) == 0 ? level - 1 : level,
                      end: ((points - level * 100) / 100) == 0 ? level : level + 1,
                      percentage: ((points - level * 100) / 100) == 0 ? 1 : ((points - level * 100) / 100),
                      onTap: () async {
                        if (!loading) {
                          setState(() {
                            loading = true;
                          });
                          try {
                            await userController.addBookMark();
                          } catch (_) {
                            Get.snackbar(
                              "Loading failed!",
                              "Please check your network connection.",
                              colorText: Colors.white,
                              backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary,
                            );
                          } finally {
                            setState(() {
                              loading = false;
                            });
                          }
                        }
                      },
                      loading: loading,
                      onClose: () {
                        setState(() {
                          showDialog = false;
                        });
                      },
                    ),
                  ),
                ),
              );
            })
                : Container(),
            videoLoading
                ? SingleChildScrollView(
              child: Container(
                width: width,
                height: height - statusBarHeight,
                color: Colors.black.withOpacity(0.47),
                child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        CircularProgressIndicator(),
                        SizedBox(height: 20),
                        Text('Loading ...'),
                      ],
                    )),
              ),
            )
                : Container(),
          ],
        ),
      ),
    );
  }
}

class PointsProgressDialogBox extends StatelessWidget {
  PointsProgressDialogBox({
    Key? key,
    required this.dialogWidth,
    required this.onTap,
    required this.width,
    required this.start,
    required this.end,
    required this.percentage,
    required this.loading,
    required this.onClose,
  }) : super(key: key);

  final double dialogWidth;
  final double width;
  final int start;
  final int end;
  final double percentage;
  final Function onTap;
  final bool loading;
  final VoidCallback onClose;

  final userController = Get.find<UserController>();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: Container(
        height: 420,
        width: dialogWidth,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(27),
        ),
        child: SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(
                  left: 40, right: 40, top: 30, bottom: 10),
              child: Container(
                height: 370,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 39,
                      height: 39,
                      decoration: BoxDecoration(
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Color(0xFF0D7C59).withOpacity(0.5),
                            blurRadius: 10,
                          ),
                        ],
                        borderRadius: BorderRadius.circular(50),
                        color: Color(0xFF0D7C59),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.check_rounded,
                          size: 22,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Spacer(
                      flex: 2,
                    ),
                    Center(
                      child: Material(
                        child: Text(
                          "There you go!",
                          style: AppTheme.popUpMainTitle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    Spacer(
                      flex: 3,
                    ),
                    Center(
                      child: Container(
                        width: dialogWidth * 0.4,
                        child: Material(
                          child: Text(
                            percentage == 1
                                ? "You have completed level $end"
                                : "You are now even closer to Level $end",
                            style: AppTheme.black14NormalTS,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                    Spacer(
                      flex: 7,
                    ),
                    LinearProgressBar(
                      width: width,
                      start: start,
                      end: end,
                      percentage: percentage,
                    ),
                    Spacer(
                      flex: 11,
                    ),
                    GestureDetector(
                      onTap: loading
                          ? null
                          : () {
                        if (onTap != null) {
                          onTap!(); // call your function safely
                        }
                      },
                      child: Container(
                        width: 149,
                        height: 49,
                        decoration: BoxDecoration(
                          color: Color(0xFFFFF5EB).withOpacity(0.67),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Center(
                          child: loading
                              ? CircularProgressIndicator()
                              : Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceEvenly,
                            children: [
                              Obx(() {
                                return Icon(
                                  (userController.user.value.bookmarks ?? [])
                                      .contains(userController.watchingExercise.value.id)
                                      ? Icons.bookmark
                                      : Icons.bookmark_border,
                                  size: 30,
                                  color: Color(0xFF2E86DE),
                                );
                              }),
                              Material(
                                child: Text("Save workout",
                                    style: AppTheme.orangeTagTS),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Spacer(
                      flex: 6,
                    ),
                    NextButton(
                      back: true,
                      onTap: onClose,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}