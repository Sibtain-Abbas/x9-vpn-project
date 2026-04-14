import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:random_text_reveal/random_text_reveal.dart';

import '../Widgets/button_widget.dart';
import '../Widgets/textController.dart';
import '../controllers/auth_controller.dart';
import '../controllers/laungage_controller.dart';
import '../helpers/constants.dart';
import '../helpers/pref.dart';
import 'signin_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({Key? key}) : super(key: key);

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final LanguageController languageController = Get.put(LanguageController());
  final provider = Get.put(AuthController());
  final _formKey = GlobalKey<FormState>();
  bool signup = true;
  bool subscription = false;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _password_confirmation = TextEditingController();
  final _referral = TextEditingController();
  final GlobalKey<RandomTextRevealState> globalKey = GlobalKey();

  bool isPasswordHidden = true;
  bool isConfirmPasswordHidden = true;

  String generateCode = "0000000000";

  generateRandom16DigitCode() {
    final random = Random();
    final code = List<int>.generate(10, (_) => random.nextInt(10));
    final data = code.map((digit) => digit.toString()).join();
    generateCode = data;

    setState(() {});
    globalKey.currentState?.play();
  }

  @override
  void initState() {
    signup = Get.arguments['signup'] as bool;
    subscription = Get.arguments['subscription'] as bool;
    if (signup == false) {
      _name.text = Pref.userModel.name.toString();
      _email.text = Pref.userModel.email.toString();
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: context.theme.scaffoldBackgroundColor,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Center(
              child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  languageController.translate('register'),
                  style: const TextStyle(
                      fontSize: 40, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: Get.height * 0.04),
                Text(
                  languageController.translate('register_to_continue'),
                  style: const TextStyle(
                      color: textSecondry,
                      fontSize: 14,
                      fontWeight: FontWeight.w500),
                ),
                SizedBox(height: Get.height * 0.04),
                textController(
                    context: context,
                    controller: _name,
                    hintText: languageController.translate('name'),
                    keyboardType: TextInputType.name,
                    onChange: (value) {
                      setState(() {});
                    },
                    validator: languageController.translate('enter_your_name')),
                SizedBox(height: Get.height * 0.02),
                textController(
                    context: context,
                    controller: _email,
                    hintText: languageController.translate('email'),
                    onChange: (value) {
                      setState(() {});
                    },
                    keyboardType: TextInputType.emailAddress,
                    validator:
                        languageController.translate('enter_your_valid_email')),
                SizedBox(height: Get.height * 0.02),
                textController(
                  context: context,
                  controller: _referral,
                  hintText: languageController.translate('refer_code'),
                  onChange: (value) {
                    setState(() {});
                  },
                  keyboardType: TextInputType.text,
                ),
                SizedBox(height: Get.height * 0.02),
                textController(
                    context: context,
                    controller: _password,
                    maxLines: 1,
                    obscureText: isPasswordHidden,
                    onChange: (value) {
                      setState(() {});
                    },
                    keyboardType: TextInputType.visiblePassword,
                    suffixIcon: IconButton(
                      color: textSecondry,
                      icon: Icon(
                        isPasswordHidden
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          isPasswordHidden = !isPasswordHidden;
                        });
                      },
                    ),
                    hintText: 'password'.tr,
                    validator: 'enter_your_password'.tr),
                SizedBox(height: Get.height * 0.02),
                textController(
                    context: context,
                    controller: _password_confirmation,
                    maxLines: 1,
                    obscureText: isConfirmPasswordHidden,
                    onChange: (value) {
                      setState(() {});
                    },
                    suffixIcon: IconButton(
                      color: textSecondry,
                      icon: Icon(
                        isConfirmPasswordHidden
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          isConfirmPasswordHidden = !isConfirmPasswordHidden;
                        });
                      },
                    ),
                    keyboardType: TextInputType.visiblePassword,
                    hintText: 'confirm_password'.tr,
                    validator: 'enter_confirm_password'.tr),
                SizedBox(height: Get.height * 0.06),
                Row(
                  children: [
                    Expanded(
                        child: Obx(() => button(
                              lable: 'register'.tr,
                              isLoading: provider.isLoading.value,
                              textColor: Colors.white,
                              borderColor: (_email.text.isNotEmpty &&
                                      _name.text.isNotEmpty &&
                                      _password.text.isNotEmpty &&
                                      _password_confirmation.text.isNotEmpty)
                                  ? primery
                                  : secondry,
                              buttonColor: (_email.text.isNotEmpty &&
                                      _name.text.isNotEmpty &&
                                      _password.text.isNotEmpty &&
                                      _password_confirmation.text.isNotEmpty)
                                  ? primery
                                  : secondry,
                              onTap: () {
                                if (_formKey.currentState!.validate()) {
                                  provider.register(
                                      email: _email.text.trim(),
                                      password: _password.text.trim(),
                                      confirmPassword:
                                          _password_confirmation.text.trim(),
                                      name: _name.text.trim());
                                }
                              },
                            )))
                  ],
                ),

                //SizedBox(height: 40),
                // const Text(
                //   'Generate your code and signup the app.',
                //   style: TextStyle(
                //       // color: textSecondry,
                //       fontSize: 14,
                //       fontWeight: FontWeight.w500),
                // ),
                // SizedBox(height: Get.height * 0.02),
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.spaceAround,
                //   children: [
                //     Container(
                //       padding: EdgeInsets.all(8),
                //       decoration: BoxDecoration(
                //         color: textPrimery,
                //         borderRadius: BorderRadius.circular(12),
                //       ),
                //       child: RandomTextReveal(
                //         key: globalKey,
                //         initialText: '0000000000',
                //         shouldPlayOnStart: false,
                //         text: generateCode.toString(),
                //         duration: const Duration(seconds: 2),
                //         style: const TextStyle(
                //           fontSize: 26,
                //           color: Colors.white,
                //           fontWeight: FontWeight.bold,
                //           letterSpacing: 4,
                //         ),
                //         randomString: Source.digits,
                //         curve: Curves.easeIn,
                //         overflow: TextOverflow.ellipsis,
                //         maxLines: 2,
                //         onFinished: () {
                //           MyDialogs.info(
                //               msg:
                //                   "Please save this code for future use of login");
                //         },
                //       ),
                //     ),
                //     IconButton(
                //         onPressed: () async {
                //           await Clipboard.setData(
                //                   ClipboardData(text: generateCode))
                //               .then((value) {
                //             MyDialogs.info(
                //                 msg: "Copied to your code successfully");
                //           });
                //         },
                //         icon: Icon(MingCuteIcons.mgc_clipboard_line,
                //             color: Colors.white, size: 25)),
                //     IconButton(
                //         onPressed: () {
                //           var data = {"User Code": generateCode};
                //           FileStorage.writeCounter(data.toString(),
                //                   "v2ray_vpn_user_code.txt")
                //               .then((value) {
                //             MyDialogs.info(msg: "File save successfully");
                //           });
                //         },
                //         icon: Icon(MingCuteIcons.mgc_download_2_line,
                //             color: Colors.white, size: 25)),
                //   ],
                // ),

                // Row(
                //   children: [
                //     Expanded(
                //       child: button(
                //         lable: 'Generate Code',
                //         onTap: () {
                //           generateRandom16DigitCode();
                //         },
                //         textColor: Colors.white,
                //       ),
                //     ),
                //   ],
                // ),

                // Row(
                //   children: [
                //     Expanded(
                //       child: button(
                //         lable: 'Sign Up',
                //         textColor: Colors.white,
                //         borderColor: primery,
                //         buttonColor: primery,
                //         onTap: () {
                //           if (generateCode != "0000000000000000") {
                //             provider.registerCode(code: generateCode);
                //           } else {
                //             MyDialogs.error(
                //                 msg: "Please generate code to Signup");
                //           }
                //         },
                //       ),
                //     ),
                //   ],
                // ),

                SizedBox(height: Get.height * 0.05),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                          text: languageController
                              .translate('already_have_an_account? '),
                          style: const TextStyle(
                              fontSize: 16,
                              color: textSecondry,
                              letterSpacing: 1,
                              fontWeight: FontWeight.w400),
                          children: [
                            TextSpan(
                                text: languageController.translate('login'),
                                style: const TextStyle(
                                    fontSize: 16,
                                    color: primery,
                                    letterSpacing: 1,
                                    fontWeight: FontWeight.w400),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    if (subscription) {
                                      Get.to(const SignInScreen());
                                    } else {
                                      Get.back();
                                    }
                                  }),
                          ]),
                    ),
                  ],
                ),
              ],
            ),
          )),
        ),
      ),
    );
  }
}
