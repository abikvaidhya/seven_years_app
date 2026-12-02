import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../features/landing/landing_page.dart';
import '../../features/matching/matching_page.dart';
import '../../features/prayers/prayers_page.dart';
import '../../features/chat/chat_list_page.dart';
import '../../features/settings/settings_page.dart';
import '../../features/profile/profile_edit_page.dart';
import '../../features/auth/auth_gate.dart';

import '../../features/chat/chat_detail_page.dart';
import '../../data/models/conversation.dart';

class AppRouter {
  AppRouter._();

  static const String landing = '/';
  static const String auth = '/auth';
  static const String matching = '/matching';
  static const String prayers = '/prayers';
  static const String chat = '/chat';
  static const String chatDetail = '/chat/detail';
  static const String settings = '/settings';
  static const String profileEdit = '/profile/edit';

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    Widget page;
    switch (routeSettings.name) {
      case landing:
        page = const LandingPage();
        break;
      case auth:
        page = const AuthGate();
        break;
      case matching:
        page = const MatchingPage();
        break;
      case prayers:
        page = const PrayersPage();
        break;
      case chat:
        page = const ChatListPage();
        break;
      case chatDetail:
        final conversation = routeSettings.arguments as Conversation;
        page = ChatDetailPage(conversation: conversation);
        break;
      case settings:
        page = const SettingsPage();
        break;
      case profileEdit:
        page = const ProfileEditPage();
        break;
      default:
        page = const Scaffold(
          body: Center(child: Text('Route not found')),
        );
    }

    return PageRouteBuilder(
      settings: routeSettings,
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.03, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          ),
        );
      },
      transitionDuration: 320.ms,
    );
  }
}
