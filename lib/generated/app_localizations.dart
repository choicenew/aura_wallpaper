import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @cloudSync.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync'**
  String get cloudSync;

  /// No description provided for @syncStatus.
  ///
  /// In en, this message translates to:
  /// **'Sync Status'**
  String get syncStatus;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @disconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get disconnected;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncing;

  /// No description provided for @syncComplete.
  ///
  /// In en, this message translates to:
  /// **'Sync Complete'**
  String get syncComplete;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync Failed'**
  String get syncFailed;

  /// No description provided for @lastSyncTime.
  ///
  /// In en, this message translates to:
  /// **'Last Sync: {time}'**
  String lastSyncTime(Object time);

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get syncNow;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get exportData;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import Data'**
  String get importData;

  /// No description provided for @selectFile.
  ///
  /// In en, this message translates to:
  /// **'Select File'**
  String get selectFile;

  /// No description provided for @selectDestination.
  ///
  /// In en, this message translates to:
  /// **'Select Destination'**
  String get selectDestination;

  /// No description provided for @exportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Export successful: {path}'**
  String exportSuccess(Object path);

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailed(Object error);

  /// No description provided for @importSuccess.
  ///
  /// In en, this message translates to:
  /// **'Import successful'**
  String get importSuccess;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String importFailed(Object error);

  /// No description provided for @localBackup.
  ///
  /// In en, this message translates to:
  /// **'Local Backup'**
  String get localBackup;

  /// No description provided for @cloudBackup.
  ///
  /// In en, this message translates to:
  /// **'Cloud Backup'**
  String get cloudBackup;

  /// No description provided for @backupAll.
  ///
  /// In en, this message translates to:
  /// **'Backup All'**
  String get backupAll;

  /// No description provided for @restoreAll.
  ///
  /// In en, this message translates to:
  /// **'Restore All'**
  String get restoreAll;

  /// No description provided for @backupRules.
  ///
  /// In en, this message translates to:
  /// **'Backup Rules'**
  String get backupRules;

  /// No description provided for @restoreRules.
  ///
  /// In en, this message translates to:
  /// **'Restore Rules'**
  String get restoreRules;

  /// No description provided for @backupSettings.
  ///
  /// In en, this message translates to:
  /// **'Backup Settings'**
  String get backupSettings;

  /// No description provided for @restoreSettings.
  ///
  /// In en, this message translates to:
  /// **'Restore Settings'**
  String get restoreSettings;

  /// No description provided for @encryption.
  ///
  /// In en, this message translates to:
  /// **'Encryption'**
  String get encryption;

  /// No description provided for @encryptionEnabled.
  ///
  /// In en, this message translates to:
  /// **'Encryption Enabled'**
  String get encryptionEnabled;

  /// No description provided for @encryptionDisabled.
  ///
  /// In en, this message translates to:
  /// **'Encryption Disabled'**
  String get encryptionDisabled;

  /// No description provided for @setPassword.
  ///
  /// In en, this message translates to:
  /// **'Set Password'**
  String get setPassword;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter Password'**
  String get enterPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordMismatch;

  /// No description provided for @invalidPassword.
  ///
  /// In en, this message translates to:
  /// **'Invalid password'**
  String get invalidPassword;

  /// No description provided for @backupImages.
  ///
  /// In en, this message translates to:
  /// **'Backup Images'**
  String get backupImages;

  /// No description provided for @selectCollection.
  ///
  /// In en, this message translates to:
  /// **'Select Collection'**
  String get selectCollection;

  /// No description provided for @imagesBackedUp.
  ///
  /// In en, this message translates to:
  /// **'Images backed up: {count}'**
  String imagesBackedUp(Object count);

  /// No description provided for @backupDatabase.
  ///
  /// In en, this message translates to:
  /// **'Backup Database'**
  String get backupDatabase;

  /// No description provided for @cloudSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync Settings'**
  String get cloudSyncTitle;

  /// No description provided for @cloudSyncService.
  ///
  /// In en, this message translates to:
  /// **'Cloud Service Configuration'**
  String get cloudSyncService;

  /// No description provided for @webDAVConfigTitle.
  ///
  /// In en, this message translates to:
  /// **'WebDAV Configuration'**
  String get webDAVConfigTitle;

  /// No description provided for @serverAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Server Address'**
  String get serverAddressLabel;

  /// No description provided for @enterWebDAVServerAddressHint.
  ///
  /// In en, this message translates to:
  /// **'https://dav.example.com'**
  String get enterWebDAVServerAddressHint;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// No description provided for @enterWebDAVUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter username'**
  String get enterWebDAVUsernameHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @enterWebDAVPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get enterWebDAVPasswordHint;

  /// No description provided for @syncFolderNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Sync Folder Name'**
  String get syncFolderNameLabel;

  /// No description provided for @enterSyncFolderNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter folder name'**
  String get enterSyncFolderNameHint;

  /// No description provided for @testConnectionButton.
  ///
  /// In en, this message translates to:
  /// **'Test Connection'**
  String get testConnectionButton;

  /// No description provided for @connectionSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Connection Successful'**
  String get connectionSuccessMessage;

  /// No description provided for @connectionFailedCheckCredentialsMessage.
  ///
  /// In en, this message translates to:
  /// **'Connection failed. Please check credentials.'**
  String get connectionFailedCheckCredentialsMessage;

  /// No description provided for @connectionFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get connectionFailedMessage;

  /// No description provided for @oneDriveConfigTitle.
  ///
  /// In en, this message translates to:
  /// **'OneDrive Configuration'**
  String get oneDriveConfigTitle;

  /// No description provided for @oneDriveAuthDescription.
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync with OneDrive'**
  String get oneDriveAuthDescription;

  /// No description provided for @authorizeLoginButton.
  ///
  /// In en, this message translates to:
  /// **'Authorize Login'**
  String get authorizeLoginButton;

  /// No description provided for @authorizationSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Authorization Successful'**
  String get authorizationSuccessMessage;

  /// No description provided for @authorizationFailedCheckCredentialsMessage.
  ///
  /// In en, this message translates to:
  /// **'Authorization failed.'**
  String get authorizationFailedCheckCredentialsMessage;

  /// No description provided for @authorizationFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Authorization failed'**
  String get authorizationFailedMessage;

  /// No description provided for @googleDriveConfigTitle.
  ///
  /// In en, this message translates to:
  /// **'Google Drive Configuration'**
  String get googleDriveConfigTitle;

  /// No description provided for @googleDriveAuthDescription.
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync with Google Drive'**
  String get googleDriveAuthDescription;

  /// No description provided for @allServicesStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'All Services Status'**
  String get allServicesStatusTitle;

  /// No description provided for @allServicesStatusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Overview of all configured services'**
  String get allServicesStatusSubtitle;

  /// No description provided for @loadStatusFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Failed to load status'**
  String get loadStatusFailedMessage;

  /// No description provided for @connectedStatus.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connectedStatus;

  /// No description provided for @disconnectedStatus.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get disconnectedStatus;

  /// No description provided for @noneServiceType.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noneServiceType;

  /// No description provided for @autoSyncLabel.
  ///
  /// In en, this message translates to:
  /// **'Auto Sync'**
  String get autoSyncLabel;

  /// No description provided for @enabledStatus.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabledStatus;

  /// No description provided for @disabledStatus.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabledStatus;

  /// No description provided for @syncNowButton.
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get syncNowButton;

  /// No description provided for @disconnectButton.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnectButton;

  /// No description provided for @noActiveCloudSyncServiceMessage.
  ///
  /// In en, this message translates to:
  /// **'No active cloud sync service selected.'**
  String get noActiveCloudSyncServiceMessage;

  /// No description provided for @syncSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Sync completed successfully.'**
  String get syncSuccessMessage;

  /// No description provided for @syncStatusUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Sync status updated.'**
  String get syncStatusUpdatedMessage;

  /// No description provided for @disconnectFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Failed to disconnect'**
  String get disconnectFailedMessage;

  /// No description provided for @disconnectedMessage.
  ///
  /// In en, this message translates to:
  /// **'Disconnected successfully'**
  String get disconnectedMessage;

  /// No description provided for @serviceTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Service Type'**
  String get serviceTypeLabel;

  /// No description provided for @syncStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Status'**
  String get syncStatusTitle;

  /// No description provided for @connectionStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Connection Status'**
  String get connectionStatusLabel;

  /// No description provided for @languageSettings.
  ///
  /// In en, this message translates to:
  /// **'Language Settings'**
  String get languageSettings;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @currentLanguage.
  ///
  /// In en, this message translates to:
  /// **'Current Language'**
  String get currentLanguage;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @failedToLoadLanguageSettings.
  ///
  /// In en, this message translates to:
  /// **'Failed to load language settings: {error}'**
  String failedToLoadLanguageSettings(String error);

  /// No description provided for @adLabel.
  ///
  /// In en, this message translates to:
  /// **'AD'**
  String get adLabel;

  /// No description provided for @sponsored.
  ///
  /// In en, this message translates to:
  /// **'Sponsored'**
  String get sponsored;

  /// No description provided for @msg_promo_vip_title.
  ///
  /// In en, this message translates to:
  /// **'Become a VIP'**
  String get msg_promo_vip_title;

  /// No description provided for @msg_promo_vip_desc.
  ///
  /// In en, this message translates to:
  /// **'Remove ads'**
  String get msg_promo_vip_desc;

  /// No description provided for @msg_promo_vip_action.
  ///
  /// In en, this message translates to:
  /// **'Go Premium'**
  String get msg_promo_vip_action;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
