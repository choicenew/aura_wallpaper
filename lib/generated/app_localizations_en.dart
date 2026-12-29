// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get cloudSync => 'Cloud Sync';

  @override
  String get syncStatus => 'Sync Status';

  @override
  String get connected => 'Connected';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get syncing => 'Syncing...';

  @override
  String get syncComplete => 'Sync Complete';

  @override
  String get syncFailed => 'Sync Failed';

  @override
  String lastSyncTime(Object time) {
    return 'Last Sync: $time';
  }

  @override
  String get syncNow => 'Sync Now';

  @override
  String get exportData => 'Export Data';

  @override
  String get importData => 'Import Data';

  @override
  String get selectFile => 'Select File';

  @override
  String get selectDestination => 'Select Destination';

  @override
  String exportSuccess(Object path) {
    return 'Export successful: $path';
  }

  @override
  String exportFailed(Object error) {
    return 'Export failed: $error';
  }

  @override
  String get importSuccess => 'Import successful';

  @override
  String importFailed(Object error) {
    return 'Import failed: $error';
  }

  @override
  String get localBackup => 'Local Backup';

  @override
  String get cloudBackup => 'Cloud Backup';

  @override
  String get backupAll => 'Backup All';

  @override
  String get restoreAll => 'Restore All';

  @override
  String get backupRules => 'Backup Rules';

  @override
  String get restoreRules => 'Restore Rules';

  @override
  String get backupSettings => 'Backup Settings';

  @override
  String get restoreSettings => 'Restore Settings';

  @override
  String get encryption => 'Encryption';

  @override
  String get encryptionEnabled => 'Encryption Enabled';

  @override
  String get encryptionDisabled => 'Encryption Disabled';

  @override
  String get setPassword => 'Set Password';

  @override
  String get enterPassword => 'Enter Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get passwordMismatch => 'Passwords do not match';

  @override
  String get invalidPassword => 'Invalid password';

  @override
  String get backupImages => 'Backup Images';

  @override
  String get selectCollection => 'Select Collection';

  @override
  String imagesBackedUp(Object count) {
    return 'Images backed up: $count';
  }

  @override
  String get backupDatabase => 'Backup Database';

  @override
  String get cloudSyncTitle => 'Cloud Sync Settings';

  @override
  String get cloudSyncService => 'Cloud Service Configuration';

  @override
  String get webDAVConfigTitle => 'WebDAV Configuration';

  @override
  String get serverAddressLabel => 'Server Address';

  @override
  String get enterWebDAVServerAddressHint => 'https://dav.example.com';

  @override
  String get usernameLabel => 'Username';

  @override
  String get enterWebDAVUsernameHint => 'Enter username';

  @override
  String get passwordLabel => 'Password';

  @override
  String get enterWebDAVPasswordHint => 'Enter password';

  @override
  String get syncFolderNameLabel => 'Sync Folder Name';

  @override
  String get enterSyncFolderNameHint => 'Enter folder name';

  @override
  String get testConnectionButton => 'Test Connection';

  @override
  String get connectionSuccessMessage => 'Connection Successful';

  @override
  String get connectionFailedCheckCredentialsMessage =>
      'Connection failed. Please check credentials.';

  @override
  String get connectionFailedMessage => 'Connection failed';

  @override
  String get oneDriveConfigTitle => 'OneDrive Configuration';

  @override
  String get oneDriveAuthDescription => 'Sign in to sync with OneDrive';

  @override
  String get authorizeLoginButton => 'Authorize Login';

  @override
  String get authorizationSuccessMessage => 'Authorization Successful';

  @override
  String get authorizationFailedCheckCredentialsMessage =>
      'Authorization failed.';

  @override
  String get authorizationFailedMessage => 'Authorization failed';

  @override
  String get googleDriveConfigTitle => 'Google Drive Configuration';

  @override
  String get googleDriveAuthDescription => 'Sign in to sync with Google Drive';

  @override
  String get allServicesStatusTitle => 'All Services Status';

  @override
  String get allServicesStatusSubtitle => 'Overview of all configured services';

  @override
  String get loadStatusFailedMessage => 'Failed to load status';

  @override
  String get connectedStatus => 'Connected';

  @override
  String get disconnectedStatus => 'Disconnected';

  @override
  String get noneServiceType => 'None';

  @override
  String get autoSyncLabel => 'Auto Sync';

  @override
  String get enabledStatus => 'Enabled';

  @override
  String get disabledStatus => 'Disabled';

  @override
  String get syncNowButton => 'Sync Now';

  @override
  String get disconnectButton => 'Disconnect';

  @override
  String get noActiveCloudSyncServiceMessage =>
      'No active cloud sync service selected.';

  @override
  String get syncSuccessMessage => 'Sync completed successfully.';

  @override
  String get syncStatusUpdatedMessage => 'Sync status updated.';

  @override
  String get disconnectFailedMessage => 'Failed to disconnect';

  @override
  String get disconnectedMessage => 'Disconnected successfully';

  @override
  String get serviceTypeLabel => 'Service Type';

  @override
  String get syncStatusTitle => 'Sync Status';

  @override
  String get connectionStatusLabel => 'Connection Status';

  @override
  String get languageSettings => 'Language Settings';

  @override
  String get save => 'Save';

  @override
  String get currentLanguage => 'Current Language';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String failedToLoadLanguageSettings(String error) {
    return 'Failed to load language settings: $error';
  }

  @override
  String get adLabel => 'AD';

  @override
  String get sponsored => 'Sponsored';

  @override
  String get msg_promo_vip_title => 'Become a VIP';

  @override
  String get msg_promo_vip_desc => 'Remove ads';

  @override
  String get msg_promo_vip_action => 'Go Premium';
}
