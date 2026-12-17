import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_so.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('so'),
  ];

  /// Brand name, not translated
  ///
  /// In en, this message translates to:
  /// **'GAARSI'**
  String get appTitle;

  /// Brand tagline
  ///
  /// In en, this message translates to:
  /// **'Smart Deliveries. Real-Time Tracking.'**
  String get tagline;

  /// Label of the language switch
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// Somali, written in Somali in both languages
  ///
  /// In en, this message translates to:
  /// **'Soomaali'**
  String get languageSomali;

  /// English, written in English in both languages
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Welcome: main button
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get welcomeLogin;

  /// Welcome: second button
  ///
  /// In en, this message translates to:
  /// **'Create a customer account'**
  String get welcomeRegister;

  /// Welcome: hint for drivers
  ///
  /// In en, this message translates to:
  /// **'Drivers: log in with the account your company gave you.'**
  String get welcomeDriverHint;

  /// Welcome: connection card title
  ///
  /// In en, this message translates to:
  /// **'Backend connection'**
  String get backendTitle;

  /// Connection check running
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get backendChecking;

  /// Connection OK
  ///
  /// In en, this message translates to:
  /// **'Connected - API v{version}'**
  String backendConnected(String version);

  /// API answered with a non-ok status
  ///
  /// In en, this message translates to:
  /// **'API reported \"{status}\"'**
  String backendReported(String status);

  /// Connection failed
  ///
  /// In en, this message translates to:
  /// **'Backend not reachable'**
  String get backendUnreachable;

  /// Retry the connection check
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkAgain;

  /// Login screen title
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginTitle;

  /// Login screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Customers and drivers use the same login.'**
  String get loginSubtitle;

  /// Phone field
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneLabel;

  /// Password field
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// Login button
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginSubmit;

  /// Link to registration
  ///
  /// In en, this message translates to:
  /// **'New customer? Create an account'**
  String get loginToRegister;

  /// Register screen title
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get registerTitle;

  /// Register screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Driver? Your company creates your account; use Log in.'**
  String get registerSubtitle;

  /// Full name field
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// Register button
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerSubmit;

  /// Link to login
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Log in'**
  String get registerToLogin;

  /// Change-password screen title
  ///
  /// In en, this message translates to:
  /// **'Set your own password'**
  String get changeTitle;

  /// Change-password screen subtitle
  ///
  /// In en, this message translates to:
  /// **'You signed in with a temporary password from your company. Choose a new one to continue.'**
  String get changeSubtitle;

  /// Current (temporary) password field
  ///
  /// In en, this message translates to:
  /// **'Temporary password'**
  String get currentTempLabel;

  /// New password field
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// Repeat password field
  ///
  /// In en, this message translates to:
  /// **'Repeat new password'**
  String get repeatPasswordLabel;

  /// Validation: the two new passwords differ
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDontMatch;

  /// Change-password button
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get changeSubmit;

  /// Log-out button
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// Title for company and platform accounts
  ///
  /// In en, this message translates to:
  /// **'Use the GAARSI web dashboard'**
  String get notSupportedTitle;

  /// Explanation for company and platform accounts
  ///
  /// In en, this message translates to:
  /// **'This app is for customers and drivers. Company and platform accounts sign in to the GAARSI web dashboard instead.'**
  String get notSupportedBody;

  /// Validation: empty field
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// Validation: password length
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordTooShort;

  /// Tooltip of the eye button
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// Tooltip of the eye button
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// Screen-reader label of a busy button
  ///
  /// In en, this message translates to:
  /// **'{label}, in progress'**
  String inProgress(String label);

  /// Unknown error
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No connection
  ///
  /// In en, this message translates to:
  /// **'Could not reach GAARSI. Check your connection and try again.'**
  String get errorNetwork;

  /// Wrong login
  ///
  /// In en, this message translates to:
  /// **'Phone number or password is incorrect.'**
  String get errorInvalidCredentials;

  /// Registration with a used phone number
  ///
  /// In en, this message translates to:
  /// **'This phone number already has an account. Log in instead.'**
  String get errorPhoneInUse;

  /// Rate limited
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a few minutes and try again.'**
  String get errorRateLimited;

  /// Server rejected the input
  ///
  /// In en, this message translates to:
  /// **'Some details are not valid. Check them and try again.'**
  String get errorValidation;

  /// Company pending or suspended
  ///
  /// In en, this message translates to:
  /// **'Your company account is not active yet. Contact your company.'**
  String get errorCompanyInactive;

  /// Session expired or revoked
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please log in again.'**
  String get errorSessionEnded;

  /// Forbidden
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this.'**
  String get errorForbidden;

  /// Customer tab
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Customer tab
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get navDeliveries;

  /// Profile tab
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// Driver tab
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get navAssignments;

  /// Company (or companies) the driver works for
  ///
  /// In en, this message translates to:
  /// **'Driver for {companies}'**
  String driverFor(String companies);

  /// Screen-reader label of a status pill
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String statusLabel(String status);

  /// Delivery status
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// Delivery status
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get statusAssigned;

  /// Delivery status
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get statusAccepted;

  /// Delivery status
  ///
  /// In en, this message translates to:
  /// **'Picked up'**
  String get statusPickedUp;

  /// Delivery status
  ///
  /// In en, this message translates to:
  /// **'In transit'**
  String get statusInTransit;

  /// Delivery status
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get statusDelivered;

  /// Delivery status
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// Delivery status
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// App bar title of the driver shell
  ///
  /// In en, this message translates to:
  /// **'GAARSI Driver'**
  String get driverAppBar;

  /// Greeting at the top of the customer and driver home screens
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String greeting(String name);

  /// Home screen line under the greeting
  ///
  /// In en, this message translates to:
  /// **'Send a parcel or follow one that is on its way.'**
  String get customerHomeSubtitle;

  /// Button that starts creating a delivery
  ///
  /// In en, this message translates to:
  /// **'New delivery'**
  String get newDelivery;

  /// Home screen section heading
  ///
  /// In en, this message translates to:
  /// **'Active deliveries'**
  String get activeDeliveries;

  /// Deliveries tab heading
  ///
  /// In en, this message translates to:
  /// **'Your deliveries'**
  String get allDeliveries;

  /// Loading state of a delivery list
  ///
  /// In en, this message translates to:
  /// **'Loading your deliveries...'**
  String get deliveriesLoading;

  /// Error state of a delivery list
  ///
  /// In en, this message translates to:
  /// **'Could not load your deliveries.'**
  String get deliveriesLoadFailed;

  /// Retry button
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// Empty state title on the home screen
  ///
  /// In en, this message translates to:
  /// **'No active deliveries'**
  String get noActiveDeliveries;

  /// Empty state text on the home screen
  ///
  /// In en, this message translates to:
  /// **'When you send a parcel, you can follow it here.'**
  String get noActiveDeliveriesBody;

  /// Empty state title on the Deliveries tab
  ///
  /// In en, this message translates to:
  /// **'No deliveries yet'**
  String get noDeliveries;

  /// Empty state text on the Deliveries tab
  ///
  /// In en, this message translates to:
  /// **'Your current and past deliveries will appear here.'**
  String get noDeliveriesBody;

  /// Screen reader label of a delivery card
  ///
  /// In en, this message translates to:
  /// **'Delivery {code}, {status}, from {from} to {to}'**
  String deliveryCardLabel(String code, String status, String from, String to);

  /// Label before the pickup place
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get deliveryFrom;

  /// Label before the destination
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get deliveryTo;

  /// Driver status title when online
  ///
  /// In en, this message translates to:
  /// **'You are online'**
  String get availabilityOnline;

  /// Driver status text when online
  ///
  /// In en, this message translates to:
  /// **'Your company can send you new jobs.'**
  String get availabilityOnlineBody;

  /// Driver status title when offline
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get availabilityOffline;

  /// Driver status text when offline
  ///
  /// In en, this message translates to:
  /// **'Go online to receive new jobs.'**
  String get availabilityOfflineBody;

  /// Screen reader label of the online/offline switch
  ///
  /// In en, this message translates to:
  /// **'Available for jobs'**
  String get availabilitySwitch;

  /// Shown when going online or offline fails
  ///
  /// In en, this message translates to:
  /// **'Could not change your status. {reason}'**
  String availabilityFailed(String reason);

  /// Driver home section heading
  ///
  /// In en, this message translates to:
  /// **'Today\'s jobs'**
  String get todaysJobs;

  /// Loading state of the job list
  ///
  /// In en, this message translates to:
  /// **'Loading your jobs...'**
  String get jobsLoading;

  /// Error state of the job list
  ///
  /// In en, this message translates to:
  /// **'Could not load your jobs.'**
  String get jobsLoadFailed;

  /// Empty job list title
  ///
  /// In en, this message translates to:
  /// **'No jobs right now'**
  String get noJobs;

  /// Empty job list text while online
  ///
  /// In en, this message translates to:
  /// **'New jobs from your company will appear here.'**
  String get noJobsOnlineBody;

  /// Empty job list text while offline
  ///
  /// In en, this message translates to:
  /// **'Go online to start receiving jobs.'**
  String get noJobsOfflineBody;

  /// Progress above each step of the delivery form
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String stepOf(int current, int total);

  /// Title of step 1
  ///
  /// In en, this message translates to:
  /// **'Choose a company'**
  String get stepCompany;

  /// Title of step 2
  ///
  /// In en, this message translates to:
  /// **'Pickup and destination'**
  String get stepPlaces;

  /// Title of step 3
  ///
  /// In en, this message translates to:
  /// **'Recipient and parcel'**
  String get stepParcel;

  /// Button: previous step
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Button: next step
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// Button on the last step: open the review
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewAction;

  /// Loading state of the company list
  ///
  /// In en, this message translates to:
  /// **'Loading companies...'**
  String get companiesLoading;

  /// Error state of the company list
  ///
  /// In en, this message translates to:
  /// **'Could not load the companies.'**
  String get companiesLoadFailed;

  /// Empty company list title
  ///
  /// In en, this message translates to:
  /// **'No company is available right now'**
  String get noCompanies;

  /// Empty company list text
  ///
  /// In en, this message translates to:
  /// **'Companies appear here when they serve your area. Please try again later.'**
  String get noCompaniesBody;

  /// Validation: no company chosen
  ///
  /// In en, this message translates to:
  /// **'Choose a company to continue.'**
  String get companyRequired;

  /// Where the parcel is collected
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickup;

  /// Where the parcel goes
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destination;

  /// Button: open the map picker
  ///
  /// In en, this message translates to:
  /// **'Pick on map'**
  String get pickOnMap;

  /// Button and sheet title: saved places
  ///
  /// In en, this message translates to:
  /// **'Saved places'**
  String get savedPlaces;

  /// A place chosen on the map (not a saved place)
  ///
  /// In en, this message translates to:
  /// **'Pin on the map'**
  String get pinOnMap;

  /// Tooltip: remove the chosen map pin
  ///
  /// In en, this message translates to:
  /// **'Remove the pin'**
  String get removePin;

  /// Button and dialog title: save the pin as a saved place
  ///
  /// In en, this message translates to:
  /// **'Save this place'**
  String get saveThisPlace;

  /// Field: describe the place in words
  ///
  /// In en, this message translates to:
  /// **'Landmark or description'**
  String get landmarkLabel;

  /// Example inside the landmark field
  ///
  /// In en, this message translates to:
  /// **'For example: behind the central market, blue gate'**
  String get landmarkHint;

  /// Validation: no pin and no description
  ///
  /// In en, this message translates to:
  /// **'Pick a spot on the map, choose a saved place or describe the place.'**
  String get placeRequired;

  /// Validation: description too short
  ///
  /// In en, this message translates to:
  /// **'Describe the place in a few more words.'**
  String get landmarkTooShort;

  /// Validation: same pin twice
  ///
  /// In en, this message translates to:
  /// **'Pickup and destination cannot be the same place.'**
  String get samePlace;

  /// Instructions above the map picker
  ///
  /// In en, this message translates to:
  /// **'Move the map until the pin is on the right spot, or tap the spot.'**
  String get mapPickerHint;

  /// Button: confirm the map pin
  ///
  /// In en, this message translates to:
  /// **'Use this spot'**
  String get useThisSpot;

  /// Error state of the saved places sheet
  ///
  /// In en, this message translates to:
  /// **'Could not load your saved places.'**
  String get savedPlacesFailed;

  /// Empty saved places title
  ///
  /// In en, this message translates to:
  /// **'No saved places yet'**
  String get noSavedPlaces;

  /// Empty saved places text
  ///
  /// In en, this message translates to:
  /// **'Pick a spot on the map, then choose Save this place.'**
  String get noSavedPlacesBody;

  /// Field: saved place name
  ///
  /// In en, this message translates to:
  /// **'Name of the place'**
  String get placeLabel;

  /// Example inside the place name field
  ///
  /// In en, this message translates to:
  /// **'For example: Home, Shop'**
  String get placeLabelHint;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Shown after saving a place
  ///
  /// In en, this message translates to:
  /// **'Saved as {label}.'**
  String placeSaved(String label);

  /// Shown when saving a place fails
  ///
  /// In en, this message translates to:
  /// **'Could not save the place. {reason}'**
  String placeSaveFailed(String reason);

  /// Field
  ///
  /// In en, this message translates to:
  /// **'Recipient\'s name'**
  String get recipientName;

  /// Field
  ///
  /// In en, this message translates to:
  /// **'Recipient\'s phone number'**
  String get recipientPhone;

  /// Validation: bad phone number
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number with 7 to 15 digits, for example +252 63 4000001.'**
  String get phoneInvalid;

  /// Field: parcel description
  ///
  /// In en, this message translates to:
  /// **'What are you sending?'**
  String get parcelDescription;

  /// Example inside the parcel field
  ///
  /// In en, this message translates to:
  /// **'For example: documents, a small box of clothes'**
  String get parcelHint;

  /// Heading of the size choice
  ///
  /// In en, this message translates to:
  /// **'Parcel size'**
  String get parcelSize;

  /// Parcel size
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get sizeSmall;

  /// What small means
  ///
  /// In en, this message translates to:
  /// **'Fits in a bag'**
  String get sizeSmallHint;

  /// Parcel size
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get sizeMedium;

  /// What medium means
  ///
  /// In en, this message translates to:
  /// **'A box one person can carry'**
  String get sizeMediumHint;

  /// Parcel size
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get sizeLarge;

  /// What large means
  ///
  /// In en, this message translates to:
  /// **'Needs two people or a vehicle'**
  String get sizeLargeHint;

  /// Validation: no size chosen
  ///
  /// In en, this message translates to:
  /// **'Choose a parcel size.'**
  String get sizeRequired;

  /// Field
  ///
  /// In en, this message translates to:
  /// **'Notes for the driver (optional)'**
  String get notesLabel;

  /// Validation: text too long
  ///
  /// In en, this message translates to:
  /// **'Too long: {max} characters at most.'**
  String tooLong(int max);

  /// Review screen title
  ///
  /// In en, this message translates to:
  /// **'Check your request'**
  String get reviewTitle;

  /// Review row label
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get reviewCompany;

  /// Review row label
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get reviewRecipient;

  /// Review row label
  ///
  /// In en, this message translates to:
  /// **'Parcel'**
  String get reviewParcel;

  /// Review row label
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get reviewNotes;

  /// Note on the review screen while sending is not built
  ///
  /// In en, this message translates to:
  /// **'The fee from the company and sending your request arrive in the next update.'**
  String get reviewNextUpdate;

  /// Button on the review screen
  ///
  /// In en, this message translates to:
  /// **'Back to edit'**
  String get editRequest;

  /// Profile: role line for a customer
  ///
  /// In en, this message translates to:
  /// **'Customer account'**
  String get roleCustomer;

  /// Profile: drivers' name and phone are managed by their company
  ///
  /// In en, this message translates to:
  /// **'To change your name or phone number, ask your company.'**
  String get driverContactNote;

  /// Profile: driver's vehicle section heading
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get vehicleTitle;

  /// Field and row label: kind of vehicle
  ///
  /// In en, this message translates to:
  /// **'Vehicle type'**
  String get vehicleTypeLabel;

  /// Hint for the vehicle type field
  ///
  /// In en, this message translates to:
  /// **'For example: motorbike or Probox'**
  String get vehicleTypeHint;

  /// Field and row label: vehicle plate number
  ///
  /// In en, this message translates to:
  /// **'Plate number'**
  String get plateLabel;

  /// Helper under the plate field
  ///
  /// In en, this message translates to:
  /// **'Leave empty if your vehicle has no plate.'**
  String get plateHint;

  /// Shown when the driver has no plate number saved
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get plateNotSet;

  /// Profile: vehicle details are loading
  ///
  /// In en, this message translates to:
  /// **'Loading your vehicle…'**
  String get vehicleLoading;

  /// Profile: vehicle details failed to load
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your vehicle.'**
  String get vehicleLoadFailed;

  /// Button and screen title to edit vehicle details
  ///
  /// In en, this message translates to:
  /// **'Edit vehicle'**
  String get editVehicle;

  /// Snackbar after saving vehicle details
  ///
  /// In en, this message translates to:
  /// **'Vehicle details saved.'**
  String get vehicleSaved;

  /// Validation: text too short
  ///
  /// In en, this message translates to:
  /// **'Too short: at least {min} characters.'**
  String tooShort(int min);

  /// Title of the log-out confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logOutConfirmTitle;

  /// Body of the log-out confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'You will need your phone number and password to log in again.'**
  String get logOutConfirmBody;

  /// Driver bottom navigation: delivery history tab
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// Driver history screen heading
  ///
  /// In en, this message translates to:
  /// **'Delivery history'**
  String get historyTitle;

  /// Label of the history search field
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchLabel;

  /// Hint in the history search field
  ///
  /// In en, this message translates to:
  /// **'Tracking code, place or recipient'**
  String get historySearchHint;

  /// Status filter chip showing every status
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// History: nothing matches the filter or search
  ///
  /// In en, this message translates to:
  /// **'No deliveries match'**
  String get noMatches;

  /// History: help when nothing matches
  ///
  /// In en, this message translates to:
  /// **'Try another status or search.'**
  String get noMatchesBody;

  /// Button that removes the status filter and search
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// Driver history: empty state title
  ///
  /// In en, this message translates to:
  /// **'No deliveries yet'**
  String get noDriverHistory;

  /// Driver history: empty state body
  ///
  /// In en, this message translates to:
  /// **'Deliveries assigned to you will be listed here.'**
  String get noDriverHistoryBody;

  /// History: the next page is loading
  ///
  /// In en, this message translates to:
  /// **'Loading more…'**
  String get historyLoadingMore;

  /// History: the next page failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more deliveries.'**
  String get historyMoreFailed;

  /// History: shown under the last page
  ///
  /// In en, this message translates to:
  /// **'That\'s every delivery.'**
  String get historyEnd;

  /// Accessibility label of the status filter chips
  ///
  /// In en, this message translates to:
  /// **'Filter by status'**
  String get filterByStatus;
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
      <String>['en', 'so'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'so':
      return AppLocalizationsSo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
