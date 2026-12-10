import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:partners/route/app_router.dart';
import 'package:partners/service/notification_service.dart';
import 'package:provider/provider.dart';
import 'authenticationFiles/login.dart';
import 'controller/privateChatProvider.dart';
import 'firebase_options.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screen/landingPage.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
//import 'package:aflaosi/doc/goRouter.dart';


FlutterLocalNotificationsPlugin? flutterLocalNotificationsPlugin;
final GlobalKey<NavigatorState> navigatorKey = new GlobalKey<NavigatorState>();
//Initialize the [FlutterLocalNotificationsPlugin] package.

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    await Firebase.initializeApp();
  } else {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Set the background messaging handler early on, as a named top-level function
  await NotificationService().init();

  usePathUrlStrategy();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<privateChatProvider>(create: (_) => privateChatProvider()),
      ],

      child: GetMaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'AFLAOSI PARTNER',
        theme: ThemeData(
          primaryColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
      routerDelegate: AppRouter.appRouter.routerDelegate,
      routeInformationParser: AppRouter.appRouter.routeInformationParser,
      routeInformationProvider: AppRouter.appRouter.routeInformationProvider, // Hook up the GoRouter instance
      
      ),
    );
  }
}
