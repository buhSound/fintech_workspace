//Servicios externos
import 'package:fintech_workspace/services/firestore_subscription_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
//Archivos
import 'package:google_sign_in/google_sign_in.dart';
import 'services/secure_storage_service.dart';
import 'services/biometric_auth_service.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'services/device_interop_service.dart';
import 'ui/screens/root_screen.dart';
import 'viewmodels/subscription_viewmodel.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'ui/theme/app_theme.dart';
import 'services/notification_service.dart';

///Internalizacion i18n
import 'l10n/app_localizations.dart';
import 'viewmodels/locale_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await GoogleSignIn.instance.initialize();

  final notificationService = NotificationService();
  await notificationService.initialize();

  runApp(FintechApp(notificationService: notificationService));
}

class FintechApp extends StatelessWidget{
  final NotificationService notificationService;
  const FintechApp({super.key, required this.notificationService});

  @override
  Widget build(BuildContext context){
    return MultiProvider(
        providers: [
          Provider<AuthService>(
            create: (_) => AuthService(),
          ),
          Provider<FirestoreSubscriptionService>(
            create: (_) => FirestoreSubscriptionService(),
          ),
          Provider<BiometricAuthService>(
            create: (_) => BiometricAuthService(),
          ),
          Provider<NotificationService>.value(
            value: notificationService,
          ),
          Provider<SecureStorageService>(
            create: (_) => SecureStorageService(),
          ),

          Provider<DeviceInteropService>(
            create: (_) => DeviceInteropService(),
          ),

          ChangeNotifierProvider<LocaleViewModel>(
            create: (_) => LocaleViewModel(),
          ),

          ChangeNotifierProvider<AuthViewModel>(
            create: (context) => AuthViewModel(
              authService: context.read<AuthService>(),
              biometricService: context.read<BiometricAuthService>(),
              secureStorage: context.read<SecureStorageService>(),
            ),
          ),

          ChangeNotifierProxyProvider<AuthViewModel, SubscriptionViewModel>(
            create: (context) =>
              SubscriptionViewModel(
                firestoreService: context.read<FirestoreSubscriptionService>(),
                notificationService: context.read<NotificationService>(),
            ),
            update: (context, authVM, subscriptionVM){
              final vm = subscriptionVM ??
                  SubscriptionViewModel(firestoreService:
                    context.read<FirestoreSubscriptionService>(),
                  notificationService:
                    context.read<NotificationService>(),
                );
              vm.syncUser(authVM.currentUser?.uid);
              return vm;
            }
          ),
        ],
      //llamado a app_theme
      child: Consumer<LocaleViewModel>(
        builder: (context, localeVM, _){
          return MaterialApp(
            title: 'Merxsell',
            debugShowCheckedModeBanner: false,
            locale: localeVM.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,

            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.system,
            home: const RootScreen(),
          );
        }
      ),
    );
  }
}