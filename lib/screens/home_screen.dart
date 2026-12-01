import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../models/app_user.dart';
import '../models/notice.dart';
import '../services/auth_service.dart';
import '../services/notice_service.dart';
import '../widgets/app_sidebar.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_detail_panel.dart';
import '../widgets/search_bar.dart';
import '../widgets/stat_card.dart';
import 'add_notice_screen.dart';
import 'login_screen.dart';
import 'notice_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _auth = AuthService();
  final _noticeService = NoticeService();

  late final Stream<AppUser?> _userStream = _auth.appUserStream();
  late final Stream<List<Notice>> _noticesStream =
      _noticeService.streamNotices();

  static const _navItems = [
    NavItem('Dashboard', Icons.dashboard_outlined),
    NavItem('All Notices', Icons.campaign_outlined),
    NavItem('Urgent', Icons.priority_high),
    NavItem('Events', Icons.event_outlined),
    NavItem('Exams', Icons.edit_note),
    NavItem('Placements', Icons.work_outline),
    NavItem('Holidays', Icons.beach_access_outlined),
  ];

  String _nav = 'Dashboard';
  String? _departmentFilter; // null = default for this user
  String _search = '';
  bool _latestFirst = true;
  String? _selectedId;

  // ---------- helpers ----------

  void _goLogin() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const LoginScreen()));

  Future<void> _confirmDelete(Notice n) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete notice?'),
        content: Text('"${n.title}" will be removed permanently.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      await _noticeService.deleteNotice(n.id);
      if (_selectedId == n.id && mounted) setState(() => _selectedId = null);
    }
  }

  void _openNotice(Notice n, bool wide) {
    if (wide) {
      setState(() => _selectedId = n.id);
    } else {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => NoticeDetailScreen(notice: n)));
    }
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  List<Notice> _byDepartment(List<Notice> all, String dept) {
    return all
        .where((n) =>
            dept == AppConstants.allLabel ||
            n.department == dept ||
            n.department == AppConstants.allLabel)
        .toList();
  }

  List<Notice> _forNav(List<Notice> list) {
    switch (_nav) {
      case 'Urgent':
        return list.where((n) => n.important).toList();
      case 'Events':
      case 'Exams':
      case 'Placements':
      case 'Holidays':
        return list.where((n) => n.category == _nav).toList();
      default:
        return list;
    }
  }

  // ---------- small widgets ----------

  Widget? _fab(AppUser? user, bool isAdmin) {
    if (!isAdmin) return null;
    return FloatingActionButton.extended(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AddNoticeScreen(admin: user!)),
      ),
      icon: const Icon(Icons.add),
      label: const Text('New Notice'),
    );
  }

  Widget _bell(int urgentCount) {
    return IconButton(
      tooltip: 'Urgent notices',
      onPressed: () => setState(() => _nav = 'Urgent'),
      icon: Badge(
        isLabelVisible: urgentCount > 0,
        label: Text('$urgentCount'),
        child: const Icon(Icons.notifications_none),
      ),
    );
  }

  Widget _userChip(AppUser? user, bool isAdmin) {
    if (user == null) {
      return FilledButton.icon(
        onPressed: _goLogin,
        icon: const Icon(Icons.login, size: 18),
        label: const Text('Login'),
      );
    }
    final initial = user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.primary,
          child: Text(initial, style: const TextStyle(color: Colors.white)),
        ),
        const SizedBox(width: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 140),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(isAdmin ? 'Admin' : '${user.department} Student',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textMuted)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pill<T>({
    required T value,
    required List<T> items,
    required String Function(T) label,
    required ValueChanged<T> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          borderRadius: BorderRadius.circular(12),
          items: items
              .map((i) => DropdownMenuItem<T>(value: i, child: Text(label(i))))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }

  Widget _banner(AppUser? user, bool wide) {
    final name = user?.name ?? 'Guest';
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(wide ? 28 : 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF173F73), Color(0xFF2F6BD1)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE, d MMMM yyyy').format(DateTime.now()),
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 14),
                Text(
                  '${_greeting()}, $name',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: wide ? 28 : 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Stay updated with what's happening at $collegeName",
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          if (wide)
            Icon(Icons.school,
                size: 96, color: Colors.white.withValues(alpha: 0.2)),
        ],
      ),
    );
  }

  Widget _statsRow(List<Notice> list) {
    final cards = [
      StatCard(
          label: 'Total Notices',
          value: list.length,
          icon: Icons.campaign_outlined,
          color: AppColors.accent),
      StatCard(
          label: 'Events',
          value: list.where((n) => n.category == 'Events').length,
          icon: Icons.event_outlined,
          color: const Color(0xFF8B5CF6)),
      StatCard(
          label: 'Exams',
          value: list.where((n) => n.category == 'Exams').length,
          icon: Icons.edit_note,
          color: const Color(0xFFF97316)),
      StatCard(
          label: 'Urgent',
          value: list.where((n) => n.important).length,
          icon: Icons.priority_high,
          color: AppColors.urgent),
    ];

    return LayoutBuilder(builder: (context, box) {
      if (box.maxWidth >= 640) {
        return Row(
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              if (i > 0) const SizedBox(width: 16),
              Expanded(child: cards[i]),
            ],
          ],
        );
      }
      return Column(
        children: [
          Row(children: [
            Expanded(child: cards[0]),
            const SizedBox(width: 12),
            Expanded(child: cards[1]),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: cards[2]),
            const SizedBox(width: 12),
            Expanded(child: cards[3]),
          ]),
        ],
      );
    });
  }

  Widget _sectionHeader(String title,
      {String? actionLabel, VoidCallback? onAction}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text)),
          const Spacer(),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }

  Widget _empty() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 56, color: AppColors.textMuted),
          SizedBox(height: 12),
          Text('No notices found',
              style: TextStyle(color: AppColors.textMuted, fontSize: 16)),
        ],
      ),
    );
  }

  List<Widget> _noticeCards(
      List<Notice> list, AppUser? user, bool isAdmin, bool wide) {
    if (list.isEmpty) return [_empty()];
    return list
        .map((n) => NoticeCard(
              notice: n,
              selected: wide && _selectedId == n.id,
              isAdmin: isAdmin,
              onTap: () => _openNotice(n, wide),
              onEdit: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        AddNoticeScreen(admin: user!, existing: n)),
              ),
              onDelete: () => _confirmDelete(n),
            ))
        .toList();
  }

  // ---------- main scrolling content ----------

  Widget _scrollContent(
    AppUser? user,
    bool isAdmin,
    String dept,
    List<Notice> all, {
    required bool wide,
  }) {
    final pad = wide ? 28.0 : 16.0;
    final deptList = _byDepartment(all, dept);
    final q = _search.trim().toLowerCase();
    final searched = deptList
        .where((n) =>
            q.isEmpty ||
            n.title.toLowerCase().contains(q) ||
            n.description.toLowerCase().contains(q))
        .toList();

    final children = <Widget>[];

    if (!wide) {
      children.add(SizedBox(
        height: 46,
        child: NoticeSearchBar(onChanged: (v) => setState(() => _search = v)),
      ));
      children.add(const SizedBox(height: 16));
    }

    if (_nav == 'Dashboard') {
      final latest = (List<Notice>.of(searched)
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt)))
          .take(5)
          .toList();

      children
        ..add(_banner(user, wide))
        ..add(const SizedBox(height: 20))
        ..add(_statsRow(deptList))
        ..add(const SizedBox(height: 24))
        ..add(_sectionHeader(
          'Latest Notices',
          actionLabel: 'View All  →',
          onAction: () => setState(() => _nav = 'All Notices'),
        ))
        ..addAll(_noticeCards(latest, user, isAdmin, wide));
    } else {
      final list = List<Notice>.of(_forNav(searched))
        ..sort((a, b) => _latestFirst
            ? b.createdAt.compareTo(a.createdAt)
            : a.createdAt.compareTo(b.createdAt));

      final deptItems = [AppConstants.allLabel, ...AppConstants.departments];
      final deptValue = deptItems.contains(dept) ? dept : AppConstants.allLabel;

      children
        ..add(Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text('$_nav (${list.length})',
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text)),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _pill<String>(
                    value: deptValue,
                    items: deptItems,
                    label: (d) =>
                        d == AppConstants.allLabel ? 'All Departments' : d,
                    onChanged: (v) => setState(() => _departmentFilter = v),
                  ),
                  const SizedBox(width: 8),
                  _pill<bool>(
                    value: _latestFirst,
                    items: const [true, false],
                    label: (b) => b ? 'Latest first' : 'Oldest first',
                    onChanged: (v) => setState(() => _latestFirst = v),
                  ),
                ],
              ),
            ],
          ),
        ))
        ..addAll(_noticeCards(list, user, isAdmin, wide));
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(pad, 8, pad, 100),
      children: children,
    );
  }

  // ---------- layouts ----------

  Widget _wideLayout(
      AppUser? user, bool isAdmin, String dept, List<Notice> all) {
    final deptList = _byDepartment(all, dept);
    final urgent = deptList.where((n) => n.important).length;
    final selected = all.where((n) => n.id == _selectedId).firstOrNull;
    final subtitle = _nav == 'Dashboard'
        ? "Stay updated with what's happening"
        : '${_forNav(deptList).length} notices';

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: _fab(user, isAdmin),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 272,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: AppSidebar(
                  items: _navItems,
                  selected: _nav,
                  onSelect: (v) => setState(() => _nav = v),
                  loggedIn: user != null,
                  onLoginLogout: () {
                    if (user == null) {
                      _goLogin();
                    } else {
                      _auth.logout();
                    }
                  },
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 20, 28, 8),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_nav,
                              style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary)),
                          const SizedBox(height: 2),
                          Text(subtitle,
                              style: const TextStyle(
                                  color: AppColors.textMuted)),
                        ],
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 320),
                            child: SizedBox(
                              height: 46,
                              child: NoticeSearchBar(
                                onChanged: (v) => setState(() => _search = v),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: _bell(urgent),
                      ),
                      const SizedBox(width: 16),
                      _userChip(user, isAdmin),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _scrollContent(user, isAdmin, dept, all,
                            wide: true),
                      ),
                      if (selected != null)
                        SizedBox(
                          width: 390,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(0, 8, 24, 24),
                            child: NoticeDetailPanel(
                              notice: selected,
                              onClose: () =>
                                  setState(() => _selectedId = null),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _narrowLayout(
      AppUser? user, bool isAdmin, String dept, List<Notice> all) {
    final deptList = _byDepartment(all, dept);
    final urgent = deptList.where((n) => n.important).length;
    final initial = (user != null && user.name.isNotEmpty)
        ? user.name[0].toUpperCase()
        : '?';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_nav,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          _bell(urgent),
          if (user == null)
            IconButton(
                tooltip: 'Login',
                onPressed: _goLogin,
                icon: const Icon(Icons.login))
          else
            Padding(
              padding: const EdgeInsets.only(right: 12, left: 4),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primary,
                child: Text(initial,
                    style: const TextStyle(color: Colors.white)),
              ),
            ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: AppColors.primary,
        child: SafeArea(
          child: AppSidebar(
            items: _navItems,
            selected: _nav,
            onSelect: (v) {
              Navigator.pop(context);
              setState(() => _nav = v);
            },
            loggedIn: user != null,
            onLoginLogout: () {
              Navigator.pop(context);
              if (user == null) {
                _goLogin();
              } else {
                _auth.logout();
              }
            },
          ),
        ),
      ),
      floatingActionButton: _fab(user, isAdmin),
      body: _scrollContent(user, isAdmin, dept, all, wide: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: _userStream,
      builder: (context, userSnap) {
        final user = userSnap.data;
        final isAdmin = user?.isAdmin ?? false;

        // Students default to their own department; admins and guests see all.
        final dept = _departmentFilter ??
            ((user != null && !isAdmin)
                ? user.department
                : AppConstants.allLabel);

        return StreamBuilder<List<Notice>>(
          stream: _noticesStream,
          builder: (context, snap) {
            if (snap.hasError) {
              return Scaffold(
                  body: Center(child: Text('Error: ${snap.error}')));
            }
            if (!snap.hasData) {
              return const Scaffold(
                  body: Center(child: CircularProgressIndicator()));
            }
            final all = snap.data!;

            return LayoutBuilder(builder: (context, constraints) {
              final wide = constraints.maxWidth >= 1100;
              return wide
                  ? _wideLayout(user, isAdmin, dept, all)
                  : _narrowLayout(user, isAdmin, dept, all);
            });
          },
        );
      },
    );
  }
}