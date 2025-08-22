import 'dart:io';

import 'package:chewie/chewie.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import '../../controller/UserController.dart';
import '../../modals/workout.dart';
import '../../theme/themes.dart';
import '../../widget/linearProgressBar.dart';
import '../../utils/sharedWidgets.dart';
import '../../widget/miniContainer.dart';
import '../../widget/miniContainerDescription.dart';
import '../../widget/navigationBar.dart';
import '../../widget/nextButton.dart';
import '../../widget/workoutVideoBox.dart';
import '../authentication/login.dart';

class HomePage extends StatefulWidget {
  HomePage({
    this.index = 0,
    this.isShowDialog = false,
  });
  final index;
  final bool isShowDialog;
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  var userController = Get.find<UserController>();
  late double width, height;
  late int bottomBarIndex;
  int dialogIndex = 0;
  bool scrolled = false;
  bool loading = true;
  bool videoLoadingError = false;

   VideoPlayerController? _videoPlayerController1;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    bottomBarIndex = widget.index;
    isFirst();
  }

  Future isFirst() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    // Add this line to see what value is being read
    print("Value of 'first' in SharedPreferences is: ${prefs.getString('first')}");

    if (prefs.getString("first") == "false") {
      print("DECISION: User is returning. SKIPPING dialogs.");
      setState(() {
        loading = false;
        dialogIndex = 0;
      });
    } else {
      print("DECISION: User is new. SHOWING dialogs.");

      setState(() {
        loading = true;
        dialogIndex = 1;
      });
      await initializePlayer();
    }
  }

  Future initializePlayer() async {
    setState(() {
      loading = true;
      videoLoadingError = false;
    });
    try {
      debugPrint('Attempting to load video...');
      String url = await userController.loadIntoVideo();

      // Print the URL to see if it's valid
      print("ATTEMPTING TO LOAD VIDEO FROM URL: '$url'");

      // If the URL is empty, stop here and show an error.
      if (url.isEmpty) {
        throw Exception("Video URL from Firestore is empty.");
      }

      _videoPlayerController1 = VideoPlayerController.network(url);
      await _videoPlayerController1!.initialize();
      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController1!,
        autoPlay: false,
        looping: false,
      );

      setState(() {
        loading = false;
        videoLoadingError = false;
      });

    } on SocketException catch (_) {
      print("ERROR: No internet connection (SocketException).");
      setState(() {
        loading = false;
        videoLoadingError = true;
      });
      Get.snackbar("Loading failed!", "Please check your network connection.",
          colorText: Colors.white,
          backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
    } catch (e) {
      // This will now catch all other errors, including network issues
      print("AN UNEXPECTED ERROR OCCURRED: $e");
      setState(() {
        loading = false;
        videoLoadingError = true;
      });
      Get.snackbar("Loading failed!", "The video could not be loaded.",
          colorText: Colors.white,
          backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
    }
  }

  @override
  void dispose() {
    _videoPlayerController1?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  void showDialogBox(BuildContext contexts) {
    final level = userController.user.value.level ?? 0;
    final points = userController.user.value.points ?? 0.0;

    dropDownDialogBox(
      contexts,
      width,
      start: level,
      end: level + 1,
      percentage: (points - level * 100) / 100,
    );
  }


  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    height = size.height;
    width = size.width;

    double dialogWidth = MediaQuery.of(context).size.width * 0.9;
    var statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 70),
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Obx(
                                          () => Text(
                                              'Welcome,\n${userController.user.value.name}!',
                                              style: AppTheme
                                                  .mainBlackBoldTitleTS),
                                        ),
                                        SizedBox(
                                          height: 10,
                                        ),
                                        Text("Upcoming workouts",
                                            style: AppTheme.greySubTopicTS),
                                        GestureDetector(
                                          child: Container(
                                            width: 100,
                                            height: 50,
                                            color: Colors.red[100],
                                            child: Text("Log out & Reset the Tutorial"),
                                          ),
                                          onTap: () async {
                                            SharedPreferences prefs =
                                                await SharedPreferences
                                                    .getInstance();
                                            await prefs.remove("first");
                                            print("Tutorial flag has been reset!");
                                            prefs.setString("first", "");

                                            prefs.setString("userId", "");
                                            FirebaseAuth.instance.signOut();
                                            Navigator.pushAndRemoveUntil(
                                              context,
                                              MaterialPageRoute(
                                                builder:
                                                    (BuildContext context) =>
                                                        LoginPage(),
                                              ),
                                              (route) => false,
                                            );
                                          },
                                        ),
                                        Obx(() {
                                          List<Workout> workouts = userController.workouts
                                              .where((workout) =>
                                          !(userController.user.value.completedWorkouts ?? [])
                                              .contains(workout.id))
                                              .toList();
                                          return userController.workouts ==
                                                      null ||
                                                  userController.user.value
                                                          .completedWorkouts ==
                                                      null
                                              ? Container(
                                                  height: 320,
                                                )
                                              : Container(
                                                  height: 320,
                                                  child: ListView.builder(
                                                      itemCount: userController.workouts.length -
                                                          (userController.user.value.completedWorkouts?.length ?? 0),
                                                      scrollDirection:
                                                          Axis.horizontal,
                                                      itemBuilder:
                                                          (BuildContext context,
                                                              int index) {
                                                        return GestureDetector(
                                                          child:
                                                          WorkoutVideoBox(
                                                            comming: true,
                                                            newest: workouts[index].newest,
                                                            image: workouts[index].imageLink ?? '',         // default empty string
                                                            name: workouts[index].workoutName ?? '',        // default empty string
                                                            number: workouts[index].workoutNumber ?? 0,    // default 0
                                                            unlock: workouts[index].unlock ?? 'true',      // default 'true'
                                                          ),

                                                          onTap: () {
                                                            if (workouts[index]
                                                                    .unlock ==
                                                                "true") {
                                                              userController
                                                                      .watchingWorkout
                                                                      .value =
                                                                  workouts[
                                                                      index];
                                                              setState(() {
                                                                bottomBarIndex =
                                                                    index;
                                                                Navigator.of(
                                                                        context)
                                                                    .pushReplacement(
                                                                        createRoute(
                                                                            1));
                                                              });
                                                            }
                                                          },
                                                        );
                                                      }),
                                                );
                                        }),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    color: Colors.black.withOpacity(0.05),
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                          left: 40, top: 15),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text("Previous workouts",
                                              style: AppTheme.greySubTopicTS),
                                          Obx(() {
                                            List<Workout> workouts = [];
                                            for (var workout
                                                in userController.workouts) {
                                              if ((userController.user.value.completedWorkouts ?? [])
                                                  .contains(workout.id)) {
                                                workouts.add(workout);
                                              }
                                            }
                                            return userController.user.value
                                                        .completedWorkouts ==
                                                    null
                                                ? Container(
                                                    height: 320,
                                                  )
                                                : Container(
                                                    height: 320,
                                                    child: ListView.builder(
                                                        itemCount: userController.user.value.completedWorkouts?.length ?? 0,
                                                        scrollDirection:
                                                            Axis.horizontal,
                                                        itemBuilder:
                                                            (BuildContext
                                                                    context,
                                                                int index) {
                                                          return GestureDetector(
                                                            child: WorkoutVideoBox(
                                                              comming: false,
                                                              newest: index == 0,
                                                              image: workouts[index].imageLink ?? '',        // default empty string
                                                              name: workouts[index].workoutName ?? '',       // default empty string
                                                              number: workouts[index].workoutNumber ?? 0,   // default 0
                                                            ),
                                                            onTap: () {
                                                              userController
                                                                      .watchingWorkout
                                                                      .value =
                                                                  workouts[
                                                                      index];
                                                              setState(() {
                                                                bottomBarIndex =
                                                                    index;
                                                                Navigator.of(
                                                                        context)
                                                                    .pushReplacement(
                                                                        createRoute(
                                                                            1));
                                                              });
                                                            },
                                                          );
                                                        }),
                                                  );
                                          }),
                                        ],
                                      ),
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
            Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: GestureDetector(
                onTap: () {
                  showDialogBox(context);
                },
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 50,
                        offset: Offset(0, 0),
                      ),
                    ],
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 36),
                    child: Builder(
                      builder: (context) {
                        final level = userController.user.value.level ?? 0;
                        final points = userController.user.value.points ?? 0.0;

                        return LinearProgressBar(
                          width: (width * 0.8 - 100),
                          start: level,
                          end: level + 1,
                          percentage: (points - level * 100) / 100,
                        );
                      },
                    ),
                  ),

                ),
              ),
            ),
            dialogIndex != 0
                ? SingleChildScrollView(
                    child: Container(
                      width: width,
                      height: height - statusBarHeight,
                      color: Colors.black.withOpacity(0.47),
                      child: dialogIndex == 1
                          ? DialogBox1(
                              dialogWidth: dialogWidth,
                              width: width,
                              onTap: () {
                                setState(() {
                                  this.dialogIndex = 2;
                                });
                              },
                              chewieController: _chewieController,
                              loading: loading,
                              videoLoadingError: videoLoadingError,
                              onTapError: () async {
                                setState(() {
                                  loading = true;
                                  videoLoadingError = false;
                                });
                                await initializePlayer();
                              },
                            )
                          : dialogIndex == 2
                              ? DialogBox2(
                                  dialogWidth: dialogWidth,
                                  onTap: () {
                                    setState(() {
                                      this.dialogIndex = 3;
                                    });
                                  },
                                )
                              : dialogIndex == 3
                                  ? DialogBox3(
                                      dialogWidth: dialogWidth,
                                      width: width,
                                      onTap: () {
                                        setState(() {
                                          this.dialogIndex = 4;
                                        });
                                      },
                                    )
                                  : dialogIndex == 4
                                      ? DialogBox4(
                                          dialogWidth: dialogWidth,
                                          onTap: () async {
                                            setState(() {
                                              this.dialogIndex = 0;
                                            });
                                            SharedPreferences prefs =
                                                await SharedPreferences
                                                    .getInstance();
                                            prefs.setString("first", "false");
                                            _videoPlayerController1?.dispose();
                                            _chewieController?.dispose();
                                          },
                                        )
                                      : Container(),
                    ),
                  )
                : Container(),
          ],
        ),
      ),
    );
  }
}

