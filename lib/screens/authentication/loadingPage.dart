// import 'dart:io';
//
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_core/firebase_core.dart';
//
//
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../../controller/UserController.dart';
// import '../../theme/themes.dart';
// import '../mainPages/homePage.dart';
// import '../subscription/subscription.dart';
// import 'login.dart';
//
// class LoadingScreen extends StatefulWidget {
//   LoadingScreen({Key? key}) : super(key: key);
//
//   @override
//   _LoadingScreenState createState() => _LoadingScreenState();
// }
//
// class _LoadingScreenState extends State<LoadingScreen> {
//   UserController userController = Get.find<UserController>();
//
//   bool loadingFaild = false;
//   @override
//   void initState() {
//     super.initState();
//     SystemChrome.setSystemUIOverlayStyle(
//         SystemUiOverlayStyle(statusBarColor: Colors.transparent));
//
//     checkLogin();
//   }
//
//   void checkLogin() async {
//     debugPrint("dgfds");
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//
//     if (prefs.getString("first") == null) {
//       prefs.setString("first", "true");
//     }
//
//     try {
//       await Firebase.initializeApp();
//       User? firebaseUser = FirebaseAuth.instance.currentUser;
//       if (firebaseUser != null && prefs.getString("userId") != null) {
//         if (firebaseUser.uid != prefs.getString("userId")) {
//           prefs.setString("userId", firebaseUser.uid);
//         }
//
//         final result = await InternetAddress.lookup('example.com');
//         if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
//           await userController.loadUserData();
//         }
//
//         int? subscription = userController.user.value.subscription;
//         if (subscription == 0) {
//           prefs.setString("first", "true");
//           Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(
//                   builder: (BuildContext context) => SubscriptionPage()));
//         } else if (subscription == null) {
//           Get.snackbar(
//               "loading failed!", "Please check your network connection.",
//               colorText: Colors.white,
//               backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
//         } else {
//           prefs.setString("first", "false");
//           Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(
//                   builder: (BuildContext context) => HomePage(
//                         index: 0,
//                       )));
//         }
//       } else {
//         Navigator.pushReplacement(context,
//             MaterialPageRoute(builder: (BuildContext context) => LoginPage()));
//       }
//     } on SocketException catch (_) {
//       Get.snackbar("Loading failed!", "Please check your network connection.",
//           colorText: Colors.white,
//           backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
//       setState(() {
//         loadingFaild = true;
//       });
//     } on FirebaseException catch (e) {
//       debugPrint("Firebase error code :: " + e.code);
//       if (e.code == 'network-request-failed') {
//         debugPrint("dgfds");
//         Get.snackbar("loading failed!", "Please check your network connection.",
//             colorText: Colors.white,
//             backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
//       } else {
//         Get.snackbar("loading failed!", "${e.message}.",
//             colorText: Colors.white,
//             backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
//       }
//     } catch (e) {
//       debugPrint("Error code :: " + e.toString());
//       Navigator.pushReplacement(context,
//           MaterialPageRoute(builder: (BuildContext context) => LoginPage()));
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: Center(
//         child: !loadingFaild
//             ? CircularProgressIndicator(
//                 valueColor: new AlwaysStoppedAnimation<Color>(
//                     AppTheme.fitnessappTheme.colorScheme.secondary))
//             : GestureDetector(
//                 onTap: () {
//                   setState(() {
//                     loadingFaild = false;
//                   });
//                   checkLogin();
//                 },
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Icons.sync_sharp,
//                       color: AppTheme.fitnessappTheme.colorScheme.secondary,
//                       size: 40,
//                     ),
//                     SizedBox(
//                       height: 10,
//                     ),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text("Loading faild! Try again"),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//       ),
//     );
//   }
// }
//

import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../controller/UserController.dart';
import '../../theme/themes.dart';
import '../mainPages/homePage.dart';
import '../subscription/subscription.dart';
import 'login.dart';

class LoadingScreen extends StatefulWidget {
  LoadingScreen({Key? key}) : super(key: key);

  @override
  _LoadingScreenState createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  UserController userController = Get.find<UserController>();

  bool loadingFaild = false;

  // Better internet check for production
  Future<bool> hasInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com').timeout(
        Duration(seconds: 3),
      );
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle(statusBarColor: Colors.transparent));

    checkLogin();
  }

  void checkLogin() async {
    debugPrint("dgfds");

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      if (prefs.getString("first") == null) {
        prefs.setString("first", "true");
      }

      // DON'T initialize Firebase again - it's already done in main.dart
      // await Firebase.initializeApp(); // REMOVE THIS LINE

      User? firebaseUser = FirebaseAuth.instance.currentUser;
      debugPrint("Firebase user: ${firebaseUser?.uid}");

      if (firebaseUser != null && prefs.getString("userId") != null) {
        if (firebaseUser.uid != prefs.getString("userId")) {
          prefs.setString("userId", firebaseUser.uid);
        }

        // Use the better internet check
        debugPrint("Checking internet connection...");
        bool hasInternet = await hasInternetConnection();

        if (hasInternet) {
          debugPrint("Loading user data...");
          await userController.loadUserData();
          debugPrint("User data loaded successfully");
        } else {
          debugPrint("No internet connection detected");
          // You can still proceed with cached data or show offline mode
        }

        int? subscription = userController.user.value.subscription;
        debugPrint("User subscription: $subscription");

        if (subscription == 0) {
          prefs.setString("first", "true");
          Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                  builder: (BuildContext context) => SubscriptionPage()));
        } else if (subscription == null) {
          Get.snackbar(
              "loading failed!", "Please check your network connection.",
              colorText: Colors.white,
              backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
          setState(() {
            loadingFaild = true;
          });
        } else {
          prefs.setString("first", "false");
          Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                  builder: (BuildContext context) => HomePage(
                    index: 0,
                  )));
        }
      } else {
        debugPrint("No Firebase user, going to login");
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (BuildContext context) => LoginPage()));
      }
    } on SocketException catch (e) {
      debugPrint("Socket exception: $e");
      Get.snackbar("Loading failed!", "Please check your network connection.",
          colorText: Colors.white,
          backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
      setState(() {
        loadingFaild = true;
      });
    } on FirebaseException catch (e) {
      debugPrint("Firebase error code :: " + e.code);
      if (e.code == 'network-request-failed') {
        Get.snackbar("loading failed!", "Please check your network connection.",
            colorText: Colors.white,
            backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
      } else {
        Get.snackbar("loading failed!", "${e.message}.",
            colorText: Colors.white,
            backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
      }
      setState(() {
        loadingFaild = true;
      });
    } catch (e) {
      debugPrint("General error: " + e.toString());
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (BuildContext context) => LoginPage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: !loadingFaild
            ? CircularProgressIndicator(
            valueColor: new AlwaysStoppedAnimation<Color>(
                AppTheme.fitnessappTheme.colorScheme.secondary))
            : GestureDetector(
          onTap: () {
            setState(() {
              loadingFaild = false;
            });
            checkLogin();
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.sync_sharp,
                color: AppTheme.fitnessappTheme.colorScheme.secondary,
                size: 40,
              ),
              SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Loading faild! Try again"),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
