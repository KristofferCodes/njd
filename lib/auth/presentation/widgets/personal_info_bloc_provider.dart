import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notjustdating/auth/data/repository/repo_impl.dart';
import 'package:notjustdating/auth/presentation/bloc/auth_bloc.dart';
import 'package:notjustdating/date_planning/presentation/bloc/date_planning_bloc.dart';
import 'package:notjustdating/services/network_service.dart';

import '../../../date/data/repository/repo_impl.dart';
import '../../../date/presentation/bloc/date_bloc.dart';
import '../../../date/presentation/screens/date.dart';
import '../../../feed/domain/repository.dart/repo.dart';
import '../../../feed/presentation/bloc/feed_bloc.dart';
import '../../../feed/presentation/screens/feed.dart';
import '../../../profile/data/repository/repo_impl.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/screens/profile.dart';

/// Wrapper that provides a shared AuthBloc instance for the personal information flow
class PersonalInfoBlocProvider extends StatelessWidget {
  final Widget child;

  const PersonalInfoBlocProvider({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthBloc>(
      create: (context) => AuthBloc(AuthRepositoryImpl(NetworkService())),
      child: child,
    );
  }
}

class FeedWrapper extends StatelessWidget {
  const FeedWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FeedBloc(FeedRepositoryImpl(NetworkService())),
      child: const Feed(),
    );
  }
}

class ProfileWrapper extends StatelessWidget {
  const ProfileWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProfileBloc(ProfileRepositoryImpl(NetworkService())),
      child: const Profile(),
    );
  }
}

// class DatePlanningWrapper extends StatelessWidget {
//   const DatePlanningWrapper({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => DatePlanningBloc(DatePlanningRepositoryImpl(NetworkService())),
//       child: const DateP(),
//     );
//   }
// }

class DateWrapper extends StatelessWidget {
  const DateWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          DateRequestBloc(DateRequestRepositoryImpl(NetworkService())),
      child: const Date(),
    );
  }
}

/// Use this to wrap your personal information flow screens
/// Example usage in your route generator:
/// 
/// case Routes.orientation:
///   return MaterialPageRoute<bool>(
///     builder: (_) => PersonalInfoBlocProvider(
///       child: EditSexualOrientation(),
///     ),
///   );
///
/// Then in subsequent screens, just use:
/// case Routes.editUsername:
///   return MaterialPageRoute<bool>(builder: (_) => EditUserName());
/// 
/// The BLoC will be automatically available via context.read<AuthBloc>()