// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Merxsell';

  @override
  String get changeLanguageTooltip => 'Change language';

  @override
  String get checkingSecureSession => 'Verifying secure session...';

  @override
  String get createAccountTitle => 'Create a Merxsell account';

  @override
  String get welcomeTitle => 'Welcome to Merxsell';

  @override
  String get registerSubtitle =>
      'Register your email to protect your subscriptions';

  @override
  String get loginSubtitle => 'Sign in to access your Merxsell financial space';

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailRequired => 'Enter your email address.';

  @override
  String get emailInvalid => 'Invalid email. Try again.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get passwordMinLength => 'Must be at least 6 characters.';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match.';

  @override
  String get forgotPassword => 'Forgot your password?';

  @override
  String get enterEmailFirstForReset =>
      'Enter your email address first to reset your password.';

  @override
  String passwordResetSent(String email) {
    return 'A recovery link was sent to $email.';
  }

  @override
  String get createAccountButton => 'Create account';

  @override
  String get signInButton => 'Sign in';

  @override
  String get orContinueWith => 'or continue with';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get alreadyHaveAccount => 'Already have an account? Sign in';

  @override
  String get noAccountRegister => 'Don\'t have an account? Sign up here';

  @override
  String get activeSession => 'Active session';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get signInWithFingerprint => 'Sign in with Fingerprint';

  @override
  String get noFingerprintEnterDirectly =>
      'No fingerprint available. Enter immediately.';

  @override
  String get switchAccount => 'Switch account';

  @override
  String get mySubscriptionsTitle => 'My Subscriptions';

  @override
  String get evaluateAppTooltip => 'Rate App';

  @override
  String get logoutTooltip => 'Sign Out';

  @override
  String get totalMonthlySpend => 'Total Monthly Spend';

  @override
  String get newSubscriptionFab => 'New';

  @override
  String get syncingWithCloud => 'Syncing with the cloud...';

  @override
  String get noSubscriptionsTitle => 'No subscriptions registered';

  @override
  String get noSubscriptionsSubtitle =>
      'Tap \"New\" to add your first subscription in the cloud.';

  @override
  String subscriptionDeleted(String name) {
    return '$name deleted';
  }

  @override
  String get undoAction => 'Undo';

  @override
  String get newSubscriptionTitle => 'New Subscription';

  @override
  String get offlineSaveError => 'Could not create subscription while offline.';

  @override
  String get subscriptionNameLabel => 'e.g. ChatGPT';

  @override
  String get subscriptionNameRequired => 'Enter a name';

  @override
  String get monthlyCostLabel => 'Monthly cost (CLP)';

  @override
  String get monthlyCostRequired => 'Enter a cost';

  @override
  String get monthlyCostInvalidNumber => 'Numbers only';

  @override
  String get monthlyCostMustBePositive => 'Cost must be greater than 0';

  @override
  String get shareWithLabel => 'Share with (comma-separated names)';

  @override
  String get shareWithHint => 'e.g. Diego, Tobby, Gian';

  @override
  String get nextBillingDateLabel => 'Next billing date';

  @override
  String get saveSubscriptionButton => 'Save Subscription';

  @override
  String nextBillingWithDate(String date) {
    return 'Next billing: $date';
  }

  @override
  String get financialBreakdownTitle => 'Financial Breakdown';

  @override
  String get totalCostLabel => 'Total Cost';

  @override
  String get yourShareSplit => 'Your share (Split)';

  @override
  String get yourShareIndividual => 'Your share (Individual)';

  @override
  String sharedWithCount(int count) {
    return 'Shared with ($count)';
  }

  @override
  String shareBillingMessage(String name, String quota) {
    return 'Hi! The charge for $name has been generated. The split share is $quota per person.';
  }

  @override
  String shareBillingSubject(String name) {
    return '$name billing';
  }

  @override
  String get sendBillingNotificationButton => 'Send Billing Notification';

  @override
  String get personalUseSubscription => 'Personal use subscription';

  @override
  String get billingToday => 'Billing scheduled for today';

  @override
  String get billingTomorrow => 'Next billing tomorrow';

  @override
  String billingInDays(int days) {
    return 'Next billing in $days days';
  }

  @override
  String sharedCountBadge(int count) {
    return 'Shared ($count)';
  }

  @override
  String get evaluateAppTitle => 'Rate Application';

  @override
  String get rateAllQuestionsWarning =>
      'Please rate all questions before submitting.';

  @override
  String get evaluationFeedbackHeader => '📋 Evaluation Feedback - Merxsell';

  @override
  String evaluationScoreLine(int score) {
    return '⭐ Rating: $score/5';
  }

  @override
  String get evaluationCompletedTitle => 'Evaluation Completed!';

  @override
  String get evaluationCompletedBody =>
      'Thank you for answering the survey. These results will help us improve your experience in Merxsell.';

  @override
  String get evaluationShareSubject => 'User Evaluation Results';

  @override
  String get continueButton => 'Continue';

  @override
  String get evaluationIntro =>
      'Help us improve by rating your experience in the following areas.';

  @override
  String get submitEvaluationButton => 'Submit Evaluation';

  @override
  String evaluationLoadError(String error) {
    return 'Could not load survey: $error';
  }
}
