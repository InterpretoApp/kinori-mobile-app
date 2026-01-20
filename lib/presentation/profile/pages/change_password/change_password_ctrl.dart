import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChangePasswordCtrl extends GetxController{

  final formKey = GlobalKey<FormState>();

  final oldPasswordCtrl = TextEditingController();
  final newPasswordCtrl = TextEditingController();
  final confirmPasswordCtrl = TextEditingController();

  final oldPasswordFocus = FocusNode();
  final newPasswordFocus = FocusNode();
  final confirmPasswordFocus = FocusNode();
}