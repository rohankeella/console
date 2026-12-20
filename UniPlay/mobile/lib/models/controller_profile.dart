/// User-configurable sensitivity and deadzone profile.
class ControllerProfile {
  const ControllerProfile({
    required this.id,
    required this.name,
    this.deadzone = 0.08,
    this.sensitivity = 1.0,
    this.hapticsEnabled = true,
  });

  final String id;
  final String name;
  final double deadzone;
  final double sensitivity;
  final bool hapticsEnabled;

  factory ControllerProfile.fromJson(Map<String, dynamic> json) {
    return ControllerProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      deadzone: (json['deadzone'] as num?)?.toDouble() ?? 0.08,
      sensitivity: (json['sensitivity'] as num?)?.toDouble() ?? 1.0,
      hapticsEnabled: json['haptics_enabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'deadzone': deadzone,
        'sensitivity': sensitivity,
        'haptics_enabled': hapticsEnabled,
      };
}
