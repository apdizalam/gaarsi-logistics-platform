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

  @override
  String greeting(String name) {
    return 'Soo dhawoow, $name';
  }

  @override
  String get customerHomeSubtitle => 'Dir xirmo ama la soco mid jidka ku jira.';

  @override
  String get newDelivery => 'Gaarsiin cusub';

  @override
  String get newDeliverySoon =>
      'Samaynta gaarsiinta waxay imanaysaa cusboonaysiinta xigta.';

  @override
  String get activeDeliveries => 'Gaarsiinta socota';

  @override
  String get allDeliveries => 'Gaarsiintaada';

  @override
  String get deliveriesLoading => 'Gaarsiintaada waa la soo rarayaa...';

  @override
  String get deliveriesLoadFailed => 'Lama soo rari karin gaarsiintaada.';

  @override
  String get tryAgain => 'Isku day mar kale';

  @override
  String get noActiveDeliveries => 'Ma jiro gaarsiin socota';

  @override
  String get noActiveDeliveriesBody =>
      'Markaad xirmo dirto, halkan ayaad kala socon kartaa.';

  @override
  String get noDeliveries => 'Weli gaarsiin ma jirto';

  @override
  String get noDeliveriesBody =>
      'Gaarsiintaada hadda iyo kuwii hore halkan ayay ka muuqan doonaan.';

  @override
  String deliveryCardLabel(String code, String status, String from, String to) {
    return 'Gaarsiin $code, $status, laga bilaabo $from ilaa $to';
  }

  @override
  String get deliveryFrom => 'Ka';

  @override
  String get deliveryTo => 'Ku';

  @override
  String get availabilityOnline => 'Waad khadka ku jirtaa';

  @override
  String get availabilityOnlineBody =>
      'Shirkaddaadu way kuu soo diri kartaa shaqooyin cusub.';

  @override
  String get availabilityOffline => 'Khadka kama jirtid';

  @override
  String get availabilityOfflineBody =>
      'Khadka gal si aad shaqooyin cusub u hesho.';

  @override
  String get availabilitySwitch => 'Diyaar u ah shaqooyin';

  @override
  String availabilityFailed(String reason) {
    return 'Xaaladdaada lama beddeli karin. $reason';
  }

  @override
  String get todaysJobs => 'Shaqooyinka maanta';

  @override
  String get jobsLoading => 'Shaqooyinkaaga waa la soo rarayaa...';

  @override
  String get jobsLoadFailed => 'Lama soo rari karin shaqooyinkaaga.';

  @override
  String get noJobs => 'Hadda shaqo ma jirto';

  @override
  String get noJobsOnlineBody =>
      'Shaqooyinka cusub ee shirkaddaadu halkan ayay ka soo muuqan doonaan.';

  @override
  String get noJobsOfflineBody =>
      'Khadka gal si aad u bilowdo helitaanka shaqooyinka.';
}
