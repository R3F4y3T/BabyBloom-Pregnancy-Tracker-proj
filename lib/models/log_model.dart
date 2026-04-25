import 'package:cloud_firestore/cloud_firestore.dart';

class LogModel {
  final String id;
  final String title;
  final String description;
  final DateTime timestamp;
  final String category;
  final String? userId;

  LogModel({
    required this.id,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.category,
    this.userId,
  });

  factory LogModel.fromFirestore(Map<String, dynamic> data, String documentId) {
    DateTime timestamp;
    if (data['timestamp'] is Timestamp) {
      timestamp = (data['timestamp'] as Timestamp).toDate();
    } else if (data['timestamp'] is DateTime) {
      timestamp = data['timestamp'] as DateTime;
    } else {
      timestamp = DateTime.now();
    }

    return LogModel(
      id: documentId,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      timestamp: timestamp,
      category: data['category'] ?? 'general',
      userId: data['userId'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'timestamp': timestamp,
      'category': category,
      if (userId != null) 'userId': userId,
    };
  }

  LogModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? timestamp,
    String? category,
    String? userId,
  }) {
    return LogModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      timestamp: timestamp ?? this.timestamp,
      category: category ?? this.category,
      userId: userId ?? this.userId,
    );
  }
}
