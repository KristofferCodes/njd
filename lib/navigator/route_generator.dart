import 'package:flutter/material.dart';
import 'package:notjustdating/auth/presentation/screens/add_photo.dart';
import 'package:notjustdating/auth/presentation/screens/date_of_birth_screen.dart';
import 'package:notjustdating/auth/presentation/screens/edit_sexual_orientation.dart';
import 'package:notjustdating/auth/presentation/screens/edit_username.dart';
import 'package:notjustdating/auth/presentation/screens/gender_screen.dart';
import 'package:notjustdating/auth/presentation/screens/profile_photo_screen.dart';
import 'package:notjustdating/auth/presentation/screens/who_you_want.dart';
import 'package:notjustdating/feed/presentation/screens/wallet.dart';
import 'package:notjustdating/profile/presentation/screens/invite_friends.dart';
import 'package:notjustdating/profile/presentation/screens/personal_information_screen.dart';
import 'package:notjustdating/server.dart';
import 'package:notjustdating/settings/presentation/screens/delete_account.dart';
import 'package:notjustdating/settings/presentation/screens/notifications_settings.dart';
import 'package:notjustdating/settings/presentation/screens/security_settings.dart';
import 'package:notjustdating/settings/presentation/screens/support.dart';
import '../auth/presentation/screens/create_password.dart';
import '../auth/presentation/screens/email_confimation_screen.dart';
import '../auth/presentation/screens/login.dart';
import '../auth/presentation/screens/onboard.dart';
import '../auth/presentation/screens/register.dart';
import '../auth/presentation/screens/reusable_success_page.dart';
import '../auth/presentation/screens/select_account.dart';
import '../auth/presentation/screens/splashscreen.dart';
import '../auth/presentation/widgets/personal_info_bloc_provider.dart';
import 'routes.dart';
import 'routes_arguments.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    // Get the route name and arguments
    final String routeName = settings.name ?? '';
    final Object? args = settings.arguments;

    switch (routeName) {
      case Routes.splash:
        return MaterialPageRoute(builder: (_) => SplashScreen());

      case Routes.selection:
        // Example: Navigate with optional return value
        return MaterialPageRoute<bool>(
          builder: (_) => UserTypeSelectionScreen(),
        );

      case Routes.register:
        // Example: Navigate with optional return value
        final role = args as RegisterArgs;
        return MaterialPageRoute<bool>(
          builder: (_) => RegisterScreen(userType: role.userType),
        );

      case Routes.confirmEmail:
        // Example: Navigate with optional return value
        final role = args as EmailConfirmArgs;
        return MaterialPageRoute<bool>(
          builder: (_) => EmailConfirmationScreen(
            email: role.email,
            userType: role.userType,
          ),
        );

      case Routes.login:
        return MaterialPageRoute<bool>(builder: (_) => LoginScreen());

      case Routes.inviteFriends:
        return MaterialPageRoute<bool>(builder: (_) => InviteFriends());

      case Routes.createPassword:
        final role = args as CreatePasswordArgs;
        return MaterialPageRoute<bool>(
          builder: (_) =>
              CreatePasswordScreen(email: role.email, userType: role.userType),
        );

      //     case Routes.orientation:
      //  return MaterialPageRoute<bool>(
      //    builder: (_) => PersonalInfoBlocProvider(
      //      child: EditSexualOrientation(),
      //    ),
      // );

      case Routes.orientation:
        return MaterialPageRoute<bool>(builder: (_) => EditSexualOrientation());

      case Routes.editUsername:
        return MaterialPageRoute<bool>(builder: (_) => EditUserName());

      case Routes.dateOfBrith:
        return MaterialPageRoute<bool>(builder: (_) => DateOfBirthScreen());

      case Routes.genderScreen:
        return MaterialPageRoute<bool>(builder: (_) => GenderScreen());

      case Routes.addPhoto:
        return MaterialPageRoute<bool>(builder: (_) => AddPhoto());

      case Routes.selectedPhoto:
        return MaterialPageRoute<bool>(builder: (_) => ProfilePhotosScreen());

      case Routes.want:
        return MaterialPageRoute<bool>(builder: (_) => Want());

      case Routes.support:
        return MaterialPageRoute<bool>(builder: (_) => SupportScreen());
      case Routes.securitySettings:
        return MaterialPageRoute<bool>(
          builder: (_) => SecuritySettingsScreen(),
        );
      case Routes.notificationSettings:
        return MaterialPageRoute<bool>(
          builder: (_) => NotificationSettingsScreen(),
        );
      case Routes.deleteAccount:
        return MaterialPageRoute<bool>(builder: (_) => DeleteAccountScreen());
      case Routes.wallet:
        return MaterialPageRoute<bool>(builder: (_) => WalletScreen());

      case Routes.server:
        // Handle ServerArgs if provided
        final serverArgs = args as ServerArgs?;
        return MaterialPageRoute<bool>(
          builder: (_) => UiServer(
            initialIndex: serverArgs?.initialIndex,
            checkForDrafts: serverArgs?.checkForDrafts ?? false,
          ),
        );

      case Routes.personalInfo:
        return MaterialPageRoute<bool>(
          builder: (_) => PersonalInformationScreen(),
        );

      case Routes.successPage:
        final args = settings.arguments as SuccessPageArgs;
        return MaterialPageRoute(
          builder: (_) => SuccessPage(
            title: args.title,
            description: args.description,
            onPressed: args.onPressed,
          ),
        );

      case Routes.onboarding:
        return MaterialPageRoute(builder: (_) => OnboardingScreen());

      default:
        return _errorRoute('Route not found: $routeName');
    }
  }

  static Route<dynamic> _errorRoute(String message) {
    return MaterialPageRoute(builder: (_) => SplashScreen());
  }
}
