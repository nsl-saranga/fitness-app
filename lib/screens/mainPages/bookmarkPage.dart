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
import '../../widget/navigationBar.dart';
import '../../widget/videoContainer.dart';
import '../../widget/workoutVideoBox.dart';

class BookmarkPage extends StatefulWidget {
  const BookmarkPage({
    super.key,
    this.index = 2,
  });

  final int index;

  @override
  State<BookmarkPage> createState() => _BookmarkPageState();
}

class _BookmarkPageState extends State<BookmarkPage> {
  final userController = Get.find<UserController>();

  late double width, height, statusBarHeight;
  late int bottomBarIndex;

  bool showVideo = false;
  bool videoLoading = false;

  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    bottomBarIndex = widget.index;
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _videoPlayerController?.dispose();
    super.dispose();
  }

  void showDialogBox(BuildContext contexts) {
    final width = MediaQuery.of(contexts).size.width;
    final height = MediaQuery.of(contexts).size.height;

    showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 700),
      context: contexts,
      pageBuilder: (_, __, ___) {
        return Align(
          alignment: Alignment.center,
          child: Center(
            child: Obx(() {
              return Center(
                child: Material(
                  color: Colors.transparent,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      VideoContainer(
                        width: width,
                        isVideo: true,
                        time: userController.watchingExercise.value.videoLength ?? '',
                        videoLink: userController.watchingExercise.value.videoLink ?? '',
                        imageLink: userController.watchingExercise.value.imageLink??'',
                        onTap: () async {
                          if (videoLoading) return;

                          setState(() => videoLoading = true);

                          try {
                            await userController.addBookMark();
                          } on FirebaseException catch (e) {
                            debugPrint("Firebase error code :: ${e.code}");
                            if (e.code == 'network-request-failed') {
                              Get.snackbar(
                                "Failed to add bookmark!",
                                "Please check your network connection.",
                                colorText: Colors.white,
                                backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary,
                              );
                            } else {
                              Get.snackbar(
                                "Failed to add bookmark!",
                                "${e.message}.",
                                colorText: Colors.white,
                                backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary,
                              );
                            }
                          } catch (e) {
                            debugPrint("Error code :: ${e.toString()}");
                            Get.snackbar(
                              "Failed to add bookmark!",
                              "Try again later!",
                              colorText: Colors.white,
                              backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary,
                            );
                          } finally {
                            if (mounted) setState(() => videoLoading = false);
                          }
                        },
                        chewieController: _chewieController!,
                        bookmark: (userController.user.value.bookmarks ?? const <String>[])
                            .contains(userController.watchingExercise.value.id ?? ''),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Transform.scale(
                          scale: 1.3,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white60,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.close,
                                color: Colors.black87,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        );
      },
      transitionBuilder: (_, anim, __, child) {
        return SlideTransition(
          position: Tween(begin: const Offset(0, 5), end: const Offset(0, 0)).animate(anim),
          child: child,
        );
      },
    );
  }

  Future<bool> initializePlayer(bool watched) async {
    try {
      final link = userController.watchingExercise.value.videoLink;
      if (link == null || link.isEmpty) {
        return false;
      }

      debugPrint('Starting video initialization');

      // Dispose any previous controllers before creating new ones
      await _chewieController?.pause();
      await _videoPlayerController?.pause();
      _chewieController?.dispose();
      _videoPlayerController?.dispose();

      _videoPlayerController = VideoPlayerController.network(link);
      await _videoPlayerController!.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: false,
        looping: false,
      );

      return true;
    } catch (e) {
      debugPrint('initializePlayer error: ${e.toString()}');

      // Show error message for any exception (including network errors)
      Future.delayed(const Duration(seconds: 2)).then((_) {
        Get.snackbar(
          "Loading failed!",
          "Please check your network connection.",
          colorText: Colors.white,
          backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary,
        );
      });
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    height = size.height;
    width = size.width;
    statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: SizedBox(
          height: height,
          width: width,
          child: Stack(
            children: [
              Material(
                color: Colors.white,
                borderRadius: const BorderRadius.all(Radius.circular(30)),
                elevation: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(left: 40, top: 30, right: 70),
                                  child: Text('Saved Workouts'), // kept as-is
                                ),
                                const SizedBox(height: 10),
                                SizedBox(
                                  height: height - 180,
                                  child: Obx(() {
                                    // Build a filtered list of bookmarked exercises safely
                                    final List<Exercise> exercises = [];
                                    final bookmarks = userController.user.value.bookmarks ?? const <String>[];

                                    for (final workout in userController.workouts) {
                                      final list = workout.exercises ?? const <Exercise>[];
                                      for (final e in list) {
                                        final id = e.id ?? '';
                                        if (bookmarks.contains(id)) {
                                          exercises.add(e);
                                        }
                                      }
                                    }

                                    return ListView.builder(
                                      physics: const BouncingScrollPhysics(),
                                      itemCount: exercises.length,
                                      scrollDirection: Axis.vertical,
                                      itemBuilder: (BuildContext context, int index) {
                                        if (exercises.isEmpty) return const SizedBox.shrink();

                                        final ex = exercises[index];
                                        return Padding(
                                          padding: const EdgeInsets.only(left: 40, right: 70),
                                          child: GestureDetector(
                                            child: WorkoutVideoBox(
                                              comming: false,
                                              bookmark: true,
                                              newest: index == 0,
                                              image: ex.imageLink ?? '',
                                              name: ex.exerciseName ?? '',
                                              number: ex.exerciseNumber ?? 0,
                                            ),
                                            onTap: () async {
                                              setState(() {
                                                videoLoading = true;
                                                showVideo = false;
                                              });

                                              // Find and set the parent workout for the selected exercise
                                              for (final workout in userController.workouts) {
                                                for (final e in (workout.exercises ?? const <Exercise>[])) {
                                                  if ((ex.id ?? '') == (e.id ?? '')) {
                                                    userController.watchingWorkout.value = workout;
                                                    break;
                                                  }
                                                }
                                              }

                                              userController.watchingExercise.value = ex;

                                              final bool watched = userController.watchingExercise.value.watched ?? false;

                                              final connectivity = await initializePlayer(watched);

                                              if (!mounted) return;

                                              setState(() {
                                                videoLoading = false;
                                                showVideo = connectivity;
                                              });

                                              if (showVideo && _chewieController != null) {
                                                showDialogBox(context);
                                              }
                                            },
                                          ),
                                        );
                                      },
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    AppNavigationBar(
                      bottomBarIndex: bottomBarIndex,
                      onTap: (index) {
                        setState(() {
                          bottomBarIndex = index;
                          Navigator.of(context).pushReplacement(createRoute(index));
                        });
                      },
                      // kept as-is as per your project
                    ),
                  ],
                ),
              ),

              // Dim overlay with loader while video is preparing
              if (videoLoading)
                SingleChildScrollView(
                  child: Container(
                    width: width,
                    height: height - statusBarHeight,
                    color: Colors.black.withOpacity(0.47),
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 20),
                          Text('Loading ...'),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
