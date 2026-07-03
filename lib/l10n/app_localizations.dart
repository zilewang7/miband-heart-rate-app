import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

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
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'HR Forward'**
  String get appTitle;

  /// No description provided for @historyTooltip.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTooltip;

  /// No description provided for @deviceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Band device'**
  String get deviceTooltip;

  /// No description provided for @logTooltip.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logTooltip;

  /// No description provided for @useMockSource.
  ///
  /// In en, this message translates to:
  /// **'Use mock source'**
  String get useMockSource;

  /// No description provided for @noStartableSinks.
  ///
  /// In en, this message translates to:
  /// **'No output channel can start. Complete the channel configuration first.'**
  String get noStartableSinks;

  /// No description provided for @reconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get reconnect;

  /// No description provided for @retryPermission.
  ///
  /// In en, this message translates to:
  /// **'Retry permission'**
  String get retryPermission;

  /// No description provided for @closeConnection.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get closeConnection;

  /// No description provided for @startForwarding.
  ///
  /// In en, this message translates to:
  /// **'Start forwarding'**
  String get startForwarding;

  /// No description provided for @stopForwarding.
  ///
  /// In en, this message translates to:
  /// **'Stop forwarding'**
  String get stopForwarding;

  /// No description provided for @stateStopped.
  ///
  /// In en, this message translates to:
  /// **'Connection off'**
  String get stateStopped;

  /// No description provided for @stateScanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning for device…'**
  String get stateScanning;

  /// No description provided for @stateConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get stateConnecting;

  /// No description provided for @stateConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get stateConnected;

  /// No description provided for @stateReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get stateReconnecting;

  /// No description provided for @stateNoPermission.
  ///
  /// In en, this message translates to:
  /// **'No Bluetooth permission'**
  String get stateNoPermission;

  /// No description provided for @waitingForData.
  ///
  /// In en, this message translates to:
  /// **'Waiting for data…'**
  String get waitingForData;

  /// No description provided for @mockSourceName.
  ///
  /// In en, this message translates to:
  /// **'Mock source'**
  String get mockSourceName;

  /// No description provided for @notifChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Persistent notification while the app is running'**
  String get notifChannelDescription;

  /// No description provided for @notifBpm.
  ///
  /// In en, this message translates to:
  /// **'{bpm} bpm'**
  String notifBpm(int bpm);

  /// No description provided for @notifSearching.
  ///
  /// In en, this message translates to:
  /// **'Looking for device'**
  String get notifSearching;

  /// No description provided for @notifForwarding.
  ///
  /// In en, this message translates to:
  /// **'forwarding ({count} channels)'**
  String notifForwarding(int count);

  /// No description provided for @notifNotForwarding.
  ///
  /// In en, this message translates to:
  /// **'not forwarding'**
  String get notifNotForwarding;

  /// No description provided for @notifWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for heart rate…'**
  String get notifWaiting;

  /// No description provided for @newProfileSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'New profile'**
  String get newProfileSheetTitle;

  /// No description provided for @blankProfile.
  ///
  /// In en, this message translates to:
  /// **'Blank profile'**
  String get blankProfile;

  /// No description provided for @newProfileDefaultName.
  ///
  /// In en, this message translates to:
  /// **'New profile'**
  String get newProfileDefaultName;

  /// No description provided for @noProfilesHint.
  ///
  /// In en, this message translates to:
  /// **'No profiles yet. A profile stores a set of output channels you can apply in one tap.'**
  String get noProfilesHint;

  /// No description provided for @createFromTemplate.
  ///
  /// In en, this message translates to:
  /// **'Create from template'**
  String get createFromTemplate;

  /// No description provided for @profileLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileLabel;

  /// No description provided for @editProfileTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileTooltip;

  /// No description provided for @newProfileTooltip.
  ///
  /// In en, this message translates to:
  /// **'New profile'**
  String get newProfileTooltip;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @showMergeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show merge actions'**
  String get showMergeTooltip;

  /// No description provided for @clearAllMenu.
  ///
  /// In en, this message translates to:
  /// **'Clear all records'**
  String get clearAllMenu;

  /// No description provided for @noRecordsHint.
  ///
  /// In en, this message translates to:
  /// **'No records yet. Heart rate is recorded automatically for every connection.'**
  String get noRecordsHint;

  /// No description provided for @noMergeableSnack.
  ///
  /// In en, this message translates to:
  /// **'Nothing to merge (adjacent records must be within 10 minutes)'**
  String get noMergeableSnack;

  /// No description provided for @mergeDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge records?'**
  String get mergeDialogTitle;

  /// No description provided for @mergeDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Merges the record at {laterTime} into the record at {earlierTime}.\nThe {gap} in between stays visible as a hole in the chart. Merging cannot be undone.'**
  String mergeDialogBody(String laterTime, String earlierTime, String gap);

  /// No description provided for @mergeAction.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get mergeAction;

  /// No description provided for @mergeFailedSnack.
  ///
  /// In en, this message translates to:
  /// **'Merge failed: {error}'**
  String mergeFailedSnack(String error);

  /// No description provided for @mergeChip.
  ///
  /// In en, this message translates to:
  /// **'{gap} gap · merge'**
  String mergeChip(String gap);

  /// No description provided for @deleteRecordDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this record?'**
  String get deleteRecordDialogTitle;

  /// No description provided for @deleteRecordDialogBody.
  ///
  /// In en, this message translates to:
  /// **'{time}, {duration}'**
  String deleteRecordDialogBody(String time, String duration);

  /// No description provided for @clearAllDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all records?'**
  String get clearAllDialogTitle;

  /// No description provided for @clearAllDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Deletes every heart rate record and forwarding span. This cannot be undone.'**
  String get clearAllDialogBody;

  /// No description provided for @clearAction.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearAction;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @saveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveTooltip;

  /// No description provided for @gapNote.
  ///
  /// In en, this message translates to:
  /// **'{gap} without data'**
  String gapNote(String gap);

  /// No description provided for @statsLine.
  ///
  /// In en, this message translates to:
  /// **'avg {avg} · max {max} · min {min} bpm'**
  String statsLine(int avg, int max, int min);

  /// No description provided for @hasForwardingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Has forwarding spans'**
  String get hasForwardingTooltip;

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @durationSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String durationSeconds(int seconds);

  /// No description provided for @spansTitle.
  ///
  /// In en, this message translates to:
  /// **'Forwarding spans (tap to inspect)'**
  String get spansTitle;

  /// No description provided for @noSpans.
  ///
  /// In en, this message translates to:
  /// **'No forwarding during this session.'**
  String get noSpans;

  /// No description provided for @statDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get statDuration;

  /// No description provided for @statAvg.
  ///
  /// In en, this message translates to:
  /// **'Avg'**
  String get statAvg;

  /// No description provided for @statMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get statMax;

  /// No description provided for @statMin.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get statMin;

  /// No description provided for @statGap.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get statGap;

  /// No description provided for @tooFewSamples.
  ///
  /// In en, this message translates to:
  /// **'Not enough samples to draw'**
  String get tooFewSamples;

  /// No description provided for @defaultSpanName.
  ///
  /// In en, this message translates to:
  /// **'Forwarding'**
  String get defaultSpanName;

  /// No description provided for @devicePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Band device'**
  String get devicePageTitle;

  /// No description provided for @prerequisiteTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get prerequisiteTitle;

  /// No description provided for @prerequisiteBody.
  ///
  /// In en, this message translates to:
  /// **'The band only appears as a standard Bluetooth heart rate device after you enable heart rate broadcast on it:\nMi Band: Settings → Workout settings → Heart rate broadcast (it does not turn on automatically during workouts).\nAny standard BLE heart rate device (chest strap, watch) works too.'**
  String get prerequisiteBody;

  /// No description provided for @unknownDeviceName.
  ///
  /// In en, this message translates to:
  /// **'(unnamed)'**
  String get unknownDeviceName;

  /// No description provided for @unbindAction.
  ///
  /// In en, this message translates to:
  /// **'Unbind'**
  String get unbindAction;

  /// No description provided for @noBoundDevice.
  ///
  /// In en, this message translates to:
  /// **'No bound device'**
  String get noBoundDevice;

  /// No description provided for @noBoundDeviceHint.
  ///
  /// In en, this message translates to:
  /// **'Without a binding, the first heart rate device found by scanning is used'**
  String get noBoundDeviceHint;

  /// No description provided for @scanningAction.
  ///
  /// In en, this message translates to:
  /// **'Scanning… (tap to stop)'**
  String get scanningAction;

  /// No description provided for @scanAction.
  ///
  /// In en, this message translates to:
  /// **'Scan for heart rate devices'**
  String get scanAction;

  /// No description provided for @deviceSignal.
  ///
  /// In en, this message translates to:
  /// **'{id}  signal {rssi} dBm'**
  String deviceSignal(String id, int rssi);

  /// No description provided for @bindAction.
  ///
  /// In en, this message translates to:
  /// **'Bind'**
  String get bindAction;

  /// No description provided for @boundSnack.
  ///
  /// In en, this message translates to:
  /// **'Bound'**
  String get boundSnack;

  /// No description provided for @needBlePermission.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth permission is required to scan'**
  String get needBlePermission;

  /// No description provided for @scanFailedSnack.
  ///
  /// In en, this message translates to:
  /// **'Scan failed: {error}'**
  String scanFailedSnack(String error);

  /// No description provided for @bluetoothOff.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off'**
  String get bluetoothOff;

  /// No description provided for @emptyScanHint.
  ///
  /// In en, this message translates to:
  /// **'If nothing shows up, make sure heart rate broadcast is enabled on the band and no other device holds its connection.'**
  String get emptyScanHint;

  /// No description provided for @logTitle.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logTitle;

  /// No description provided for @clearTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearTooltip;

  /// No description provided for @noLogs.
  ///
  /// In en, this message translates to:
  /// **'No logs yet'**
  String get noLogs;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileTitle;

  /// No description provided for @duplicateMenu.
  ///
  /// In en, this message translates to:
  /// **'Duplicate as new profile'**
  String get duplicateMenu;

  /// No description provided for @exportMenu.
  ///
  /// In en, this message translates to:
  /// **'Export to clipboard'**
  String get exportMenu;

  /// No description provided for @importMenu.
  ///
  /// In en, this message translates to:
  /// **'Import from clipboard (overwrite)'**
  String get importMenu;

  /// No description provided for @deleteMenu.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteMenu;

  /// No description provided for @profileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile name'**
  String get profileNameLabel;

  /// No description provided for @outputChannels.
  ///
  /// In en, this message translates to:
  /// **'Output channels'**
  String get outputChannels;

  /// No description provided for @addChannel.
  ///
  /// In en, this message translates to:
  /// **'Add output channel'**
  String get addChannel;

  /// No description provided for @saveHint.
  ///
  /// In en, this message translates to:
  /// **'Changes take effect after saving with the ✓ button; they hot-apply while forwarding.'**
  String get saveHint;

  /// No description provided for @duplicatedSnack.
  ///
  /// In en, this message translates to:
  /// **'Duplicated. The copy becomes a new profile after saving.'**
  String get duplicatedSnack;

  /// No description provided for @exportedSnack.
  ///
  /// In en, this message translates to:
  /// **'Exported to clipboard'**
  String get exportedSnack;

  /// No description provided for @importFailedSnack.
  ///
  /// In en, this message translates to:
  /// **'Import failed: the clipboard is not valid profile JSON'**
  String get importFailedSnack;

  /// No description provided for @deleteProfileDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteProfileDialogTitle(String name);

  /// No description provided for @profileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Profile not found'**
  String get profileNotFound;

  /// No description provided for @profileCopyName.
  ///
  /// In en, this message translates to:
  /// **'{name} copy'**
  String profileCopyName(String name);

  /// No description provided for @oscSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'VRChat / HeartBeatQuest / any OSC receiver'**
  String get oscSheetSubtitle;

  /// No description provided for @httpServerSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'OBS widget page + /heartrate long-polling + /json'**
  String get httpServerSheetSubtitle;

  /// No description provided for @wsServerSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Push heart rate messages to connected clients'**
  String get wsServerSheetSubtitle;

  /// No description provided for @httpPushSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'POST heart rate to a custom URL'**
  String get httpPushSheetSubtitle;

  /// No description provided for @mqttSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Publish to an MQTT broker (e.g. Home Assistant)'**
  String get mqttSheetSubtitle;

  /// No description provided for @channelPageTitle.
  ///
  /// In en, this message translates to:
  /// **'{kind} channel'**
  String channelPageTitle(String kind);

  /// No description provided for @channelNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Channel name'**
  String get channelNameLabel;

  /// No description provided for @sinkKindHttpServer.
  ///
  /// In en, this message translates to:
  /// **'HTTP server'**
  String get sinkKindHttpServer;

  /// No description provided for @sinkKindWsServer.
  ///
  /// In en, this message translates to:
  /// **'WebSocket server'**
  String get sinkKindWsServer;

  /// No description provided for @sinkKindHttpPush.
  ///
  /// In en, this message translates to:
  /// **'HTTP push'**
  String get sinkKindHttpPush;

  /// No description provided for @portSummary.
  ///
  /// In en, this message translates to:
  /// **'port {port}'**
  String portSummary(int port);

  /// No description provided for @oscSummary.
  ///
  /// In en, this message translates to:
  /// **'{host}:{port} ({count} params)'**
  String oscSummary(String host, int port, int count);

  /// No description provided for @noChannelsHint.
  ///
  /// In en, this message translates to:
  /// **'This profile has no output channels. Tap edit above to add one.'**
  String get noChannelsHint;

  /// No description provided for @needsConfigSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Needs setup: {error}. Tap to fill in.'**
  String needsConfigSubtitle(String error);

  /// No description provided for @statusNeedsConfig.
  ///
  /// In en, this message translates to:
  /// **'needs setup'**
  String get statusNeedsConfig;

  /// No description provided for @statusNotRunning.
  ///
  /// In en, this message translates to:
  /// **'stopped'**
  String get statusNotRunning;

  /// No description provided for @statusDisabled.
  ///
  /// In en, this message translates to:
  /// **'disabled'**
  String get statusDisabled;

  /// No description provided for @statusStarting.
  ///
  /// In en, this message translates to:
  /// **'starting'**
  String get statusStarting;

  /// No description provided for @statusRunning.
  ///
  /// In en, this message translates to:
  /// **'running'**
  String get statusRunning;

  /// No description provided for @statusError.
  ///
  /// In en, this message translates to:
  /// **'error'**
  String get statusError;

  /// No description provided for @issueMissingHost.
  ///
  /// In en, this message translates to:
  /// **'target address missing'**
  String get issueMissingHost;

  /// No description provided for @issueMissingMappings.
  ///
  /// In en, this message translates to:
  /// **'no parameter mappings'**
  String get issueMissingMappings;

  /// No description provided for @issueInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'invalid URL'**
  String get issueInvalidUrl;

  /// No description provided for @issueMissingBroker.
  ///
  /// In en, this message translates to:
  /// **'broker address missing'**
  String get issueMissingBroker;

  /// No description provided for @sinkSentCount.
  ///
  /// In en, this message translates to:
  /// **'sent {count}'**
  String sinkSentCount(int count);

  /// No description provided for @sinkPushedCount.
  ///
  /// In en, this message translates to:
  /// **'pushed {count}'**
  String sinkPushedCount(int count);

  /// No description provided for @sinkPublishedCount.
  ///
  /// In en, this message translates to:
  /// **'published {count}'**
  String sinkPublishedCount(int count);

  /// No description provided for @sinkClientsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 client} other{{count} clients}}'**
  String sinkClientsCount(num count);

  /// No description provided for @sinkInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Invalid URL: {url}'**
  String sinkInvalidUrl(String url);

  /// No description provided for @sinkBrokerEmpty.
  ///
  /// In en, this message translates to:
  /// **'Broker address is empty'**
  String get sinkBrokerEmpty;

  /// No description provided for @sinkTargetEmpty.
  ///
  /// In en, this message translates to:
  /// **'Target address is empty'**
  String get sinkTargetEmpty;

  /// No description provided for @sinkReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Disconnected, reconnecting'**
  String get sinkReconnecting;

  /// No description provided for @targetAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Target address'**
  String get targetAddressLabel;

  /// No description provided for @targetAddressHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 192.168.1.100 (for VRChat: the PC running it)'**
  String get targetAddressHint;

  /// No description provided for @discoverTooltip.
  ///
  /// In en, this message translates to:
  /// **'Discover LAN OSC devices (e.g. HeartBeatQuest on Quest)'**
  String get discoverTooltip;

  /// No description provided for @portLabel.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get portLabel;

  /// No description provided for @throttleLabel.
  ///
  /// In en, this message translates to:
  /// **'Send throttle (ms, 0 = every sample)'**
  String get throttleLabel;

  /// No description provided for @paramMappings.
  ///
  /// In en, this message translates to:
  /// **'Parameter mappings'**
  String get paramMappings;

  /// No description provided for @paramMappingsHint.
  ///
  /// In en, this message translates to:
  /// **'One reading can be sent as several OSC parameters at once (VRChat avatars often use HR + FloatHR). HeartBeatQuest lists every address it receives, so any address works.'**
  String get paramMappingsHint;

  /// No description provided for @oscAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'OSC address'**
  String get oscAddressLabel;

  /// No description provided for @valueFormatLabel.
  ///
  /// In en, this message translates to:
  /// **'Value format'**
  String get valueFormatLabel;

  /// No description provided for @formatIntRaw.
  ///
  /// In en, this message translates to:
  /// **'Int (raw bpm)'**
  String get formatIntRaw;

  /// No description provided for @formatFloatRaw.
  ///
  /// In en, this message translates to:
  /// **'Float (raw bpm)'**
  String get formatFloatRaw;

  /// No description provided for @formatFloatNormalized.
  ///
  /// In en, this message translates to:
  /// **'Float 0..1 (normalized to range)'**
  String get formatFloatNormalized;

  /// No description provided for @formatFloatCentered.
  ///
  /// In en, this message translates to:
  /// **'Float -1..1 (bpm/127.5-1, VRChat convention)'**
  String get formatFloatCentered;

  /// No description provided for @formatBoolAbove.
  ///
  /// In en, this message translates to:
  /// **'Bool (true above threshold)'**
  String get formatBoolAbove;

  /// No description provided for @minBpmLabel.
  ///
  /// In en, this message translates to:
  /// **'Min bpm'**
  String get minBpmLabel;

  /// No description provided for @maxBpmLabel.
  ///
  /// In en, this message translates to:
  /// **'Max bpm'**
  String get maxBpmLabel;

  /// No description provided for @thresholdLabel.
  ///
  /// In en, this message translates to:
  /// **'Threshold bpm'**
  String get thresholdLabel;

  /// No description provided for @addParam.
  ///
  /// In en, this message translates to:
  /// **'Add parameter'**
  String get addParam;

  /// No description provided for @discoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover OSC devices'**
  String get discoveryTitle;

  /// No description provided for @discoverySearching.
  ///
  /// In en, this message translates to:
  /// **'Searching for _osc._udp services…\n\nHeartBeatQuest must enable mDNS in its OSC settings.'**
  String get discoverySearching;

  /// No description provided for @targetUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Target URL'**
  String get targetUrlLabel;

  /// No description provided for @methodLabel.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get methodLabel;

  /// No description provided for @bodyTemplateLabel.
  ///
  /// In en, this message translates to:
  /// **'Body template (ignored for GET)'**
  String get bodyTemplateLabel;

  /// No description provided for @pushIntervalLabel.
  ///
  /// In en, this message translates to:
  /// **'Push interval (ms, 0 = every sample)'**
  String get pushIntervalLabel;

  /// No description provided for @onChangeOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Push only when bpm changes'**
  String get onChangeOnlyTitle;

  /// No description provided for @onChangeOnlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Applies when the interval is 0; avoids pushing duplicate values'**
  String get onChangeOnlySubtitle;

  /// No description provided for @brokerLabel.
  ///
  /// In en, this message translates to:
  /// **'Broker address'**
  String get brokerLabel;

  /// No description provided for @brokerHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 192.168.1.10 or broker.emqx.io'**
  String get brokerHint;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username (optional)'**
  String get usernameLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password (optional)'**
  String get passwordLabel;

  /// No description provided for @qos0.
  ///
  /// In en, this message translates to:
  /// **'0 - at most once'**
  String get qos0;

  /// No description provided for @qos1.
  ///
  /// In en, this message translates to:
  /// **'1 - at least once'**
  String get qos1;

  /// No description provided for @qos2.
  ///
  /// In en, this message translates to:
  /// **'2 - exactly once'**
  String get qos2;

  /// No description provided for @payloadTemplateLabel.
  ///
  /// In en, this message translates to:
  /// **'Payload template'**
  String get payloadTemplateLabel;

  /// No description provided for @templateHelp.
  ///
  /// In en, this message translates to:
  /// **'Placeholders: \'{{\'bpm\'}}\' heart rate, \'{{\'ts\'}}\' ms timestamp, \'{{\'iso\'}}\' ISO8601 time'**
  String get templateHelp;

  /// No description provided for @listenPortLabel.
  ///
  /// In en, this message translates to:
  /// **'Listen port'**
  String get listenPortLabel;

  /// No description provided for @lanAddresses.
  ///
  /// In en, this message translates to:
  /// **'LAN addresses'**
  String get lanAddresses;

  /// No description provided for @httpRoutesHelp.
  ///
  /// In en, this message translates to:
  /// **'Routes:\n/          OBS widget page (use this address as a browser source)\n/heartrate long-polling, returns the number when bpm changes (miband-heart-rate-osc compatible)\n/json      \'{\"bpm\":72,\"measured_at\":\"…\"}\' (HRCounter WebRequest compatible)'**
  String get httpRoutesHelp;

  /// No description provided for @templateVrchatDesc.
  ///
  /// In en, this message translates to:
  /// **'Sends HR (int) and FloatHR (-1..1) via OSC to VRChat on this machine (port 9000)'**
  String get templateVrchatDesc;

  /// No description provided for @templateQuestDesc.
  ///
  /// In en, this message translates to:
  /// **'Sends OSC to the Beat Saber heart rate mod on Quest (use Discover in the channel editor to fill in the Quest address)'**
  String get templateQuestDesc;

  /// No description provided for @templateObsName.
  ///
  /// In en, this message translates to:
  /// **'OBS widget'**
  String get templateObsName;

  /// No description provided for @templateObsDesc.
  ///
  /// In en, this message translates to:
  /// **'HTTP server (port 3030); point an OBS browser source at http://phone-ip:3030'**
  String get templateObsDesc;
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
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
