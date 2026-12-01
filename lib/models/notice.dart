import 'package:cloud_firestore/cloud_firestore.dart';

class Notice {
  final String id;
  final String title;
  final String description;
  final String category;
  final String department; // 'All' or a specific department
  final bool important;
  final DateTime createdAt;
  final String? attachmentUrl;
  final String? attachmentName;
  final String postedBy;

  const Notice({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.department,
    required this.createdAt,
    required this.postedBy,
    this.important = false,
    this.attachmentUrl,
    this.attachmentName,
  });

  bool get hasAttachment => attachmentUrl != null && attachmentUrl!.isNotEmpty;

  factory Notice.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Notice(
      id: doc.id,
      title: d['title'] ?? '',
      description: d['description'] ?? '',
      category: d['category'] ?? 'General',
      department: d['department'] ?? 'All',
      important: d['important'] ?? false,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      attachmentUrl: d['attachmentUrl'],
      attachmentName: d['attachmentName'],
      postedBy: d['postedBy'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'category': category,
        'department': department,
        'important': important,
        'attachmentUrl': attachmentUrl,
        'attachmentName': attachmentName,
        'postedBy': postedBy,
        'createdAt': FieldValue.serverTimestamp(),
      };

  Map<String, dynamic> toUpdateMap() => {
        'title': title,
        'description': description,
        'category': category,
        'department': department,
        'important': important,
        'attachmentUrl': attachmentUrl,
        'attachmentName': attachmentName,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}