import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:vpn_app/screens/forgot_password_screen.dart';
import '../Widgets/textController.dart';
import '../controllers/auth_controller.dart';
import '../controllers/laungage_controller.dart';
import '../helpers/constants.dart';
import '../widgets/button_widget.dart';
import '../widgets/divider.dart';
import 'signup_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({Key? key}) : super(key: key);

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final LanguageController languageController = Get.put(LanguageController());
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final provider = Get.put(AuthController());

  bool isPasswordHidden = true;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: context.theme.scaffoldBackgroundColor,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Form(
            key: _formKey,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    languageController.translate('welcome_back'),
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: Get.height * 0.04),
                  Text(
                    languageController.translate('login_to_continue'),
                    style: const TextStyle(
                      color: textSecondry,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: Get.height * 0.04),
                  // const Text(
                  //   'Enter your user code to continue',
                  //   style: TextStyle(
                  //       //color: textSecondry,
                  //       fontSize: 14,
                  //       fontWeight: FontWeight.w500),
                  // ),
                  // SizedBox(height: Get.height * 0.02),
                  // textController(
                  //     context: context,
                  //     controller: _code,
                  //     hintText: "User Code",
                  //     maxLines: 1,
                  //     onChange: (value) {
                  //       setState(() {});
                  //     },
                  //     keyboardType: TextInputType.phone,
                  //     validator: 'enter your valid code'),
                  textController(
                    context: context,
                    controller: _email,
                    hintText: languageController.translate('email'),
                    maxLines: 1,
                    onChange: (value) {
                      setState(() {});
                    },
                    keyboardType: TextInputType.emailAddress,
                    validator: languageController.translate(
                      'enter_your_valid_email',
                    ),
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
                    keyboardType: TextInputType.visiblePassword,
                    hintText: languageController.translate('password'),
                    validator: languageController.translate(
                      'enter_your_password',
                    ),
                  ),

                  SizedBox(height: Get.height * 0.02),
                  GestureDetector(
                    onTap: () {
                      Get.to(ForgotPasswordScreen());
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          languageController.translate('forgot_password?'),
                          style: const TextStyle(color: primery, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: Get.height * 0.05),
                  Row(
                    children: [
                      Expanded(
                        child: Obx(
                          () => button(
                            lable: 'sign_in'.tr,
                            textColor: Colors.white,
                            isLoading: provider.isLoading.value,
                            borderColor:
                                (_email.text.isNotEmpty &&
                                    _password.text.isNotEmpty)
                                ? primery
                                : secondry,
                            buttonColor:
                                (_email.text.isNotEmpty &&
                                    _password.text.isNotEmpty)
                                ? primery
                                : secondry,
                            onTap: () {
                              if (_formKey.currentState!.validate()) {
                                provider.login(
                                  email: _email.text,
                                  password: _password.text,
                                );
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: Get.height * 0.02),

                  // Row(
                  //   children: [
                  //     Expanded(
                  //       child: button(
                  //         lable: languageController.translate('sign_in'),
                  //         textColor: Colors.white,
                  //         borderColor:
                  //             _code.text.isNotEmpty ? primery : secondry,
                  //         buttonColor:
                  //             _code.text.isNotEmpty ? primery : secondry,
                  //         onTap: () {
                  //           if (_formKey.currentState!.validate()) {
                  //             provider.loginCode(
                  //                 code: _code.text.trim(),
                  //                 password: _password.text.trim());
                  //           }
                  //         },
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: HorizontalOrLine(
                      label: languageController.translate('or_sign_in_with'),
                      auth: false,
                    ),
                  ),
                  SizedBox(height: Get.height * 0.05),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          text: languageController.translate(
                            'dont_have_an_account?',
                          ),
                          style: const TextStyle(
                            fontSize: 16,
                            color: textSecondry,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w400,
                          ),
                          children: [
                            TextSpan(
                              text: "sign_up".tr,
                              style: const TextStyle(
                                fontSize: 16,
                                color: primery,
                                letterSpacing: 1,
                                fontWeight: FontWeight.w400,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Get.to(
                                    const SignUpScreen(),
                                    arguments: {
                                      'signup': true,
                                      'subscription': false,
                                    },
                                  );
                                },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
