import 'package:flutter/material.dart';
import '../models/notice.dart';
import '../widgets/notice_detail_panel.dart';

class NoticeDetailScreen extends StatelessWidget {
  final Notice notice;
  const NoticeDetailScreen({super.key, required this.notice});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notice')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: NoticeDetailPanel(notice: notice),
          ),
        ),
      ),
    );
  }
}