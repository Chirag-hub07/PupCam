class FirebaseAlertEvent {
  final String id;
  final DateTime? timestamp;
  final String eventType;
  final bool value;
  final int personCount;
  final int phoneCount;
  final double phoneConfidence;
  final String? speed;

  FirebaseAlertEvent({
    required this.id,
    this.timestamp,
    required this.eventType,
    required this.value,
    required this.personCount,
    required this.phoneCount,
    required this.phoneConfidence,
    this.speed,
  });

  factory FirebaseAlertEvent.fromMap(String id, Map<dynamic, dynamic> data) {
    DateTime? parsedTimestamp;
    if (data['timestamp'] != null) {
      parsedTimestamp = DateTime.tryParse(data['timestamp'].toString());
    }

    return FirebaseAlertEvent(
      id: id,
      timestamp: parsedTimestamp,
      eventType: data['event_type']?.toString() ?? 'unknown',
      value: data['value'] == true,
      personCount: (data['person_count'] as num?)?.toInt() ?? 0,
      phoneCount: (data['phone_count'] as num?)?.toInt() ?? 0,
      phoneConfidence: (data['phone_confidence'] as num?)?.toDouble() ?? 0.0,
      speed: data['speed']?.toString() ??
          data['vehicle_speed']?.toString() ??
          data['speed_at_event']?.toString(),
    );
  }
}
