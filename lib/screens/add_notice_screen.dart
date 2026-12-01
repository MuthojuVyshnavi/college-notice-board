import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/app_user.dart';
import '../models/notice.dart';
import '../services/notice_service.dart';
import '../services/upload_service.dart';

class AddNoticeScreen extends StatefulWidget {
  final AppUser admin;
  final Notice? existing; // null = create, non-null = edit

  const AddNoticeScreen({super.key, required this.admin, this.existing});

  @override
  State<AddNoticeScreen> createState() => _AddNoticeScreenState();
}

class _AddNoticeScreenState extends State<AddNoticeScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _desc;
  final _service = NoticeService();

  late String _category;
  late String _department;
  late bool _important;
  String? _attachmentUrl;
  String? _attachmentName;
  PlatformFile? _pickedFile;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final n = widget.existing;
    _title = TextEditingController(text: n?.title ?? '');
    _desc = TextEditingController(text: n?.description ?? '');
    _category = n?.category ?? AppConstants.categories.first;
    _department = n?.department ?? AppConstants.allLabel;
    _important = n?.important ?? false;
    _attachmentUrl = n?.attachmentUrl;
    _attachmentName = n?.attachmentName;
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: AppConstants.allowedExtensions,
      withData: true, // required on web to get the bytes
    );
    if (result == null) return;
    final file = result.files.single;
    if (file.size > AppConstants.maxFileSizeBytes) {
      _snack('File must be under 10 MB');
      return;
    }
    setState(() => _pickedFile = file);
  }

  void _removeAttachment() => setState(() {
        _pickedFile = null;
        _attachmentUrl = null;
        _attachmentName = null;
      });

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      var url = _attachmentUrl;
      var name = _attachmentName;
      if (_pickedFile != null) {
        final uploaded = await UploadService().upload(_pickedFile!);
        url = uploaded.url;
        name = uploaded.name;
      }

      final notice = Notice(
        id: widget.existing?.id ?? '',
        title: _title.text.trim(),
        description: _desc.text.trim(),
        category: _category,
        department: _department,
        important: _important,
        createdAt: widget.existing?.createdAt ?? DateTime.now(),
        attachmentUrl: url,
        attachmentName: name,
        postedBy: widget.existing?.postedBy ?? widget.admin.name,
      );

      if (_isEditing) {
        await _service.updateNotice(notice);
      } else {
        await _service.addNotice(notice);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        _snack('Could not save notice: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final attachmentLabel = _pickedFile?.name ?? _attachmentName;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Notice' : 'Post New Notice')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(
                      labelText: 'Title', border: OutlineInputBorder()),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _category,
                  decoration: const InputDecoration(
                      labelText: 'Category', border: OutlineInputBorder()),
                  items: AppConstants.categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _category = v!),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _department,
                  decoration: const InputDecoration(
                      labelText: 'Department', border: OutlineInputBorder()),
                  items: [AppConstants.allLabel, ...AppConstants.departments]
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (v) => setState(() => _department = v!),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _desc,
                  maxLines: 6,
                  decoration: const InputDecoration(
                      labelText: 'Description', border: OutlineInputBorder()),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                SwitchListTile(
                  title: const Text('Mark as important'),
                  value: _important,
                  onChanged: (v) => setState(() => _important = v),
                ),
                const SizedBox(height: 8),
                if (attachmentLabel != null)
                  ListTile(
                    leading: const Icon(Icons.attach_file),
                    title: Text(attachmentLabel),
                    trailing: IconButton(
                      tooltip: 'Remove',
                      icon: const Icon(Icons.close),
                      onPressed: _removeAttachment,
                    ),
                  )
                else
                  OutlinedButton.icon(
                    onPressed: _pickFile,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Attach file (PDF, image, doc, max 10 MB)'),
                  ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(_isEditing ? 'Save Changes' : 'Publish Notice'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}