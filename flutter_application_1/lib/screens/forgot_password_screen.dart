import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vpn_app/helpers/constants.dart';

import '../Widgets/button_widget.dart';
import '../Widgets/textController.dart';
import '../controllers/auth_controller.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final _email = TextEditingController();
  final _otp = TextEditingController();
  final _password = TextEditingController();
  final _confurmPasssword = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(elevation: 0, backgroundColor: Colors.transparent),
      body: SingleChildScrollView(
        child: GetBuilder<AuthController>(
          builder: (provider) {
            return Form(
              key: _formKey,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 40,
                    horizontal: 30,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: Get.height * 0.02),
                      Text(
                        'forgot_password'.tr,
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: Get.height * 0.04),
                      Text(
                        'forgot_password_des'.tr,
                        style: const TextStyle(
                          color: textSecondry,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: Get.height * 0.04),
                      textController(
                        context: context,
                        controller: _email,
                        hintText: 'email'.tr,
                        onChange: (value) {
                          setState(() {});
                        },
                        keyboardType: TextInputType.emailAddress,
                        validator: 'enter_your_valid_email'.tr,
                      ),
                      SizedBox(height: Get.height * 0.02),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: textController(
                              context: context,
                              controller: _otp,
                              hintText: 'otp'.tr,
                              onChange: (value) {
                                setState(() {});
                              },
                              keyboardType: TextInputType.phone,
                              validator: 'enter_your_otp'.tr,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Row(
                            children: [
                              provider.isOtpSent.value
                                  ? Text(
                                      "00:${provider.otpTimer.value}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : GestureDetector(
                                      onTap: () {
                                        if (_email.text.isNotEmpty) {
                                          provider.sendOtp(
                                            email: _email.text.trim(),
                                          );
                                        } else {
                                          Get.snackbar(
                                            'Error',
                                            'Please enter your email',
                                            snackPosition: SnackPosition.BOTTOM,
                                          );
                                        }
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          border: Border.all(color: secondry),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        padding: const EdgeInsets.all(15),
                                        child: Text(
                                          'send_otp'.tr,
                                          style: const TextStyle(
                                            color: textSecondry,
                                          ),
                                        ),
                                      ),
                                    ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: Get.height * 0.02),
                      textController(
                        context: context,
                        controller: _password,
                        keyboardType: TextInputType.visiblePassword,
                        maxLines: 1,
                        onChange: (value) {
                          setState(() {});
                        },
                        hintText: 'new_password'.tr,
                        validator: 'enter_your_password'.tr,
                        obscureText: provider.obscurePassword.value,
                        suffixIcon: IconButton(
                          icon: Icon(
                            provider.obscurePassword.value
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            provider.obscurePassword.value =
                                !provider.obscurePassword.value;
                            provider.update();
                          },
                        ),
                      ),
                      SizedBox(height: Get.height * 0.02),
                      textController(
                        context: context,
                        controller: _confurmPasssword,
                        keyboardType: TextInputType.visiblePassword,
                        maxLines: 1,
                        hintText: 'confirm_password'.tr,
                        onChange: (value) {
                          setState(() {});
                        },
                        validator: 'enter_your_password'.tr,
                        obscureText: provider.obscureConfirmPassword.value,
                        suffixIcon: IconButton(
                          icon: Icon(
                            provider.obscureConfirmPassword.value
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            provider.obscureConfirmPassword.value =
                                !provider.obscureConfirmPassword.value;
                            provider.update();
                          },
                        ),
                      ),
                      SizedBox(height: Get.height * 0.06),
                      Row(
                        children: [
                          Expanded(
                            child: Obx(
                              () => button(
                                lable: 'Change',
                                isLoading: provider.isLoading.value,
                                borderColor:
                                    (_email.text.isNotEmpty &&
                                        _confurmPasssword.text.isNotEmpty &&
                                        _password.text.isNotEmpty)
                                    ? primery
                                    : secondry,
                                textColor:
                                    (_email.text.isNotEmpty &&
                                        _confurmPasssword.text.isNotEmpty &&
                                        _password.text.isNotEmpty)
                                    ? background
                                    : primery,
                                buttonColor:
                                    (_email.text.isNotEmpty &&
                                        _confurmPasssword.text.isNotEmpty &&
                                        _password.text.isNotEmpty)
                                    ? primery
                                    : secondry,
                                onTap: () {
                                  if (_formKey.currentState!.validate()) {
                                    if (_password.text.trim() !=
                                        _confurmPasssword.text.trim()) {
                                      Get.snackbar(
                                        'Error',
                                        'Password does not match',
                                        snackPosition: SnackPosition.BOTTOM,
                                      );
                                    } else {
                                      // Call the forgot password function
                                      provider.forgotAccount(
                                        email: _email.text.trim(),
                                        otp: _otp.text.trim(),
                                        password: _password.text.trim(),
                                        confirmPassword: _confurmPasssword.text
                                            .trim(),
                                      );
                                    }
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: Get.height * 0.05),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
