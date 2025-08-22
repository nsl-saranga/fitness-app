import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../controller/UserController.dart';
import '../../theme/themes.dart';
import '../../widget/mainButton.dart';
import '../../widget/backButtonAppBar.dart';
import '../../widget/customTextField.dart';
import '../subscription/subscription.dart';

class SignUpPage extends StatefulWidget {
  SignUpPage({Key? key}) : super(key: key);

  @override
  _SignUpPageState createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  //variables

  final nameController = TextEditingController();
  final myEmailController = TextEditingController();
  final myPasswordController = TextEditingController();
  final myConfirmPasswordController = TextEditingController();

  bool _obscureText = true;
  bool _obscureConfirmText = true;
  bool _wrongPassword = false;
  bool _wrongConfirmPassword = false;

  bool loading = false;

  void register() async {
    setState(() {
      loading = true;
    });

    String name = nameController.text.trim();
    String email = myEmailController.text.trim();
    String password = myPasswordController.text;
    String confirmPassword = myConfirmPasswordController.text;

    SharedPreferences prefs = await SharedPreferences.getInstance();

    if ((name.length == 0)) {
      Get.snackbar("Registration failed!", "Name field is empty.",
          colorText: Colors.white,
          backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
    } else if ((email.length == 0)) {
      Get.snackbar("Registration failed!", "E-mail field is empty.",
          colorText: Colors.white,
          backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
    } else if ((password.length < 8)) {
      Get.snackbar(
          "Registration failed!", "Password must have at least 8 charactors.",
          colorText: Colors.white,
          backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
    } else if ((password != confirmPassword)) {
      Get.snackbar("Registration failed!", "Password does not match.",
          colorText: Colors.white,
          backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
    } else {
      try {
        await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);
        User? user = FirebaseAuth.instance.currentUser;

        prefs.setString("userId", user!.uid);
        prefs.setString("first", "true");

        await Get.find<UserController>().addNewUser(name, email, password);
        await Get.find<UserController>().loadUserData();

        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (BuildContext context) => SubscriptionPage()));
      } on FirebaseAuthException catch (e) {
        debugPrint("Firebase error code :: " + e.code);
        if (e.code == 'invalid-email') {
          Get.snackbar("Registration failed!", "Please provide a valid e-mail.",
              colorText: Colors.white,
              backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
        } else if (e.code == 'weak-password') {
          Get.snackbar(
              "Registration failed!", "Please provide a strong password.",
              colorText: Colors.white,
              backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
        } else if (e.code == 'email-already-in-use') {
          Get.snackbar(
              "Registration failed!", "This e-mail is already registered.",
              colorText: Colors.white,
              backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
        } else if (e.code == 'network-request-failed') {
          Get.snackbar(
              "Registration failed!", "Please check your network connection.",
              colorText: Colors.white,
              backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
        } else {
          Get.snackbar("Registration failed!",
              "Check your network connection and please try again.",
              colorText: Colors.white,
              backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
        }
      } catch (e) {
        debugPrint("Error code :: " + e.toString());
        Get.snackbar("Registration failed!", "Please try again later.",
            colorText: Colors.white,
            backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
      }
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

  void toggleConfirmPassword() {
    setState(() {
      _obscureConfirmText = !_obscureConfirmText;
    });
  }

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle(statusBarColor: Colors.transparent));

    Firebase.initializeApp();

    setState(() {
      nameController.text = "";
      myEmailController.text = "";
      myPasswordController.text = "";
      myConfirmPasswordController.text = "";
    });
  }

  @override
  void dispose() {
    super.dispose();
    nameController.dispose();
    myEmailController.dispose();
    myPasswordController.dispose();
    myConfirmPasswordController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: BackButtonAppBar(
        onPressed: () {
          Navigator.of(context).pop();
        },
      ),
      backgroundColor: Colors.white,
      body: Center(
        child: Container(
          height: height,
          width: width,
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: height * 0.01,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 50),
                    child: Text("Tell us about yourself",
                        style: AppTheme.mainTitleBlack),
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 50),
                    child: Text(
                        "Select the plan that suits you best",
                        style: AppTheme.subTitile),
                  ),
                ),
                SizedBox(
                  height: 30,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 50),
                    child: Text("Sign up", style: AppTheme.titleblack),
                  ),
                ),
                CustomTextField(
                  width: width,
                  height: height,
                  controller: nameController,
                  labelText: "Name",
                ),
                CustomTextField(
                  width: width,
                  height: height,
                  controller: myEmailController,
                  labelText: "Email",
                ),
                CustomTextField(
                  height: height,
                  width: width,
                  controller: myPasswordController,
                  labelText: 'Password',
                  error: _wrongPassword,
                  errorText: "Incorrect Password",
                  obscureText: _obscureText,
                  suffix: Transform.scale(
                    scale: 0.7,
                    child: IconButton(
                      iconSize: 8.0,
                      icon: _wrongPassword
                          ? FaIcon(
                              FontAwesomeIcons.exclamationCircle,
                              size: 27.0,
                              color: AppTheme.fitnessappTheme.colorScheme.error,
                            )
                          : _obscureText
                              ? SvgPicture.asset(
                                  "assets/images/Password.svg",
                                  height: 50,
                                  width: 50,
                                )
                              : SvgPicture.asset(
                                  "assets/images/passwordhide.svg",
                                  height: 70,
                                  width: 70,
                                ),
                      onPressed: togglePassword,
                    ),
                  ),
                ),
                CustomTextField(
                  height: height,
                  width: width,
                  controller: myConfirmPasswordController,
                  labelText: 'Confirm Password',
                  error: _wrongConfirmPassword,
                  errorText: "Incorrect Password",
                  obscureText: _obscureConfirmText,
                  suffix: Transform.scale(
                    scale: 0.7,
                    child: IconButton(
                      iconSize: 8.0,
                      icon: _wrongConfirmPassword
                          ? FaIcon(
                              FontAwesomeIcons.exclamationCircle,
                              size: 27.0,
                              color: AppTheme.fitnessappTheme.colorScheme.error,
                            )
                          : _obscureConfirmText
                              ? SvgPicture.asset(
                                  "assets/images/Password.svg",
                                  height: 50,
                                  width: 50,
                                )
                              : SvgPicture.asset(
                                  "assets/images/passwordhide.svg",
                                  height: 70,
                                  width: 70,
                                ),
                      onPressed: toggleConfirmPassword,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: height * 0.03),
                  child: Center(
                    child: Container(
                      width: width * 0.5,
                      child: Text(
                        "By signing up, you agree to our Privacy Policy",
                        style: AppTheme.desciption,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: height * 0.03),
                  child: MainButton(
                    height: height,
                    width: width,
                    text: "Signup",
                    loading: loading,
                    onPressed: () {
                      if (!loading) {
                        register();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
