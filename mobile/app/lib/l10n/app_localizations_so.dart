// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Somali (`so`).
class AppLocalizationsSo extends AppLocalizations {
  AppLocalizationsSo([String locale = 'so']) : super(locale);

  @override
  String get appTitle => 'GAARSI';

  @override
  String get tagline => 'Gaarsiin Casri ah. La-socod Toos ah.';

  @override
  String get languageLabel => 'Luqadda';

  @override
  String get languageSomali => 'Soomaali';

  @override
  String get languageEnglish => 'English';

  @override
  String get welcomeLogin => 'Soo gal';

  @override
  String get welcomeRegister => 'Samee akoon macmiil';

  @override
  String get welcomeDriverHint =>
      'Darawalada: ku soo gal akoonka shirkaddaadu ku siisay.';

  @override
  String get backendTitle => 'Xiriirka server-ka';

  @override
  String get backendChecking => 'Waa la hubinayaa...';

  @override
  String backendConnected(String version) {
    return 'Waa ku xiran yahay - API v$version';
  }

  @override
  String backendReported(String status) {
    return 'API-gu wuxuu sheegay \"$status\"';
  }

  @override
  String get backendUnreachable => 'Server-ka lama gaari karo';

  @override
  String get checkAgain => 'Hubi mar kale';

  @override
  String get loginTitle => 'Soo gal';

  @override
  String get loginSubtitle =>
      'Macaamiisha iyo darawaladu waxay isticmaalaan isku meel lagu soo galo.';

  @override
  String get phoneLabel => 'Lambarka taleefanka';

  @override
  String get passwordLabel => 'Erayga sirta ah';

  @override
  String get loginSubmit => 'Soo gal';

  @override
  String get loginToRegister => 'Macmiil cusub? Samee akoon';

  @override
  String get registerTitle => 'Samee akoonkaaga';

  @override
  String get registerSubtitle =>
      'Darawal ma tahay? Shirkaddaada ayaa akoonkaaga samaysa; isticmaal Soo gal.';

  @override
  String get fullNameLabel => 'Magaca oo buuxa';

  @override
  String get registerSubmit => 'Samee akoon';

  @override
  String get registerToLogin => 'Akoon ma leedahay? Soo gal';

  @override
  String get changeTitle => 'Dooro eray sir ah oo adiga kuu gaar ah';

  @override
  String get changeSubtitle =>
      'Waxaad ku soo gashay eray sir ah oo ku meel gaar ah oo shirkaddaadu ku siisay. Dooro mid cusub si aad u sii wadato.';

  @override
  String get currentTempLabel => 'Erayga sirta ah ee ku meel gaarka ah';

  @override
  String get newPasswordLabel => 'Erayga sirta ah ee cusub';

  @override
  String get repeatPasswordLabel => 'Ku celi erayga sirta ah ee cusub';

  @override
  String get passwordsDontMatch => 'Erayada sirta ahi isma mid aha';

  @override
  String get changeSubmit => 'Kaydi oo sii wad';

  @override
  String get logOut => 'Ka bax';

  @override
  String get notSupportedTitle => 'Isticmaal bogga GAARSI ee webka';

  @override
  String get notSupportedBody =>
      'App-kan waxaa loogu talagalay macaamiisha iyo darawalada. Akoonnada shirkadaha iyo maamulka waxay ka galaan bogga GAARSI ee webka.';

  @override
  String get required => 'Waa loo baahan yahay';

  @override
  String get passwordTooShort => 'Ugu yaraan 8 xaraf';

  @override
  String get showPassword => 'Muuji erayga sirta ah';

  @override
  String get hidePassword => 'Qari erayga sirta ah';

  @override
  String inProgress(String label) {
    return '$label, wuu socdaa';
  }

  @override
  String get errorGeneric => 'Wax baa khaldamay. Fadlan mar kale isku day.';

  @override
  String get errorNetwork =>
      'GAARSI lama gaari karo. Hubi internet-kaaga oo mar kale isku day.';

  @override
  String get errorInvalidCredentials =>
      'Lambarka taleefanka ama erayga sirta ah waa khalad.';

  @override
  String get errorPhoneInUse =>
      'Lambarkan taleefanka akoon baa hore loogu sameeyay. Soo gal.';

  @override
  String get errorRateLimited =>
      'Isku day aad u badan. Sug dhowr daqiiqo, kadibna mar kale isku day.';

  @override
  String get errorValidation =>
      'Xogta qaar sax ma aha. Hubi oo mar kale isku day.';

  @override
  String get errorCompanyInactive =>
      'Akoonka shirkaddaadu weli ma shaqaynayo. La xiriir shirkaddaada.';

  @override
  String get errorSessionEnded =>
      'Fadhigaagu wuu dhammaaday. Fadlan mar kale soo gal.';

  @override
  String get errorForbidden => 'Uma lihid fasax aad tan ku gasho.';

  @override
  String get navHome => 'Hoyga';

  @override
  String get navDeliveries => 'Gaarsiinta';

  @override
  String get navProfile => 'Xogtayda';

  @override
  String get navAssignments => 'Hawlaha';

  @override
  String get customerHomeSoon =>
      'Halkan ka samee oo kala soco gaarsiinta (dhowaan).';

  @override
  String get customerHistorySoon =>
      'Taariikhda gaarsiintaadu halkan ayay ka soo muuqan doontaa.';

  @override
  String get driverSoon =>
      'Halkan ka shaqo bilow oo ka hel hawlaha gaarsiinta (dhowaan).';

  @override
  String driverFor(String companies) {
    return 'Darawalka $companies';
  }

  @override
  String statusLabel(String status) {
    return 'Xaalad: $status';
  }

  @override
  String get statusPending => 'Sugaya';

  @override
  String get statusAssigned => 'La qoondeeyay';

  @override
  String get statusAccepted => 'La aqbalay';

  @override
  String get statusPickedUp => 'La qaaday';

  @override
  String get statusInTransit => 'Waddada ku jira';

  @override
  String get statusDelivered => 'La gaarsiiyay';

  @override
  String get statusFailed => 'Ma suurtagelin';

  @override
  String get statusCancelled => 'La joojiyay';

  @override
  String get driverAppBar => 'GAARSI Darawal';
}
