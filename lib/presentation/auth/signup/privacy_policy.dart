

import 'package:flutter/material.dart';

import '../../utils/common_web_view.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CommonWebView(
      url: 'https://api.kinoriapp.com/privacy-policy.html',
      title: 'Privacy policy',
    );
  }
}