class DialogBox1 extends StatelessWidget {
  const DialogBox1({
    Key? key,
    required this.dialogWidth,
    required this.width,
    required this.onTap,
    required this.chewieController,
    required this.loading,
    required this.videoLoadingError,
    required this.onTapError,
  }) : super(key: key);

  final double dialogWidth;
  final double width;
  final VoidCallback onTap;
  final ChewieController? chewieController;
  final bool loading;
  final bool videoLoadingError;
  final Function onTapError;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: Container(
        height: 380,
        width: dialogWidth,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(27),
        ),
        child: SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: 20,
              ),
              child: Container(
                // height: width * 0.825,
                child: Column(
                  // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Center(
                      child: Material(
                        child:
                            Text("Welcome!", style: AppTheme.popUpMainTitle),
                      ),
                    ),
                    SizedBox(height: 24),
                    Center(
                      child: Material(
                        child: Obx(
                          () => Text(
                            "Great to see you’re ready to get in the best shape of your life, ${Get.find<UserController>().user.value.name}!\n\nHere’s a short video to help you get to know the app.",
                            style: AppTheme.black14NormalTS,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 32),
                    //  VideoContainer(
                    //   width: dialogWidth,
                    //    isDialog: true,
                    //  ),
                    Container(
                      height: (dialogWidth - 80) * 9 / 16, // Creates a 16:9 aspect ratio
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.black, // Provides a background for the video
                      ),
                      // Wrap with ClipRRect to solve the overlay issue
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12), // Use the same radius
                        child: chewieController != null &&
                            chewieController!
                                .videoPlayerController.value.isInitialized &&
                            !loading &&
                            !videoLoadingError
                            ? Chewie(
                          controller: chewieController!,
                        )
                            : videoLoadingError
                            ? GestureDetector(
                          // Make the retry button functional
                          onTap: () => onTapError(),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.sync_sharp,
                                color: AppTheme
                                    .fitnessappTheme.colorScheme.secondary,
                                size: 40,
                              ),
                              SizedBox(height: 10),
                              Text(
                                "Loading failed!",
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        )
                            : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            CircularProgressIndicator(),
                            SizedBox(height: 20),
                            Text(
                              'Loading ...',
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 32),
                    NextButton(
                      onTap: onTap,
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

class DialogBox2 extends StatelessWidget {
  const DialogBox2({
    Key? key,
    required this.dialogWidth,
    required this.onTap,
  }) : super(key: key);

  final double dialogWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: Container(
        // The dialog's height is now flexible
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        width: dialogWidth,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(27),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: 20,
            ),
            child: Column(
              children: [
                Material(
                  // color: Colors.transparent,
                  child: Text("Select your focus",
                      style: AppTheme.popUpMainTitle),
                ),
                SizedBox(height: 24),
                Material(
                  // color: Colors.transparent,
                  child: Text(
                    "Under each exercise, you can find an icon showing your number of repetitions.",
                    style: AppTheme.black14NormalTS,
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    MiniContainer(
                      color: Color(0xFFD00000),
                      width: 50,
                      text: "4 Reps",
                    ),
                    SizedBox(width: 5),
                    MiniContainer(
                      color: Color(0xFF1F487E),
                      width: 50,
                      text: "3 Reps",
                    ),
                    SizedBox(width: 5),
                    MiniContainer(
                      color: Color(0xFF4CB944),
                      width: 50,
                      text: "2 Reps",
                    ),
                  ],
                ),
                SizedBox(height: 32),
                Column(
                  children: [
                    MiniContainerDescription(
                      color: Color(0xFFD00000),
                      text: "Red",
                      textDescription: "Muscle building",
                    ),
                    SizedBox(height: 8), // Added spacing
                    MiniContainerDescription(
                      color: Color(0xFF4CB944),
                      text: "Green",
                      textDescription: "Weight Loss",
                    ),
                    SizedBox(height: 8), // Added spacing
                    MiniContainerDescription(
                      color: Color(0xFF1F487E),
                      text: "Blue",
                      textDescription: "Healthy Lifestyle",
                    ),
                  ],
                ),
                SizedBox(height: 32),
                NextButton(
                  onTap: onTap,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
class DialogBox3 extends StatelessWidget {
  const DialogBox3({
    Key? key,
    required this.dialogWidth,
    required this.width, // 'width' is still passed but we'll use dialogWidth for consistency
    required this.onTap,
  }) : super(key: key);

  final double dialogWidth;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: Container(
        // Allow the dialog's height to be flexible
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        width: dialogWidth,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(27),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              children: [
                Material(
                  // color: Colors.transparent,
                  child: Text(
                    "Track your \nprogress",
                    style: AppTheme.popUpMainTitle,
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 16),
                Material(
                  // color: Colors.transparent,
                  child: Text(
                    "We have implemented a level system in the app so you can track your progress.",
                    style: AppTheme.black14NormalTS,
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 24),
                LinearProgressBar(
                  // Make the progress bar width relative to the dialog's width
                  width: dialogWidth * 0.55,
                  start: 10,
                  end: 11,
                  percentage: 0.7,
                ),
                SizedBox(height: 24),
                Material(
                  // color: Colors.transparent,
                  child: Text(
                    "Earn a point every time you watch a video. At the beginning, it takes only a few points to level up, but it gets progressively harder as you advance.",
                    style: AppTheme.black14NormalTS,
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 32),
                NextButton(
                  onTap: onTap,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DialogBox4 extends StatelessWidget {
  const DialogBox4({
    Key? key,
    required this.dialogWidth,
    required this.onTap,
  }) : super(key: key);

  final double dialogWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: Container(
        width: dialogWidth,
        constraints: BoxConstraints(
          // 🔹 Prevent dialog from being too tall
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(27),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min, // 🔹 shrink to fit content
              children: [
                Center(
                  child: Material(
                    // color: Colors.transparent,
                    child: Text(
                      "You’re ready to go!",
                      style: AppTheme.popUpMainTitle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Container(
                    width: dialogWidth * 0.6,
                    child: Material(
                      // color: Colors.transparent,
                      child: Text(
                        'We wish you all the best. If you have any questions, you can always contact us at kontakt@kaspersilding.dk',
                        style: AppTheme.black14NormalTS,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                NextButton(
                  finalDialog: true,
                  onTap: onTap,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
