// lib/features/feed/presentation/screens/feed_wrapper.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/feed_bloc.dart';
import '../screens/feed.dart';

/// Wrapper widget that ensures feed reloads when coming back from filter screen
class FeedWrapper extends StatefulWidget {
  const FeedWrapper({super.key});

  @override
  State<FeedWrapper> createState() => _FeedWrapperState();
}

class _FeedWrapperState extends State<FeedWrapper> with RouteAware {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reload when coming back to this screen
    _reloadFeed();
  }

  void _reloadFeed() {
    final currentState = context.read<FeedBloc>().state;
    // Only reload if not currently loading
    if (currentState is! FeedLoading) {
      context.read<FeedBloc>().add(const LoadFeedEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Feed();
  }
}

// Alternative simpler approach - Add this to your existing feed_screen.dart
// Just modify your navigation to the filter screen like this:
/*
_buildTopIcon(
  'assets/png/settings_feed.png',
  onTap: () async {
    // Navigate to filter screen and wait for result
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BlocProvider.value(
          value: context.read<FeedBloc>(),
          child: const FilterScreen(),
        ),
      ),
    );
    
    // When we come back, check if feed needs reloading
    if (context.mounted) {
      final currentState = context.read<FeedBloc>().state;
      // Reload if we don't have loaded data
      if (currentState is! FeedLoaded || 
          (currentState is FeedLoaded && currentState.users.isEmpty)) {
        context.read<FeedBloc>().add(const LoadFeedEvent());
      }
    }
  },
),
*/
