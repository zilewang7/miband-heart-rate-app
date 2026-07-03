import '../l10n/app_localizations.dart';
import '../models/profile.dart';
import '../models/sink_config.dart';

/// Built-in profile templates for one-tap setup. Names and descriptions are
/// resolved against the caller's localizations at display/build time.
class ProfileTemplate {
  final String Function(AppLocalizations l10n) name;
  final String Function(AppLocalizations l10n) description;
  final Profile Function(AppLocalizations l10n) build;

  const ProfileTemplate({required this.name, required this.description, required this.build});
}

final profileTemplates = <ProfileTemplate>[
  ProfileTemplate(
    name: (_) => 'VRChat',
    description: (l10n) => l10n.templateVrchatDesc,
    build: (_) => Profile(
      id: newConfigId(),
      name: 'VRChat',
      sinks: [
        OscSinkConfig(
          id: newConfigId(),
          label: 'VRChat OSC',
          host: '127.0.0.1',
          port: 9000,
          mappings: [
            OscParamMapping(address: '/avatar/parameters/HR', format: OscValueFormat.intRaw),
            OscParamMapping(address: '/avatar/parameters/FloatHR', format: OscValueFormat.floatCentered),
          ],
        ),
      ],
    ),
  ),
  ProfileTemplate(
    name: (_) => 'HeartBeatQuest',
    description: (l10n) => l10n.templateQuestDesc,
    build: (_) => Profile(
      id: newConfigId(),
      name: 'HeartBeatQuest',
      sinks: [
        OscSinkConfig(
          id: newConfigId(),
          label: 'Quest OSC',
          host: '',
          port: 9000,
          mappings: [
            OscParamMapping(address: '/avatar/parameters/HR', format: OscValueFormat.intRaw),
          ],
        ),
      ],
    ),
  ),
  ProfileTemplate(
    name: (l10n) => l10n.templateObsName,
    description: (l10n) => l10n.templateObsDesc,
    build: (l10n) => Profile(
      id: newConfigId(),
      name: l10n.templateObsName,
      sinks: [
        HttpServerSinkConfig(id: newConfigId(), label: l10n.sinkKindHttpServer, port: 3030),
      ],
    ),
  ),
];
