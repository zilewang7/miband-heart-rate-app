// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '心率转发';

  @override
  String get historyTooltip => '历史记录';

  @override
  String get deviceTooltip => '手环设备';

  @override
  String get logTooltip => '日志';

  @override
  String get useMockSource => '使用模拟数据源';

  @override
  String get noStartableSinks => '没有可启动的输出通道，请先完成通道配置';

  @override
  String get reconnect => '重新连接';

  @override
  String get retryPermission => '重试授权';

  @override
  String get closeConnection => '关闭连接';

  @override
  String get startForwarding => '开始转发';

  @override
  String get stopForwarding => '停止转发';

  @override
  String get stateStopped => '连接已关闭';

  @override
  String get stateScanning => '扫描设备中…';

  @override
  String get stateConnecting => '连接中…';

  @override
  String get stateConnected => '已连接';

  @override
  String get stateReconnecting => '重连中…';

  @override
  String get stateNoPermission => '无蓝牙权限';

  @override
  String get waitingForData => '等待数据…';

  @override
  String get mockSourceName => '模拟数据源';

  @override
  String get notifChannelDescription => '心率转发运行中的常驻通知';

  @override
  String notifBpm(int bpm) {
    return '$bpm bpm';
  }

  @override
  String get notifSearching => '寻找设备中';

  @override
  String notifForwarding(int count) {
    return '转发中（$count 通道）';
  }

  @override
  String get notifNotForwarding => '未转发';

  @override
  String get notifWaiting => '等待心率数据…';

  @override
  String get newProfileSheetTitle => '新建 Profile';

  @override
  String get blankProfile => '空白 Profile';

  @override
  String get newProfileDefaultName => '新 Profile';

  @override
  String get noProfilesHint => '还没有 Profile。Profile 保存一组输出通道配置，切换场景时一键应用。';

  @override
  String get createFromTemplate => '从模板创建';

  @override
  String get profileLabel => 'Profile';

  @override
  String get editProfileTooltip => '编辑 Profile';

  @override
  String get newProfileTooltip => '新建 Profile';

  @override
  String get historyTitle => '历史记录';

  @override
  String get showMergeTooltip => '展示历史记录合并按钮';

  @override
  String get clearAllMenu => '清空所有记录';

  @override
  String get noRecordsHint => '还没有记录。连接手环后会自动记录每次连接的心率。';

  @override
  String get noMergeableSnack => '没有可合并的记录（相邻记录间隔需在 10 分钟内）';

  @override
  String get mergeDialogTitle => '合并记录？';

  @override
  String mergeDialogBody(String laterTime, String earlierTime, String gap) {
    return '将 $laterTime 的记录并入 $earlierTime 的记录。\n中间 $gap 无记录的时段会在图中保留空洞。合并后不可拆分。';
  }

  @override
  String get mergeAction => '合并';

  @override
  String mergeFailedSnack(String error) {
    return '合并失败：$error';
  }

  @override
  String mergeChip(String gap) {
    return '间隔 $gap · 合并';
  }

  @override
  String get deleteRecordDialogTitle => '删除这条记录？';

  @override
  String deleteRecordDialogBody(String time, String duration) {
    return '$time，$duration';
  }

  @override
  String get clearAllDialogTitle => '清空所有记录？';

  @override
  String get clearAllDialogBody => '包括全部心率记录与转发区间，不可恢复。';

  @override
  String get clearAction => '清空';

  @override
  String get deleteAction => '删除';

  @override
  String get cancelAction => '取消';

  @override
  String get saveTooltip => '保存';

  @override
  String gapNote(String gap) {
    return '含 $gap 无记录';
  }

  @override
  String statsLine(int avg, int max, int min) {
    return '平均 $avg · 最高 $max · 最低 $min bpm';
  }

  @override
  String get hasForwardingTooltip => '含转发区间';

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String durationSeconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get spansTitle => '转发区间（点击查看区间数据）';

  @override
  String get noSpans => '本次连接期间没有转发。';

  @override
  String get statDuration => '时长';

  @override
  String get statAvg => '平均';

  @override
  String get statMax => '最高';

  @override
  String get statMin => '最低';

  @override
  String get statGap => '无记录';

  @override
  String get tooFewSamples => '样本太少，无法绘图';

  @override
  String get defaultSpanName => '转发';

  @override
  String get devicePageTitle => '手环设备';

  @override
  String get prerequisiteTitle => '使用前提';

  @override
  String get prerequisiteBody =>
      '在手环上手动开启「心率广播」后，手环才会作为标准蓝牙心率设备出现：\n小米手环：设置 → 运动设置 → 心率广播（运动期间不会自动开启）。\n本 App 也兼容任何标准 BLE 心率设备（胸带、手表等）。';

  @override
  String get unknownDeviceName => '（未知名称）';

  @override
  String get unbindAction => '解绑';

  @override
  String get noBoundDevice => '未绑定设备';

  @override
  String get noBoundDeviceHint => '未绑定时启动转发会自动连接扫描到的第一个心率设备';

  @override
  String get scanningAction => '扫描中…（点击停止）';

  @override
  String get scanAction => '扫描心率设备';

  @override
  String deviceSignal(String id, int rssi) {
    return '$id  信号 $rssi dBm';
  }

  @override
  String get bindAction => '绑定';

  @override
  String get boundSnack => '已绑定';

  @override
  String get needBlePermission => '需要蓝牙权限才能扫描';

  @override
  String scanFailedSnack(String error) {
    return '扫描失败：$error';
  }

  @override
  String get bluetoothOff => '蓝牙未开启';

  @override
  String get emptyScanHint => '扫描结果为空时，请确认手环已开启心率广播且未被其他设备占用连接。';

  @override
  String get logTitle => '日志';

  @override
  String get clearTooltip => '清空';

  @override
  String get noLogs => '暂无日志';

  @override
  String get editProfileTitle => '编辑 Profile';

  @override
  String get duplicateMenu => '复制为新 Profile';

  @override
  String get exportMenu => '导出到剪贴板';

  @override
  String get importMenu => '从剪贴板导入（覆盖）';

  @override
  String get deleteMenu => '删除';

  @override
  String get profileNameLabel => 'Profile 名称';

  @override
  String get outputChannels => '输出通道';

  @override
  String get addChannel => '添加输出通道';

  @override
  String get saveHint => '修改在点击右上角 ✓ 保存后生效；若正在转发会自动热应用。';

  @override
  String get duplicatedSnack => '已复制，保存后生效于新 Profile';

  @override
  String get exportedSnack => '已导出到剪贴板';

  @override
  String get importFailedSnack => '导入失败：剪贴板不是有效的 Profile JSON';

  @override
  String deleteProfileDialogTitle(String name) {
    return '删除「$name」？';
  }

  @override
  String get profileNotFound => 'Profile 不存在';

  @override
  String profileCopyName(String name) {
    return '$name 副本';
  }

  @override
  String get oscSheetSubtitle => 'VRChat / HeartBeatQuest / 任意 OSC 接收端';

  @override
  String get httpServerSheetSubtitle => 'OBS 挂件页 + /heartrate 长轮询 + /json';

  @override
  String get wsServerSheetSubtitle => '向连接的客户端推送心率消息';

  @override
  String get httpPushSheetSubtitle => '把心率 POST 到自定义 URL';

  @override
  String get mqttSheetSubtitle => '发布到 MQTT Broker（如 Home Assistant）';

  @override
  String channelPageTitle(String kind) {
    return '$kind 通道';
  }

  @override
  String get channelNameLabel => '通道名称';

  @override
  String get sinkKindHttpServer => 'HTTP 服务';

  @override
  String get sinkKindWsServer => 'WebSocket 服务';

  @override
  String get sinkKindHttpPush => 'HTTP 推送';

  @override
  String portSummary(int port) {
    return '端口 $port';
  }

  @override
  String oscSummary(String host, int port, int count) {
    return '$host:$port（$count 个参数）';
  }

  @override
  String get noChannelsHint => '当前 Profile 没有输出通道，点击上方编辑添加';

  @override
  String needsConfigSubtitle(String error) {
    return '待配置：$error，点击填写';
  }

  @override
  String get statusNeedsConfig => '待配置';

  @override
  String get statusNotRunning => '未运行';

  @override
  String get statusDisabled => '已禁用';

  @override
  String get statusStarting => '启动中';

  @override
  String get statusRunning => '运行中';

  @override
  String get statusError => '错误';

  @override
  String get issueMissingHost => '未填目标地址';

  @override
  String get issueMissingMappings => '没有参数映射';

  @override
  String get issueInvalidUrl => 'URL 无效';

  @override
  String get issueMissingBroker => '未填服务器地址';

  @override
  String sinkSentCount(int count) {
    return '已发送 $count 次';
  }

  @override
  String sinkPushedCount(int count) {
    return '已推送 $count 次';
  }

  @override
  String sinkPublishedCount(int count) {
    return '已发布 $count 条';
  }

  @override
  String sinkClientsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个客户端',
    );
    return '$_temp0';
  }

  @override
  String sinkInvalidUrl(String url) {
    return 'URL 无效：$url';
  }

  @override
  String get sinkBrokerEmpty => 'Broker 地址为空';

  @override
  String get sinkTargetEmpty => '目标地址为空';

  @override
  String get sinkReconnecting => '连接断开，重连中';

  @override
  String get targetAddressLabel => '目标地址';

  @override
  String get targetAddressHint => '如 192.168.1.100（VRChat 填运行它的电脑 IP）';

  @override
  String get discoverTooltip => '发现局域网 OSC 设备（如 Quest 上的 HeartBeatQuest）';

  @override
  String get portLabel => '端口';

  @override
  String get throttleLabel => '发送节流（毫秒，0 = 每个样本都发）';

  @override
  String get paramMappings => '参数映射';

  @override
  String get paramMappingsHint =>
      '同一次心率可同时发送多个 OSC 参数（VRChat avatar 常用 HR + FloatHR）。HeartBeatQuest 会自动列出收到的地址，任意地址均可。';

  @override
  String get oscAddressLabel => 'OSC 地址';

  @override
  String get valueFormatLabel => '数值格式';

  @override
  String get formatIntRaw => 'Int（原始 bpm）';

  @override
  String get formatFloatRaw => 'Float（原始 bpm）';

  @override
  String get formatFloatNormalized => 'Float 0..1（按范围归一化）';

  @override
  String get formatFloatCentered => 'Float -1..1（bpm/127.5-1，VRChat 惯例）';

  @override
  String get formatBoolAbove => 'Bool（高于阈值时为 true）';

  @override
  String get minBpmLabel => '最小 bpm';

  @override
  String get maxBpmLabel => '最大 bpm';

  @override
  String get thresholdLabel => '阈值 bpm';

  @override
  String get addParam => '添加参数';

  @override
  String get discoveryTitle => '发现 OSC 设备';

  @override
  String get discoverySearching =>
      '正在搜索 _osc._udp 服务…\n\nHeartBeatQuest 需在模组 OSC 设置中开启 mDNS。';

  @override
  String get targetUrlLabel => '目标 URL';

  @override
  String get methodLabel => '请求方法';

  @override
  String get bodyTemplateLabel => '请求体模板（GET 请求忽略）';

  @override
  String get pushIntervalLabel => '推送间隔（毫秒，0 = 每个心率样本都推送）';

  @override
  String get onChangeOnlyTitle => '仅心率变化时推送';

  @override
  String get onChangeOnlySubtitle => '间隔为 0 时生效，避免重复值刷屏';

  @override
  String get brokerLabel => 'Broker 地址';

  @override
  String get brokerHint => '如 192.168.1.10 或 broker.emqx.io';

  @override
  String get usernameLabel => '用户名（可空）';

  @override
  String get passwordLabel => '密码（可空）';

  @override
  String get qos0 => '0 - 至多一次';

  @override
  String get qos1 => '1 - 至少一次';

  @override
  String get qos2 => '2 - 恰好一次';

  @override
  String get payloadTemplateLabel => '消息模板';

  @override
  String get templateHelp => '模板占位符：{{bpm}} 心率，{{ts}} 毫秒时间戳，{{iso}} ISO8601 时间';

  @override
  String get listenPortLabel => '监听端口';

  @override
  String get lanAddresses => '局域网访问地址';

  @override
  String get httpRoutesHelp =>
      '路由：\n/          OBS 心跳挂件页（浏览器源直接填上方地址）\n/heartrate 长轮询，心率变化时返回数字（兼容 miband-heart-rate-osc）\n/json      {\"bpm\":72,\"measured_at\":\"…\"}（兼容 HRCounter WebRequest）';

  @override
  String get templateVrchatDesc =>
      'OSC 发送 HR(int) 与 FloatHR(-1..1) 到本机 VRChat（9000 端口）';

  @override
  String get templateQuestDesc =>
      'OSC 发送到 Quest 上的 Beat Saber 心率模组（先在通道编辑页用「发现」填入 Quest 地址）';

  @override
  String get templateObsName => 'OBS 直播挂件';

  @override
  String get templateObsDesc => 'HTTP 服务（3030 端口），OBS 浏览器源指向 http://手机IP:3030';
}
