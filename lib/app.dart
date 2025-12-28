import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/auth/presentation/screens/splashscreen.dart';
import 'package:overlay_support/overlay_support.dart';

import 'auth/data/repository/repo_impl.dart';
import 'auth/domain/repository/abstract_repo.dart';
import 'auth/presentation/bloc/auth_bloc.dart';
import 'date/data/repository/repo_impl.dart';
import 'date/domain/repository/repo.dart';
import 'date/presentation/bloc/date_bloc.dart';
import 'date_planning/data/models/repo_impl.dart';
import 'date_planning/domain/repository/abstract_repo.dart';
import 'date_planning/presentation/bloc/date_planning_bloc.dart';
import 'feed/data/repository/abstract_repo.dart';
import 'feed/domain/repository.dart/repo.dart';
import 'feed/presentation/bloc/feed_bloc.dart';
import 'navigator/navigator_service.dart';
import 'navigator/route_generator.dart';
import 'profile/data/repository/repo_impl.dart';
import 'profile/domain/repository/repo.dart';
import 'profile/presentation/bloc/profile_bloc.dart';
import 'services/network_service.dart';

// Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   print("Handling background message: ${message.messageId}");

//   // Ensure Firebase is initialized in background
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

//   // You can handle background notification logic here if needed
//   // For example, show a local notification or update local storage
// }

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApps());
}

class MyApps extends StatefulWidget {
  const MyApps({super.key});

  @override
  State<MyApps> createState() => _MyAppState();
}

