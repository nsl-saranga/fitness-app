import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:new_test_gym/screens/authentication/signup.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../controller/UserController.dart';
import '../../theme/themes.dart';
import '../../utils/sharedWidgets.dart';
import '../../widget/customTextField.dart';
import '../../widget/mainButton.dart';
import '../mainPages/homePage.dart';
import '../subscription/subscription.dart';

class LoginPage extends StatefulWidget {
  LoginPage({Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final myEmailController = TextEditingController();
  final myPasswordController = TextEditingController();

  bool _obscureText = true;
  bool _wrongPassword = false;

  bool loading = false;

  void login() async {
    setState(() {
      loading = true;
    });

    String email = myEmailController.text.trim();
    String password = myPasswordController.text;

    if (email.length <= 0) {
      Get.snackbar("Login failed!", "E-mail field is empty.",
          colorText: Colors.white,
          backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
    } else if (password.length <= 0) {
      Get.snackbar("Login failed!", "Password field is empty.",
          colorText: Colors.white,
          backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
    } else {
      try {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        User? user = FirebaseAuth.instance.currentUser;
        SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setString("userId", user!.uid);
        await Get.find<UserController>().loadUserData();
        if (Get.find<UserController>().user.value.subscription == 0) {
          prefs.setString("first", "true");
          Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                  builder: (BuildContext context) => SubscriptionPage()));
        } else {
          prefs.setString("first", "false");
          Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (BuildContext context) => HomePage()));
        }
      } on FirebaseAuthException catch (e) {
        debugPrint("Firebase error code :: " + e.code);
        setState(() {
          loading = false;
        });
        if (e.code == 'user-not-found') {
          Get.snackbar("Login failed!", "Email not registered.",
              colorText: Colors.white,
              backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
        } else if (e.code == 'wrong-password') {
          Get.snackbar("Login failed!", "Wrong password.",
              colorText: Colors.white,
              backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
        } else if (e.code == 'invalid-email') {
          Get.snackbar("Login failed!", "E-mail is not valid.",
              colorText: Colors.white,
              backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
        } else if (e.code == 'network-request-failed') {
          Get.snackbar("Login failed!", "Please check your network connection.",
              colorText: Colors.white,
              backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
        } else {
          Get.snackbar("Login failed!",
              "Check your network connection and please try again.",
              colorText: Colors.white,
              backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
        }
      } catch (e) {
        debugPrint("Error code :: " + e.toString());
        Get.snackbar("Login failed!", "Please try again.",
            colorText: Colors.white,
            backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
        setState(() {
          loading = false;
        });
      }

      setState(() {
        loading = false;
      });
    }
    setState(() {
      loading = false;
    });
  }

  void togglePassword() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  @override
  void initState() {
    SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle(statusBarColor: Colors.transparent));
    Firebase.initializeApp().whenComplete(() {
      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top section with the image and text
            Stack(
              children: [
                Container(
                  width: width,
                  height: height * 0.5,
                  child: Image.asset(
                    "assets/images/login_image.jpg",
                    fit: BoxFit.cover,
                  ),
                ),
                Container(
                  height: height * 0.5,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: FractionalOffset.topCenter,
                      end: FractionalOffset.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Color(0xFF2E86DE).withOpacity(0.8),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 5,
                  left: 50,
                  child: Row(
                    children: [
                      Image.asset("assets/images/logopng.png", width: 40),
                      SizedBox(width: 10),
                      Image.asset("assets/images/logotext.png", width: 100),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 20,
                  left: 50,
                  right: 50,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Get in shape wherever and whenever you want.", style: AppTheme.mainTitle),
                      Text("Welcome to the app!", style: AppTheme.subTitileWhite),
                      SizedBox(height: 20),
                      Row(
                        children: List.generate(5, (index) => Icon(Icons.star, color: Colors.white)),
                      ),
                      SizedBox(height: 5),
                      Text("4.9/5.0", style: AppTheme.subSubTitile),
                    ],
                  ),
                ),
              ],
            ),

            // Bottom section with login form
            Container(
              width: width,
              padding: const EdgeInsets.symmetric(horizontal: 45),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: height * 0.04),
                  Text("Log in", style: AppTheme.titleblack),
                  SizedBox(height: 23),
                  CustomTextField(
                    height: height,
                    width: width,
                    controller: myEmailController,
                    labelText: "Email",
                  ),
                  SizedBox(height: 5),
                  CustomTextField(
                    height: height,
                    width: width,
                    controller: myPasswordController,
                    labelText: 'Password',
                    error: _wrongPassword,
                    errorText: "Incorrect password",
                    obscureText: _obscureText,
                    suffix: IconButton(
                      icon: _obscureText
                          ? SvgPicture.asset("assets/images/Password.svg")
                          : SvgPicture.asset("assets/images/passwordhide.svg"),
                      onPressed: togglePassword,
                    ),
                  ),
                  SizedBox(height: height * 0.03),
                  MainButton(
                    width: width,
                    height: height,
                    loading: loading,
                    text: "Log in",
                    onPressed: () {
                      if (!loading) {
                        login();
                      }
                    },
                  ),
                  SizedBox(height: height * 0.03),

                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "Don’t have an account?",
                            style: AppTheme.subTitile,
                          ),
                          TextSpan(
                            text: " Create account",
                            style: AppTheme.spanButtonTS,
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                Navigator.of(context).push(pageRoute(SignUpPage()));
                              },
                          ),
                        ],
                      ),
                    ),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }}