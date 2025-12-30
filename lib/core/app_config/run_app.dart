import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/app_config/app_flavors.dart';
import 'package:flutter_kinori/core/app_config/my_app.dart';
import 'package:flutter_kinori/core/services/init_service.dart';

class RunApp {
  runFlavor(Flavour mode) async {
    flavors.setFlavour(mode);
    await app.initialize();
    runApp(MyApp());
  }
}