import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:random_text_reveal/random_text_reveal.dart';

import '../Widgets/button_widget.dart';
import '../Widgets/textController.dart';
import '../controllers/auth_controller.dart';
import '../helpers/constants.dart';
import '../helpers/pref.dart';

class ProfileUpdateScreen extends StatefulWidget {
  const ProfileUpdateScreen({Key? key}) : super(key: key);

  @override
  State<ProfileUpdateScreen> createState() => _ProfileUpdateScreenState();
}

class _ProfileUpdateScreenState extends State<ProfileUpdateScreen> {
  final provider = Get.put(AuthController());
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _password_confirmation = TextEditingController();

  bool isPasswordHidden = true;
  bool isConfirmPasswordHidden = true;

  final GlobalKey<RandomTextRevealState> globalKey = GlobalKey();

  @override
  void initState() {
    _name.text = Pref.userModel.name ?? "";
    _email.text = Pref.userModel.email ?? "";

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Get.theme.scaffoldBackgroundColor,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'profile_update'.tr,
          style: const TextStyle(fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Center(
              child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'profile_update_des'.tr,
                  style: const TextStyle(
                      color: textSecondry,
                      fontSize: 14,
                      fontWeight: FontWeight.w500),
                ),
                SizedBox(height: Get.height * 0.04),
                textController(
                    context: context,
                    controller: _name,
                    hintText: 'name'.tr,
                    keyboardType: TextInputType.name,
                    onChange: (value) {
                      setState(() {});
                    },
                    validator: 'enter_your_name'.tr),
                SizedBox(height: Get.height * 0.02),
                textController(
                    context: context,
                    controller: _email,
                    hintText: 'email'.tr,
                    onChange: (value) {
                      setState(() {});
                    },
                    keyboardType: TextInputType.emailAddress,
                    validator: 'enter_your_valid_email'.tr),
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
                        child: Obx(
                      () => button(
                        lable: 'update'.tr,
                        textColor: Colors.white,
                        isLoading: provider.isLoading.value,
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
                            provider.profileUpdate(
                                email: _email.text.trim(),
                                password: _password.text.trim(),
                                confirmPassword:
                                    _password_confirmation.text.trim(),
                                name: _name.text.trim());
                          }
                        },
                      ),
                    )),
                  ],
                ),
                SizedBox(height: Get.height * 0.05),
              ],
            ),
          )),
        ),
      ),
    );
  }
}
