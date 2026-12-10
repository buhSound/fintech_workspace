// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Merxsell';

  @override
  String get changeLanguageTooltip => 'Cambiar idioma';

  @override
  String get checkingSecureSession => 'Verificando sesión segura...';

  @override
  String get createAccountTitle => 'Crear cuenta en Merxsell';

  @override
  String get welcomeTitle => 'Bienvenido a Merxsell';

  @override
  String get registerSubtitle =>
      'Registra tu correo para proteger tus suscripciones';

  @override
  String get loginSubtitle =>
      'Inicia sesión para acceder a tu espacio financiero Merxsell';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get emailRequired => 'Ingresa tu correo electrónico.';

  @override
  String get emailInvalid => 'Correo inválido. Reintenta.';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get passwordRequired => 'Ingresa tu contraseña.';

  @override
  String get passwordMinLength => 'Debe tener al menos 6 caracteres.';

  @override
  String get confirmPasswordLabel => 'Confirmar contraseña';

  @override
  String get passwordsDoNotMatch => 'Las contraseñas no coinciden.';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get enterEmailFirstForReset =>
      'Ingresa tu correo electrónico primero para restablecer tu clave.';

  @override
  String passwordResetSent(String email) {
    return 'Se envió un enlace de recuperación a $email.';
  }

  @override
  String get createAccountButton => 'Crear cuenta';

  @override
  String get signInButton => 'Iniciar sesión';

  @override
  String get orContinueWith => 'o continúa con';

  @override
  String get continueWithGoogle => 'Continuar con Google';

  @override
  String get alreadyHaveAccount => '¿Ya tienes cuenta? Inicia sesión';

  @override
  String get noAccountRegister => '¿No tienes cuenta? Regístrate aquí';

  @override
  String get activeSession => 'Sesión activa';

  @override
  String get welcomeBack => 'Hola de nuevo';

  @override
  String get signInWithFingerprint => 'Ingresar con Huella';

  @override
  String get noFingerprintEnterDirectly =>
      'No poseo Huella. Entrar inmediatamente.';

  @override
  String get switchAccount => 'Cambiar de cuenta';

  @override
  String get mySubscriptionsTitle => 'Mis Suscripciones';

  @override
  String get evaluateAppTooltip => 'Evaluar App';

  @override
  String get logoutTooltip => 'Cerrar Sesión';

  @override
  String get totalMonthlySpend => 'Gasto Mensual Total';

  @override
  String get newSubscriptionFab => 'Nueva';

  @override
  String get syncingWithCloud => 'Sincronizando con la nube...';

  @override
  String get noSubscriptionsTitle => 'No tienes suscripciones registradas';

  @override
  String get noSubscriptionsSubtitle =>
      'Presiona \"Nueva\" para agregar tu primera suscripción en la nube.';

  @override
  String subscriptionDeleted(String name) {
    return '$name eliminada';
  }

  @override
  String get undoAction => 'Deshacer';

  @override
  String get newSubscriptionTitle => 'Nueva Suscripción';

  @override
  String get offlineSaveError =>
      'No se pudo crear la suscripción sin conexión.';

  @override
  String get subscriptionNameLabel => 'Ej: ChatGPT';

  @override
  String get subscriptionNameRequired => 'Ingresa un nombre';

  @override
  String get monthlyCostLabel => 'Costo mensual (CLP)';

  @override
  String get monthlyCostRequired => 'Ingresa un costo';

  @override
  String get monthlyCostInvalidNumber => 'Ingresa solo números';

  @override
  String get monthlyCostMustBePositive => 'El costo debe ser mayor a 0';

  @override
  String get shareWithLabel => 'Compartir con (nombres separados por coma)';

  @override
  String get shareWithHint => 'Ej. Diego, Tobby, Gian';

  @override
  String get nextBillingDateLabel => 'Fecha del próximo cobro';

  @override
  String get saveSubscriptionButton => 'Guardar Suscripción';

  @override
  String nextBillingWithDate(String date) {
    return 'Próximo cobro: $date';
  }

  @override
  String get financialBreakdownTitle => 'Desglose Financiero';

  @override
  String get totalCostLabel => 'Costo Total';

  @override
  String get yourShareSplit => 'Tu cuota (Dividido)';

  @override
  String get yourShareIndividual => 'Tu cuota (Individual)';

  @override
  String sharedWithCount(int count) {
    return 'Compartido con ($count)';
  }

  @override
  String shareBillingMessage(String name, String quota) {
    return '¡Hola! Ya se generó el cobro de $name. La cuota dividida es de $quota por persona.';
  }

  @override
  String shareBillingSubject(String name) {
    return 'Cobro de $name';
  }

  @override
  String get sendBillingNotificationButton => 'Enviar Notificación de Cobro';

  @override
  String get personalUseSubscription => 'Suscripción de uso personal';

  @override
  String get billingToday => 'Cobro programado para hoy';

  @override
  String get billingTomorrow => 'Próximo cobro mañana';

  @override
  String billingInDays(int days) {
    return 'Próximo cobro en $days días';
  }

  @override
  String sharedCountBadge(int count) {
    return 'Compartida ($count)';
  }

  @override
  String get evaluateAppTitle => 'Evaluar Aplicación';

  @override
  String get rateAllQuestionsWarning =>
      'Por favor, califica todas las preguntas antes de enviar.';

  @override
  String get evaluationFeedbackHeader => '📋 Feedback de Evaluación - Merxsell';

  @override
  String evaluationScoreLine(int score) {
    return '⭐ Puntuación: $score/5';
  }

  @override
  String get evaluationCompletedTitle => '¡Evaluación Completada!';

  @override
  String get evaluationCompletedBody =>
      'Gracias por responder la encuesta. Estos resultados nos servirán para mejorar tu experiencia en Merxsell.';

  @override
  String get evaluationShareSubject => 'Resultados de Evaluación de Usuario';

  @override
  String get continueButton => 'Continuar';

  @override
  String get evaluationIntro =>
      'Ayúdanos a mejorar calificando tu experiencia en las siguientes áreas.';

  @override
  String get submitEvaluationButton => 'Enviar Evaluación';

  @override
  String evaluationLoadError(String error) {
    return 'No se pudo cargar la encuesta: $error';
  }
}
