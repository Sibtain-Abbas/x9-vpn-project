import 'package:flutter/material.dart';
import '../models/faq_model.dart';

class FAQScreen extends StatefulWidget {
  const FAQScreen({Key? key}) : super(key: key);

  @override
  State<FAQScreen> createState() => _FAQScreenState();
}

class _FAQScreenState extends State<FAQScreen> {
  final List<FAQModel> faqList = [
    FAQModel(
      id: 1,
      title: 'Is X9 VPN really free?',
      description:
          'Yes, X9 VPN is 100% free to use. We do not require any paid subscriptions or credit card details. To keep our high-speed servers running and free for everyone, we display ads from our trusted partners.',
      status: 1,
      created_at: '2026-01-08',
      updated_at: '2026-01-08',
    ),
    FAQModel(
      id: 2,
      title: 'Do I need to register or sign in?',
      description:
          'No. We believe in complete anonymity. You do not need to create an account, provide an email address, or log in to use X9 VPN. Just open the app and connect.',
      status: 1,
      created_at: '2026-01-08',
      updated_at: '2026-01-08',
    ),
    FAQModel(
      id: 3,
      title: 'Do you keep logs of my history?',
      description:
          'No, never. We have a strict Zero-Logs Policy. We do not record your browsing history, your DNS queries, or your data content. We only monitor technical connection stability to keep the app running smoothly.',
      status: 1,
      created_at: '2026-01-08',
      updated_at: '2026-01-08',
    ),
    FAQModel(
      id: 4,
      title: 'Why is my internet speed slower?',
      description:
          'A slight decrease in speed is normal when using any VPN. This happens because:\n'
          '1) Your data is being encrypted (which takes processing power).\n'
          '2) Your traffic travels to a remote server before reaching the internet.\n'
          'Tip: For the best speed, choose a server location that is geographically closest to you.',
      status: 1,
      created_at: '2026-01-08',
      updated_at: '2026-01-08',
    ),
    FAQModel(
      id: 5,
      title: 'I cannot connect to a server. What should I do?',
      description:
          'If the connection fails, please try the following:\n'
          '- Click the "Disconnect" button and try again.\n'
          '- Select a different country from the server list.\n'
          '- Check your internet connection (Wi-Fi or Mobile Data).\n'
          '- Restart the app. Since we use advanced V2Ray protocols, usually switching the server fixes the issue immediately.',
      status: 1,
      created_at: '2026-01-08',
      updated_at: '2026-01-08',
    ),
    FAQModel(
      id: 6,
      title: 'Does it work with Wi-Fi?',
      description:
          'Yes. X9 VPN is the perfect tool for public Wi-Fi (cafes, airports). It encrypts your traffic so hackers on the same network cannot steal your data.',
      status: 1,
      created_at: '2026-01-08',
      updated_at: '2026-01-08',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: const Text('FAQs', style: TextStyle(fontSize: 18)),
      ),
      body: _faqData(),
    );
  }

  Widget _faqData() {
    if (faqList.isEmpty) {
      return _noFAQFound();
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListView.builder(
        itemCount: faqList.length,
        shrinkWrap: true,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        itemBuilder: (ctx, i) {
          FAQModel faq = faqList[i];
          return Column(
            children: [
              Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                  colorScheme: const ColorScheme.light(primary: Colors.white),
                ),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(
                    faq.title,
                    textAlign: TextAlign.start,
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  expandedAlignment: Alignment.topLeft,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Text(
                        faq.description,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: Colors.grey, thickness: 0.5),
            ],
          );
        },
      ),
    );
  }

  Widget _noFAQFound() => const Center(
    child: Text(
      'No FAQs found',
      style: TextStyle(
        fontSize: 18,
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}
