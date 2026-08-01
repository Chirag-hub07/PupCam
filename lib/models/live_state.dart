class LiveState {
  final bool eyeClosed;
  final double fps;
  final int personCount;
  final double phoneConfidence;
  final int phoneCount;
  final bool phoneDetected;
  final DateTime? timestamp;
  final bool yawning;

  LiveState({
    required this.eyeClosed,
    required this.fps,
    required this.personCount,
    required this.phoneConfidence,
    required this.phoneCount,
    required this.phoneDetected,
    this.timestamp,
    required this.yawning,
  });

  factory LiveState.fromMap(Map<dynamic, dynamic> data) {
    DateTime? parsedTimestamp;
    if (data['timestamp'] != null) {
      try {
        parsedTimestamp = DateTime.parse(data['timestamp'].toString());
      } catch (_) {
        // Fallback or ignore
      }
    }

    return LiveState(
      eyeClosed: data['eye_closed'] == true,
      fps: (data['fps'] as num?)?.toDouble() ?? 0.0,
      personCount: (data['person_count'] as num?)?.toInt() ?? 0,
      phoneConfidence: (data['phone_confidence'] as num?)?.toDouble() ?? 0.0,
      phoneCount: (data['phone_count'] as num?)?.toInt() ?? 0,
      phoneDetected: data['phone_detected'] == true,
      timestamp: parsedTimestamp,
      yawning: data['yawning'] == true,
    );
  }

  factory LiveState.initial() => LiveState(
        eyeClosed: false,
        fps: 0.0,
        personCount: 0,
        phoneConfidence: 0.0,
        phoneCount: 0,
        phoneDetected: false,
        timestamp: null,
        yawning: false,
      );
}