class _MyAppState extends State<MyApps> with WidgetsBindingObserver {
  //final _navigatorKey = NavigationService.navigatorKey;
  //final _deepLinkService = DeepLinkService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    //_initializeServices();
    //_initializeDeepLinks();
    //_handleInitialNotification(); // Add this line
  }

  // Future<void> _initializeServices() async {
  //   print('🚀 Initializing app services...');

  //   try {
  //     // IMPORTANT: Add a small delay to ensure Firebase is fully ready
  //     await Future.delayed(Duration(milliseconds: 100));

  //     print('🔌 Step 1: Initializing Socket Service...');
  //     final authToken = SessionManager.instance.authToken;
  //     String socketUrl = 'https://dev.api.turrugo.com/ws/v1/user';

  //     print('🔑 Auth token available: ${authToken != null}');

  //     await SocketService().initialize(socketUrl);
  //     print('✅ Socket Service initialized successfully');

  //     print('🎬 Step 2: Initializing Advertisement Manager...');
  //     AdvertisementManager().initialize();
  //     print('✅ Advertisement Manager initialized successfully');

  //     // Add notification service initialization AFTER a small delay
  //     print('🔔 Step 3: Initializing Notification Service...');

  //     // Ensure Firebase is ready before initializing NotificationService
  //     if (Firebase.apps.isEmpty) {
  //       print('⚠️ Firebase not initialized, initializing now...');
  //       await Firebase.initializeApp(
  //         options: DefaultFirebaseOptions.currentPlatform,
  //       );
  //     }

  //     await NotificationService().initialize();
  //     print('✅ Notification Service initialized successfully');

  //     print('🎉 All services initialized successfully!');
  //   } catch (e) {
  //     print('💥 Failed to initialize services: $e');

  //     WidgetsBinding.instance.addPostFrameCallback((_) {
  //       if (mounted && _navigatorKey.currentContext != null) {
  //         ScaffoldMessenger.of(_navigatorKey.currentContext!).showSnackBar(
  //           SnackBar(
  //             content: Text(
  //                 'Failed to connect to server. Some features may not work.'),
  //             backgroundColor: Colors.red,
  //             duration: Duration(seconds: 5),
  //           ),
  //         );
  //       }
  //     });
  //   }
  // }

  // Add this method to handle initial notification when app is opened from terminated state
  // void _handleInitialNotification() async {
  //   print('🔔 Checking for initial notification...');

  //   // Get the initial message if the app was opened from a terminated state via notification
  //   RemoteMessage? initialMessage =
  //       await FirebaseMessaging.instance.getInitialMessage();

  //   if (initialMessage != null) {
  //     print('📱 App opened from notification: ${initialMessage.messageId}');

  //     // Wait for the app to fully load before handling the notification
  //     WidgetsBinding.instance.addPostFrameCallback((_) {
  //       Future.delayed(Duration(seconds: 2), () {
  //         _handleNotificationOpen(initialMessage);
  //       });
  //     });
  //   } else {
  //     print('🔍 No initial notification found');
  //   }
  // }

  // Add this method to handle notification opens
  // void _handleNotificationOpen(RemoteMessage message) {
  //   try {
  //     final data = message.data;
  //     print('🎯 Handling notification open: $data');

  //     // Handle different types of notifications based on your payload structure
  //     if (data.containsKey('payload')) {
  //       final payloadStr = data['payload'];
  //       if (payloadStr is String) {
  //         // If payload is a JSON string, decode it
  //         final payload = jsonDecode(payloadStr) as Map<String, dynamic>;
  //         _navigateBasedOnNotificationPayload(payload);
  //       } else if (payloadStr is Map) {
  //         // If payload is already a Map, convert it to the correct type
  //         final payload = Map<String, dynamic>.from(payloadStr);
  //         _navigateBasedOnNotificationPayload(payload);
  //       }
  //     } else if (data.containsKey('spaceId')) {
  //       // Direct space navigation
  //       final spaceId = data['spaceId'];
  //       final spaceName = data['spaceName'];
  //       _handleSpaceLink(spaceId, spaceName);
  //     }
  //   } catch (e) {
  //     print('💥 Error handling notification open: $e');
  //   }
  // }

  // Add this method to navigate based on notification payload

  // void _showDeepLinkLoading() {
  //   showDialog(
  //     context: _navigatorKey.currentContext!,
  //     barrierDismissible: false,
  //     builder: (context) => WillPopScope(
  //       onWillPop: () async => false,
  //       child: Center(
  //         child: Container(
  //           padding: EdgeInsets.all(24),
  //           decoration: BoxDecoration(
  //             color: Colors.black87,
  //             borderRadius: BorderRadius.circular(12),
  //           ),
  //           child: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               CircularProgressIndicator(color: Colors.white),
  //               SizedBox(height: 16),
  //               Text(
  //                 'Opening Turrugo...',
  //                 style: TextStyle(color: Colors.white, fontSize: 16),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  @override
  void dispose() {
    print('🗑️ Disposing main app...');

    WidgetsBinding.instance.removeObserver(this);

    print('✅ Main app disposed');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      useInheritedMediaQuery: true,
      designSize: const Size(375, 825),
      minTextAdapt: true,
      builder: (context, child) {
        return OverlaySupport.global(
          child: GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: MultiRepositoryProvider(
              providers: [
                // Add Repository providers first
                RepositoryProvider<NetworkService>(
                  create: (context) => NetworkService(),
                ),
                RepositoryProvider<DateRepository>(
                  create: (context) =>
                      DateRepositoryImpl(context.read<NetworkService>()),
                ),
                RepositoryProvider<AuthRepository>(
                  create: (context) =>
                      AuthRepositoryImpl(context.read<NetworkService>()),
                ),
                RepositoryProvider<FeedRepository>(
                  create: (context) =>
                      FeedRepositoryImpl(context.read<NetworkService>()),
                ),
                RepositoryProvider<ProfileRepository>(
                  create: (context) =>
                      ProfileRepositoryImpl(context.read<NetworkService>()),
                ),
                RepositoryProvider<DateRequestRepository>(
                  create: (context) =>
                      DateRequestRepositoryImpl(context.read<NetworkService>()),
                ),
              ],
              child: MultiBlocProvider(
                providers: [
                  BlocProvider<AuthBloc>(
                    create: (context) =>
                        AuthBloc(AuthRepositoryImpl(NetworkService())),
                    lazy: false,
                  ),
                  BlocProvider<FeedBloc>(
                    create: (context) =>
                        FeedBloc(FeedRepositoryImpl(NetworkService())),
                  ),
                  BlocProvider<ProfileBloc>(
                    create: (context) =>
                        ProfileBloc(ProfileRepositoryImpl(NetworkService())),
                  ),
                  BlocProvider<DateRequestBloc>(
                    create: (context) => DateRequestBloc(
                      DateRequestRepositoryImpl(NetworkService()),
                    ),
                  ),
                  BlocProvider(
                    create: (context) =>
                        DatePlanningBloc(DateRepositoryImpl(NetworkService())),
                  ),
                ],
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  navigatorKey: NavigationService.navigatorKey,
                  title: 'Not Just Dating',
                  theme: ThemeData(primarySwatch: Colors.red),
                  home: const SplashScreen(),
                  onGenerateRoute: RouteGenerator.generateRoute,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
