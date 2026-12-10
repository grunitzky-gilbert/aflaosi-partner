import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:partners/authenticationFiles/login.dart';
import 'package:partners/authenticationFiles/register.dart';
import 'package:partners/screen/aboutUs.dart';
import 'package:partners/screen/forgot_password.dart';
import 'package:partners/screen/landingPage.dart';
import 'package:partners/screen/contactUs.dart';

class AppRouter {
  // Prevent instantiation of this class
  static final GoRouter appRouter = GoRouter(
    navigatorKey: Get.key, // Links GoRouter with GetX overlays
    initialLocation: '/',
    routes: <RouteBase>[
      GoRoute(path: '/', builder: (context, state) => CommissionStructure()),
      GoRoute(
        path: '/AflaosiPartnerPage',
        builder: (context, state) => AflaosiPartnerPage(),
      ),
      GoRoute(
        path: '/ForgotPasswordPage',
        builder: (context, state) => ForgotPasswordPage(),
      ),
      GoRoute(path: '/loginScreen', builder: (context, state) => LoginScreen()),
      GoRoute(
        path: '/RegisterScreen',
        builder: (context, state) => RegisterScreen(),
      ),
      GoRoute(
        path: '/contact',
        builder: (context, state) => contact(),
      ),
    ],
    // Fallback / Error Page
    errorBuilder: (BuildContext context, GoRouterState state) {
      return CommissionStructure();
    },
  );
}
