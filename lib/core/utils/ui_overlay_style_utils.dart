import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class UiOverlayStyleUtil {
  SystemUiOverlayStyle uiOverlayStyle({
    Brightness brightness = Brightness.dark, // Light background
    Color color = Colors.transparent, // White background for light theme
  }) {
    return SystemUiOverlayStyle(
      statusBarColor: color,
      systemNavigationBarColor: color,
      systemNavigationBarDividerColor: color,
     // statusBarBrightness: Brightness.dark, // Important for iOS
      statusBarIconBrightness: Brightness.dark, // Dark icons for light bg
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarContrastEnforced: false,
      systemStatusBarContrastEnforced: false,
    );
  }
}
