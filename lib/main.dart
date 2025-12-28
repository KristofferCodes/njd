import 'package:flutter/material.dart';

import 'app_config.dart';
import 'url_config.dart';

void main() {
  AppConfig.initializeAndRunInstance(
    appName: 'Not just dating',
    enviroment: Environment.staging,
  );
}
