import 'sink_config.dart';

class Profile {
  String id;
  String name;
  List<SinkConfig> sinks;

  Profile({required this.id, required this.name, List<SinkConfig>? sinks}) : sinks = sinks ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'sinks': sinks.map((s) => s.toJson()).toList(),
      };

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        id: json['id'] as String,
        name: json['name'] as String,
        sinks: [
          for (final s in (json['sinks'] as List? ?? [])) SinkConfig.fromJson(s as Map<String, dynamic>),
        ],
      );

  Profile clone({String? newId, String? newName}) {
    final copy = Profile.fromJson(toJson());
    if (newId != null) copy.id = newId;
    if (newName != null) copy.name = newName;
    return copy;
  }
}
