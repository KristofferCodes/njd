import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shimmer/main.dart';

import 'app.dart';
import 'url_config.dart';

enum Flavor { dev, staging, prod }

class AppConfig {
  final String appName;
  final Environment enviroment;
  Widget? nextScreen;

  AppConfig._({required this.appName, required this.enviroment});

  AppConfig.initializeAndRunInstance({
    required this.appName,
    required this.enviroment,
  }) {
    AppConfig._(appName: appName, enviroment: enviroment);
    _init();
  }

  Future<void> _init() async {
    _setup();
  }

  Future<void> _setup() async {
    WidgetsFlutterBinding.ensureInitialized();
    final String configStr = await rootBundle.loadString('assets/config.json');
    final Map<String, dynamic> config = jsonDecode(configStr);

    UrlConfig.environment = enviroment;
    runApp(const MyApps());
  }

  // Future setup() async {
  //   injector.get<LocationCubit>().init();
  // }

  // Future<void> initCore() async {
  //   final sessionManager = SessionManager();
  //   await sessionManager.init();
  //   injector.registerLazySingleton<SessionManager>(() => sessionManager);
  // }

  // Future<void> initFirebaseServices() async {
  //   await Firebase.initializeApp(
  //     options: DefaultFirebaseOptions.currentPlatform,
  //   );
  //   CrashlyticsService.onCrash();
  //   await notificationService.initializeNotification();
  //   await FirebaseMessaging.instance.getInitialMessage();
  // }

  // void signMessageUser() async {
  //   try {
  //     final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
  //       email: UrlConfig.messageUserEmail,
  //       password: UrlConfig.messageUserPassKey,
  //     );

  //     logger.wtf(credential.user?.email);
  //   } on FirebaseAuthException catch (e) {
  //     if (e.code == 'user-not-found') {
  //       logger.e('No user found for that email.');
  //     } else if (e.code == 'wrong-password') {
  //       logger.e('Wrong password provided for that user.');
  //     }
  //   }
  // }

  Future<void> initializeCountriesList() async {}
}
