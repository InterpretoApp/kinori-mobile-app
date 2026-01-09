
import 'package:flutter/material.dart';

import '../../utils/common_web_view.dart';

class TermsOfService extends StatelessWidget {
  const TermsOfService({super.key});

  @override
  Widget build(BuildContext context) {
    return const CommonWebView(
      url: 'https://api.kinoriapp.com/terms-conditions.html',
      title: 'Terms of service',
    );
  }
}
