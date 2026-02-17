import 'package:cloud_firestore/cloud_firestore.dart';

DateTime? toDateTime(dynamic value) {
  if (value == null) return null;

  if (value is Timestamp) {
    return value.toDate();
  } else if (value is String) {
    try {
      return DateTime.parse(value);
    } catch (_) {
      return null;
    }
  } else if (value is DateTime) {
    return value;
  }
  return null;
}