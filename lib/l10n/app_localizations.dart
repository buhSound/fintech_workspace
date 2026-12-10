import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Merxsell'**
  String get appTitle;

  /// No description provided for @changeLanguageTooltip.
  ///
  /// In es, this message translates to:
  /// **'Cambiar idioma'**
  String get changeLanguageTooltip;

  /// No description provided for @checkingSecureSession.
  ///
  /// In es, this message translates to:
  /// **'Verificando sesión segura...'**
  String get checkingSecureSession;

  /// No description provided for @createAccountTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta en Merxsell'**
  String get createAccountTitle;

  /// No description provided for @welcomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido a Merxsell'**
  String get welcomeTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Registra tu correo para proteger tus suscripciones'**
  String get registerSubtitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para acceder a tu espacio financiero Merxsell'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get emailLabel;

  /// No description provided for @emailRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu correo electrónico.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In es, this message translates to:
  /// **'Correo inválido. Reintenta.'**
  String get emailInvalid;

  /// No description provided for @passwordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get passwordLabel;

  /// No description provided for @passwordRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu contraseña.'**
  String get passwordRequired;

  /// No description provided for @passwordMinLength.
  ///
  /// In es, this message translates to:
  /// **'Debe tener al menos 6 caracteres.'**
  String get passwordMinLength;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contraseña'**
  String get confirmPasswordLabel;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden.'**
  String get passwordsDoNotMatch;

  /// No description provided for @forgotPassword.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get forgotPassword;

  /// No description provided for @enterEmailFirstForReset.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu correo electrónico primero para restablecer tu clave.'**
  String get enterEmailFirstForReset;

  /// No description provided for @passwordResetSent.
  ///
  /// In es, this message translates to:
  /// **'Se envió un enlace de recuperación a {email}.'**
  String passwordResetSent(String email);

  /// No description provided for @createAccountButton.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get createAccountButton;

  /// No description provided for @signInButton.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get signInButton;

  /// No description provided for @orContinueWith.
  ///
  /// In es, this message translates to:
  /// **'o continúa con'**
  String get orContinueWith;

  /// No description provided for @continueWithGoogle.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Google'**
  String get continueWithGoogle;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tienes cuenta? Inicia sesión'**
  String get alreadyHaveAccount;

  /// No description provided for @noAccountRegister.
  ///
  /// In es, this message translates to:
  /// **'¿No tienes cuenta? Regístrate aquí'**
  String get noAccountRegister;

  /// No description provided for @activeSession.
  ///
  /// In es, this message translates to:
  /// **'Sesión activa'**
  String get activeSession;

  /// No description provided for @welcomeBack.
  ///
  /// In es, this message translates to:
  /// **'Hola de nuevo'**
  String get welcomeBack;

  /// No description provided for @signInWithFingerprint.
  ///
  /// In es, this message translates to:
  /// **'Ingresar con Huella'**
  String get signInWithFingerprint;

  /// No description provided for @noFingerprintEnterDirectly.
  ///
  /// In es, this message translates to:
  /// **'No poseo Huella. Entrar inmediatamente.'**
  String get noFingerprintEnterDirectly;

  /// No description provided for @switchAccount.
  ///
  /// In es, this message translates to:
  /// **'Cambiar de cuenta'**
  String get switchAccount;

  /// No description provided for @mySubscriptionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Mis Suscripciones'**
  String get mySubscriptionsTitle;

  /// No description provided for @evaluateAppTooltip.
  ///
  /// In es, this message translates to:
  /// **'Evaluar App'**
  String get evaluateAppTooltip;

  /// No description provided for @logoutTooltip.
  ///
  /// In es, this message translates to:
  /// **'Cerrar Sesión'**
  String get logoutTooltip;

  /// No description provided for @totalMonthlySpend.
  ///
  /// In es, this message translates to:
  /// **'Gasto Mensual Total'**
  String get totalMonthlySpend;

  /// No description provided for @newSubscriptionFab.
  ///
  /// In es, this message translates to:
  /// **'Nueva'**
  String get newSubscriptionFab;

  /// No description provided for @syncingWithCloud.
  ///
  /// In es, this message translates to:
  /// **'Sincronizando con la nube...'**
  String get syncingWithCloud;

  /// No description provided for @noSubscriptionsTitle.
  ///
  /// In es, this message translates to:
  /// **'No tienes suscripciones registradas'**
  String get noSubscriptionsTitle;

  /// No description provided for @noSubscriptionsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Presiona \"Nueva\" para agregar tu primera suscripción en la nube.'**
  String get noSubscriptionsSubtitle;

  /// No description provided for @subscriptionDeleted.
  ///
  /// In es, this message translates to:
  /// **'{name} eliminada'**
  String subscriptionDeleted(String name);

  /// No description provided for @undoAction.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get undoAction;

  /// No description provided for @newSubscriptionTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva Suscripción'**
  String get newSubscriptionTitle;

  /// No description provided for @offlineSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo crear la suscripción sin conexión.'**
  String get offlineSaveError;

  /// No description provided for @subscriptionNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Ej: ChatGPT'**
  String get subscriptionNameLabel;

  /// No description provided for @subscriptionNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un nombre'**
  String get subscriptionNameRequired;

  /// No description provided for @monthlyCostLabel.
  ///
  /// In es, this message translates to:
  /// **'Costo mensual (CLP)'**
  String get monthlyCostLabel;

  /// No description provided for @monthlyCostRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un costo'**
  String get monthlyCostRequired;

  /// No description provided for @monthlyCostInvalidNumber.
  ///
  /// In es, this message translates to:
  /// **'Ingresa solo números'**
  String get monthlyCostInvalidNumber;

  /// No description provided for @monthlyCostMustBePositive.
  ///
  /// In es, this message translates to:
  /// **'El costo debe ser mayor a 0'**
  String get monthlyCostMustBePositive;

  /// No description provided for @shareWithLabel.
  ///
  /// In es, this message translates to:
  /// **'Compartir con (nombres separados por coma)'**
  String get shareWithLabel;

  /// No description provided for @shareWithHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Diego, Tobby, Gian'**
  String get shareWithHint;

  /// No description provided for @nextBillingDateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha del próximo cobro'**
  String get nextBillingDateLabel;

  /// No description provided for @saveSubscriptionButton.
  ///
  /// In es, this message translates to:
  /// **'Guardar Suscripción'**
  String get saveSubscriptionButton;

  /// No description provided for @nextBillingWithDate.
  ///
  /// In es, this message translates to:
  /// **'Próximo cobro: {date}'**
  String nextBillingWithDate(String date);

  /// No description provided for @financialBreakdownTitle.
  ///
  /// In es, this message translates to:
  /// **'Desglose Financiero'**
  String get financialBreakdownTitle;

  /// No description provided for @totalCostLabel.
  ///
  /// In es, this message translates to:
  /// **'Costo Total'**
  String get totalCostLabel;

  /// No description provided for @yourShareSplit.
  ///
  /// In es, this message translates to:
  /// **'Tu cuota (Dividido)'**
  String get yourShareSplit;

  /// No description provided for @yourShareIndividual.
  ///
  /// In es, this message translates to:
  /// **'Tu cuota (Individual)'**
  String get yourShareIndividual;

  /// No description provided for @sharedWithCount.
  ///
  /// In es, this message translates to:
  /// **'Compartido con ({count})'**
  String sharedWithCount(int count);

  /// No description provided for @shareBillingMessage.
  ///
  /// In es, this message translates to:
  /// **'¡Hola! Ya se generó el cobro de {name}. La cuota dividida es de {quota} por persona.'**
  String shareBillingMessage(String name, String quota);

  /// No description provided for @shareBillingSubject.
  ///
  /// In es, this message translates to:
  /// **'Cobro de {name}'**
  String shareBillingSubject(String name);

  /// No description provided for @sendBillingNotificationButton.
  ///
  /// In es, this message translates to:
  /// **'Enviar Notificación de Cobro'**
  String get sendBillingNotificationButton;

  /// No description provided for @personalUseSubscription.
  ///
  /// In es, this message translates to:
  /// **'Suscripción de uso personal'**
  String get personalUseSubscription;

  /// No description provided for @billingToday.
  ///
  /// In es, this message translates to:
  /// **'Cobro programado para hoy'**
  String get billingToday;

  /// No description provided for @billingTomorrow.
  ///
  /// In es, this message translates to:
  /// **'Próximo cobro mañana'**
  String get billingTomorrow;

  /// No description provided for @billingInDays.
  ///
  /// In es, this message translates to:
  /// **'Próximo cobro en {days} días'**
  String billingInDays(int days);

  /// No description provided for @sharedCountBadge.
  ///
  /// In es, this message translates to:
  /// **'Compartida ({count})'**
  String sharedCountBadge(int count);

  /// No description provided for @evaluateAppTitle.
  ///
  /// In es, this message translates to:
  /// **'Evaluar Aplicación'**
  String get evaluateAppTitle;

  /// No description provided for @rateAllQuestionsWarning.
  ///
  /// In es, this message translates to:
  /// **'Por favor, califica todas las preguntas antes de enviar.'**
  String get rateAllQuestionsWarning;

  /// No description provided for @evaluationFeedbackHeader.
  ///
  /// In es, this message translates to:
  /// **'📋 Feedback de Evaluación - Merxsell'**
  String get evaluationFeedbackHeader;

  /// No description provided for @evaluationScoreLine.
  ///
  /// In es, this message translates to:
  /// **'⭐ Puntuación: {score}/5'**
  String evaluationScoreLine(int score);

  /// No description provided for @evaluationCompletedTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Evaluación Completada!'**
  String get evaluationCompletedTitle;

  /// No description provided for @evaluationCompletedBody.
  ///
  /// In es, this message translates to:
  /// **'Gracias por responder la encuesta. Estos resultados nos servirán para mejorar tu experiencia en Merxsell.'**
  String get evaluationCompletedBody;

  /// No description provided for @evaluationShareSubject.
  ///
  /// In es, this message translates to:
  /// **'Resultados de Evaluación de Usuario'**
  String get evaluationShareSubject;

  /// No description provided for @continueButton.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get continueButton;

  /// No description provided for @evaluationIntro.
  ///
  /// In es, this message translates to:
  /// **'Ayúdanos a mejorar calificando tu experiencia en las siguientes áreas.'**
  String get evaluationIntro;

  /// No description provided for @submitEvaluationButton.
  ///
  /// In es, this message translates to:
  /// **'Enviar Evaluación'**
  String get submitEvaluationButton;

  /// No description provided for @evaluationLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la encuesta: {error}'**
  String evaluationLoadError(String error);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
