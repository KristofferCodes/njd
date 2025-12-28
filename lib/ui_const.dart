import 'package:flutter/material.dart';
import 'package:notjustdating/article/presentation/screens/article.dart';
import 'package:notjustdating/date/presentation/screens/date.dart';
import 'package:notjustdating/profile/presentation/screens/profile.dart';
import 'package:notjustdating/settings/presentation/screens/settings.dart';

import 'feed/presentation/screens/feed.dart';

class UIConstants {
  static List<Widget> getBottomTabBarPages() {
    return [
      const Feed(),
      const Date(),
      const Article(),
      const Profile(),
      const Settings(),
    ];
  }
}
