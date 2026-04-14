import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../helpers/pref.dart';
import '../services/api_services.dart';
import '../widgets/button_widget.dart';
import '../widgets/textController.dart';
import 'signup_screen.dart';

class FeedbackDetailScreen extends StatefulWidget {
  const FeedbackDetailScreen({Key? key}) : super(key: key);

  @override
  State<FeedbackDetailScreen> createState() => _FeedbackDetailScreenState();
}

class _FeedbackDetailScreenState extends State<FeedbackDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();

  // Get the feedback details from the previous screen
  final String feedbackTitle = Get.arguments['feedbackTitle'] ?? '';

  @override
  void initState() {
    super.initState();
    _title.text = feedbackTitle;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //app bar
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          'feed_back_details'.tr,
          style: const TextStyle(fontSize: 18),
        ),
      ),
      //bottom navigation bar
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: button(
            lable: 'submit'.tr,
            onTap: () {
              if (_formKey.currentState!.validate() &&
                  Pref.isLoggedIn == true) {
                // Handle form submission
                // You can send the feedback to your server or perform any action here

                APIs().submitFeedback(
                    title: _title.text.trim(),
                    description: _description.text.trim());
              } else {
                Get.to(
                  () => const SignUpScreen(),
                  arguments: {'signup': true},
                  transition: Transition.rightToLeft,
                  duration: const Duration(milliseconds: 500),
                );
              }
            }),
      ),
      //body
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'feed_back_title'.tr,
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: Get.height * 0.01),
              textController(
                  context: context,
                  controller: _title,
                  hintText: 'enter_your_feedback'.tr,
                  keyboardType: TextInputType.text,
                  onChange: (value) {
                    setState(() {});
                  },
                  validator: 'please_enter_title'.tr),
              SizedBox(height: Get.height * 0.02),
              Text(
                'feed_back_description'.tr,
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: Get.height * 0.01),
              textController(
                  context: context,
                  controller: _description,
                  hintText: 'write_your_feedback'.tr,
                  keyboardType: TextInputType.text,
                  onChange: (value) {
                    setState(() {});
                  },
                  maxLines: 5,
                  validator: 'please_enter_your_feedback'.tr),
            ],
          ),
        ),
      ),
    );
  }
}
