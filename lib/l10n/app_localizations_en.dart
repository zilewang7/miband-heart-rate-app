// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'HR Forward';

  @override
  String get historyTooltip => 'History';

  @override
  String get deviceTooltip => 'Band device';

  @override
  String get logTooltip => 'Logs';

  @override
  String get useMockSource => 'Use mock source';

  @override
  String get noStartableSinks =>
      'No output channel can start. Complete the channel configuration first.';

  @override
  String get reconnect => 'Reconnect';

  @override
  String get retryPermission => 'Retry permission';

  @override
  String get closeConnection => 'Disconnect';

  @override
  String get startForwarding => 'Start forwarding';

  @override
  String get stopForwarding => 'Stop forwarding';

  @override
  String get stateStopped => 'Connection off';

  @override
  String get stateScanning => 'Scanning for device…';

  @override
  String get stateConnecting => 'Connecting…';

  @override
  String get stateConnected => 'Connected';

  @override
  String get stateReconnecting => 'Reconnecting…';

  @override
  String get stateNoPermission => 'No Bluetooth permission';

  @override
  String get waitingForData => 'Waiting for data…';

  @override
  String get mockSourceName => 'Mock source';

  @override
  String get notifChannelDescription =>
      'Persistent notification while the app is running';

  @override
  String notifBpm(int bpm) {
    return '$bpm bpm';
  }

  @override
  String get notifSearching => 'Looking for device';

  @override
  String notifForwarding(int count) {
    return 'forwarding ($count channels)';
  }

  @override
  String get notifNotForwarding => 'not forwarding';

  @override
  String get notifWaiting => 'Waiting for heart rate…';

  @override
  String get newProfileSheetTitle => 'New profile';

  @override
  String get blankProfile => 'Blank profile';

  @override
  String get newProfileDefaultName => 'New profile';

  @override
  String get noProfilesHint =>
      'No profiles yet. A profile stores a set of output channels you can apply in one tap.';

  @override
  String get createFromTemplate => 'Create from template';

  @override
  String get profileLabel => 'Profile';

  @override
  String get editProfileTooltip => 'Edit profile';

  @override
  String get newProfileTooltip => 'New profile';

  @override
  String get historyTitle => 'History';

  @override
  String get showMergeTooltip => 'Show merge actions';

  @override
  String get clearAllMenu => 'Clear all records';

  @override
  String get noRecordsHint =>
      'No records yet. Heart rate is recorded automatically for every connection.';

  @override
  String get noMergeableSnack =>
      'Nothing to merge (adjacent records must be within 10 minutes)';

  @override
  String get mergeDialogTitle => 'Merge records?';

  @override
  String mergeDialogBody(String laterTime, String earlierTime, String gap) {
    return 'Merges the record at $laterTime into the record at $earlierTime.\nThe $gap in between stays visible as a hole in the chart. Merging cannot be undone.';
  }

  @override
  String get mergeAction => 'Merge';

  @override
  String mergeFailedSnack(String error) {
    return 'Merge failed: $error';
  }

  @override
  String mergeChip(String gap) {
    return '$gap gap · merge';
  }

  @override
  String get deleteRecordDialogTitle => 'Delete this record?';

  @override
  String deleteRecordDialogBody(String time, String duration) {
    return '$time, $duration';
  }

  @override
  String get clearAllDialogTitle => 'Clear all records?';

  @override
  String get clearAllDialogBody =>
      'Deletes every heart rate record and forwarding span. This cannot be undone.';

  @override
  String get clearAction => 'Clear';

  @override
  String get deleteAction => 'Delete';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get saveTooltip => 'Save';

  @override
  String gapNote(String gap) {
    return '$gap without data';
  }

  @override
  String statsLine(int avg, int max, int min) {
    return 'avg $avg · max $max · min $min bpm';
  }

  @override
  String get hasForwardingTooltip => 'Has forwarding spans';

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get spansTitle => 'Forwarding spans (tap to inspect)';

  @override
  String get noSpans => 'No forwarding during this session.';

  @override
  String get statDuration => 'Duration';

  @override
  String get statAvg => 'Avg';

  @override
  String get statMax => 'Max';

  @override
  String get statMin => 'Min';

  @override
  String get statGap => 'No data';

  @override
  String get tooFewSamples => 'Not enough samples to draw';

  @override
  String get defaultSpanName => 'Forwarding';

  @override
  String get devicePageTitle => 'Band device';

  @override
  String get prerequisiteTitle => 'Before you start';

  @override
  String get prerequisiteBody =>
      'The band only appears as a standard Bluetooth heart rate device after you enable heart rate broadcast on it:\nMi Band: Settings → Workout settings → Heart rate broadcast (it does not turn on automatically during workouts).\nAny standard BLE heart rate device (chest strap, watch) works too.';

  @override
  String get unknownDeviceName => '(unnamed)';

  @override
  String get unbindAction => 'Unbind';

  @override
  String get noBoundDevice => 'No bound device';

  @override
  String get noBoundDeviceHint =>
      'Without a binding, the first heart rate device found by scanning is used';

  @override
  String get scanningAction => 'Scanning… (tap to stop)';

  @override
  String get scanAction => 'Scan for heart rate devices';

  @override
  String deviceSignal(String id, int rssi) {
    return '$id  signal $rssi dBm';
  }

  @override
  String get bindAction => 'Bind';

  @override
  String get boundSnack => 'Bound';

  @override
  String get needBlePermission => 'Bluetooth permission is required to scan';

  @override
  String scanFailedSnack(String error) {
    return 'Scan failed: $error';
  }

  @override
  String get bluetoothOff => 'Bluetooth is off';

  @override
  String get emptyScanHint =>
      'If nothing shows up, make sure heart rate broadcast is enabled on the band and no other device holds its connection.';

  @override
  String get logTitle => 'Logs';

  @override
  String get clearTooltip => 'Clear';

  @override
  String get noLogs => 'No logs yet';

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get duplicateMenu => 'Duplicate as new profile';

  @override
  String get exportMenu => 'Export to clipboard';

  @override
  String get importMenu => 'Import from clipboard (overwrite)';

  @override
  String get deleteMenu => 'Delete';

  @override
  String get profileNameLabel => 'Profile name';

  @override
  String get outputChannels => 'Output channels';

  @override
  String get addChannel => 'Add output channel';

  @override
  String get saveHint =>
      'Changes take effect after saving with the ✓ button; they hot-apply while forwarding.';

  @override
  String get duplicatedSnack =>
      'Duplicated. The copy becomes a new profile after saving.';

  @override
  String get exportedSnack => 'Exported to clipboard';

  @override
  String get importFailedSnack =>
      'Import failed: the clipboard is not valid profile JSON';

  @override
  String deleteProfileDialogTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get profileNotFound => 'Profile not found';

  @override
  String profileCopyName(String name) {
    return '$name copy';
  }

  @override
  String get oscSheetSubtitle => 'VRChat / HeartBeatQuest / any OSC receiver';

  @override
  String get httpServerSheetSubtitle =>
      'OBS widget page + /heartrate long-polling + /json';

  @override
  String get wsServerSheetSubtitle =>
      'Push heart rate messages to connected clients';

  @override
  String get httpPushSheetSubtitle => 'POST heart rate to a custom URL';

  @override
  String get mqttSheetSubtitle =>
      'Publish to an MQTT broker (e.g. Home Assistant)';

  @override
  String channelPageTitle(String kind) {
    return '$kind channel';
  }

  @override
  String get channelNameLabel => 'Channel name';

  @override
  String get sinkKindHttpServer => 'HTTP server';

  @override
  String get sinkKindWsServer => 'WebSocket server';

  @override
  String get sinkKindHttpPush => 'HTTP push';

  @override
  String portSummary(int port) {
    return 'port $port';
  }

  @override
  String oscSummary(String host, int port, int count) {
    return '$host:$port ($count params)';
  }

  @override
  String get noChannelsHint =>
      'This profile has no output channels. Tap edit above to add one.';

  @override
  String needsConfigSubtitle(String error) {
    return 'Needs setup: $error. Tap to fill in.';
  }

  @override
  String get statusNeedsConfig => 'needs setup';

  @override
  String get statusNotRunning => 'stopped';

  @override
  String get statusDisabled => 'disabled';

  @override
  String get statusStarting => 'starting';

  @override
  String get statusRunning => 'running';

  @override
  String get statusError => 'error';

  @override
  String get issueMissingHost => 'target address missing';

  @override
  String get issueMissingMappings => 'no parameter mappings';

  @override
  String get issueInvalidUrl => 'invalid URL';

  @override
  String get issueMissingBroker => 'broker address missing';

  @override
  String sinkSentCount(int count) {
    return 'sent $count';
  }

  @override
  String sinkPushedCount(int count) {
    return 'pushed $count';
  }

  @override
  String sinkPublishedCount(int count) {
    return 'published $count';
  }

  @override
  String sinkClientsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clients',
      one: '1 client',
    );
    return '$_temp0';
  }

  @override
  String sinkInvalidUrl(String url) {
    return 'Invalid URL: $url';
  }

  @override
  String get sinkBrokerEmpty => 'Broker address is empty';

  @override
  String get sinkTargetEmpty => 'Target address is empty';

  @override
  String get sinkReconnecting => 'Disconnected, reconnecting';

  @override
  String get targetAddressLabel => 'Target address';

  @override
  String get targetAddressHint =>
      'e.g. 192.168.1.100 (for VRChat: the PC running it)';

  @override
  String get discoverTooltip =>
      'Discover LAN OSC devices (e.g. HeartBeatQuest on Quest)';

  @override
  String get portLabel => 'Port';

  @override
  String get throttleLabel => 'Send throttle (ms, 0 = every sample)';

  @override
  String get paramMappings => 'Parameter mappings';

  @override
  String get paramMappingsHint =>
      'One reading can be sent as several OSC parameters at once (VRChat avatars often use HR + FloatHR). HeartBeatQuest lists every address it receives, so any address works.';

  @override
  String get oscAddressLabel => 'OSC address';

  @override
  String get valueFormatLabel => 'Value format';

  @override
  String get formatIntRaw => 'Int (raw bpm)';

  @override
  String get formatFloatRaw => 'Float (raw bpm)';

  @override
  String get formatFloatNormalized => 'Float 0..1 (normalized to range)';

  @override
  String get formatFloatCentered =>
      'Float -1..1 (bpm/127.5-1, VRChat convention)';

  @override
  String get formatBoolAbove => 'Bool (true above threshold)';

  @override
  String get minBpmLabel => 'Min bpm';

  @override
  String get maxBpmLabel => 'Max bpm';

  @override
  String get thresholdLabel => 'Threshold bpm';

  @override
  String get addParam => 'Add parameter';

  @override
  String get discoveryTitle => 'Discover OSC devices';

  @override
  String get discoverySearching =>
      'Searching for _osc._udp services…\n\nHeartBeatQuest must enable mDNS in its OSC settings.';

  @override
  String get targetUrlLabel => 'Target URL';

  @override
  String get methodLabel => 'Method';

  @override
  String get bodyTemplateLabel => 'Body template (ignored for GET)';

  @override
  String get pushIntervalLabel => 'Push interval (ms, 0 = every sample)';

  @override
  String get onChangeOnlyTitle => 'Push only when bpm changes';

  @override
  String get onChangeOnlySubtitle =>
      'Applies when the interval is 0; avoids pushing duplicate values';

  @override
  String get brokerLabel => 'Broker address';

  @override
  String get brokerHint => 'e.g. 192.168.1.10 or broker.emqx.io';

  @override
  String get usernameLabel => 'Username (optional)';

  @override
  String get passwordLabel => 'Password (optional)';

  @override
  String get qos0 => '0 - at most once';

  @override
  String get qos1 => '1 - at least once';

  @override
  String get qos2 => '2 - exactly once';

  @override
  String get payloadTemplateLabel => 'Payload template';

  @override
  String get templateHelp =>
      'Placeholders: {{bpm}} heart rate, {{ts}} ms timestamp, {{iso}} ISO8601 time';

  @override
  String get listenPortLabel => 'Listen port';

  @override
  String get lanAddresses => 'LAN addresses';

  @override
  String get httpRoutesHelp =>
      'Routes:\n/          OBS widget page (use this address as a browser source)\n/heartrate long-polling, returns the number when bpm changes (miband-heart-rate-osc compatible)\n/json      {\"bpm\":72,\"measured_at\":\"…\"} (HRCounter WebRequest compatible)';

  @override
  String get templateVrchatDesc =>
      'Sends HR (int) and FloatHR (-1..1) via OSC to VRChat on this machine (port 9000)';

  @override
  String get templateQuestDesc =>
      'Sends OSC to the Beat Saber heart rate mod on Quest (use Discover in the channel editor to fill in the Quest address)';

  @override
  String get templateObsName => 'OBS widget';

  @override
  String get templateObsDesc =>
      'HTTP server (port 3030); point an OBS browser source at http://phone-ip:3030';
}
