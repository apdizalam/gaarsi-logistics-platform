// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'GAARSI';

  @override
  String get tagline => 'Smart Deliveries. Real-Time Tracking.';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSomali => 'Soomaali';

  @override
  String get languageEnglish => 'English';

  @override
  String get welcomeLogin => 'Log in';

  @override
  String get welcomeRegister => 'Create a customer account';

  @override
  String get welcomeDriverHint =>
      'Drivers: log in with the account your company gave you.';

  @override
  String get backendTitle => 'Backend connection';

  @override
  String get backendChecking => 'Checking...';

  @override
  String backendConnected(String version) {
    return 'Connected - API v$version';
  }

  @override
  String backendReported(String status) {
    return 'API reported \"$status\"';
  }

  @override
  String get backendUnreachable => 'Backend not reachable';

  @override
  String get checkAgain => 'Check again';

  @override
  String get loginTitle => 'Log in';

  @override
  String get loginSubtitle => 'Customers and drivers use the same login.';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get passwordLabel => 'Password';

  @override
  String get loginSubmit => 'Log in';

  @override
  String get loginToRegister => 'New customer? Create an account';

  @override
  String get registerTitle => 'Create your account';

  @override
  String get registerSubtitle =>
      'Driver? Your company creates your account; use Log in.';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get registerSubmit => 'Create account';

  @override
  String get registerToLogin => 'Already have an account? Log in';

  @override
  String get changeTitle => 'Set your own password';

  @override
  String get changeSubtitle =>
      'You signed in with a temporary password from your company. Choose a new one to continue.';

  @override
  String get currentTempLabel => 'Temporary password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get repeatPasswordLabel => 'Repeat new password';

  @override
  String get passwordsDontMatch => 'Passwords do not match';

  @override
  String get changeSubmit => 'Save and continue';

  @override
  String get logOut => 'Log out';

  @override
  String get notSupportedTitle => 'Use the GAARSI web dashboard';

  @override
  String get notSupportedBody =>
      'This app is for customers and drivers. Company and platform accounts sign in to the GAARSI web dashboard instead.';

  @override
  String get required => 'Required';

  @override
  String get passwordTooShort => 'At least 8 characters';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String inProgress(String label) {
    return '$label, in progress';
  }

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorNetwork =>
      'Could not reach GAARSI. Check your connection and try again.';

  @override
  String get errorInvalidCredentials =>
      'Phone number or password is incorrect.';

  @override
  String get errorPhoneInUse =>
      'This phone number already has an account. Log in instead.';

  @override
  String get errorRateLimited =>
      'Too many attempts. Wait a few minutes and try again.';

  @override
  String get errorValidation =>
      'Some details are not valid. Check them and try again.';

  @override
  String get errorCompanyInactive =>
      'Your company account is not active yet. Contact your company.';

  @override
  String get errorSessionEnded =>
      'Your session has ended. Please log in again.';

  @override
  String get errorForbidden => 'You do not have access to this.';

  @override
  String get navHome => 'Home';

  @override
  String get navDeliveries => 'Deliveries';

  @override
  String get navProfile => 'Profile';

  @override
  String get navAssignments => 'Assignments';

  @override
  String driverFor(String companies) {
    return 'Driver for $companies';
  }

  @override
  String statusLabel(String status) {
    return 'Status: $status';
  }

  @override
  String get statusPending => 'Pending';

  @override
  String get statusAssigned => 'Assigned';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusPickedUp => 'Picked up';

  @override
  String get statusInTransit => 'In transit';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get driverAppBar => 'GAARSI Driver';

  @override
  String greeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get customerHomeSubtitle =>
      'Send a parcel or follow one that is on its way.';

  @override
  String get newDelivery => 'New delivery';

  @override
  String get newDeliverySoon =>
      'Creating deliveries arrives in the next update.';

  @override
  String get activeDeliveries => 'Active deliveries';

  @override
  String get allDeliveries => 'Your deliveries';

  @override
  String get deliveriesLoading => 'Loading your deliveries...';

  @override
  String get deliveriesLoadFailed => 'Could not load your deliveries.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get noActiveDeliveries => 'No active deliveries';

  @override
  String get noActiveDeliveriesBody =>
      'When you send a parcel, you can follow it here.';

  @override
  String get noDeliveries => 'No deliveries yet';

  @override
  String get noDeliveriesBody =>
      'Your current and past deliveries will appear here.';

  @override
  String deliveryCardLabel(String code, String status, String from, String to) {
    return 'Delivery $code, $status, from $from to $to';
  }

  @override
  String get deliveryFrom => 'From';

  @override
  String get deliveryTo => 'To';

  @override
  String get availabilityOnline => 'You are online';

  @override
  String get availabilityOnlineBody => 'Your company can send you new jobs.';

  @override
  String get availabilityOffline => 'You are offline';

  @override
  String get availabilityOfflineBody => 'Go online to receive new jobs.';

  @override
  String get availabilitySwitch => 'Available for jobs';

  @override
  String availabilityFailed(String reason) {
    return 'Could not change your status. $reason';
  }

  @override
  String get todaysJobs => 'Today\'s jobs';

  @override
  String get jobsLoading => 'Loading your jobs...';

  @override
  String get jobsLoadFailed => 'Could not load your jobs.';

  @override
  String get noJobs => 'No jobs right now';

  @override
  String get noJobsOnlineBody => 'New jobs from your company will appear here.';

  @override
  String get noJobsOfflineBody => 'Go online to start receiving jobs.';
}
