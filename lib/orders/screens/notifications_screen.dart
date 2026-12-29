import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../mock_orders_data.dart';
import '../notification_model.dart';

class NotificationsScreen extends StatefulWidget {
  final NotificationTargetRole initialRole;
  final bool allowRoleSwitch;

  const NotificationsScreen({
    super.key,
    NotificationTargetRole? role,
    this.initialRole = NotificationTargetRole.borrower,
    this.allowRoleSwitch = false,
  }) : _resolvedRole = role ?? initialRole;

  final NotificationTargetRole _resolvedRole;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final OrdersMockStore _store = OrdersMockStore.instance;
  late NotificationTargetRole _currentRole;

  @override
  void initState() {
    super.initState();
    _currentRole = widget._resolvedRole;
    _store.addListener(_refresh);
  }

  @override
  void dispose() {
    _store.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final list = _store.notificationsFor(_currentRole);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          _currentRole == NotificationTargetRole.librarian
              ? 'إشعارات صاحب المكتبة'
              : 'الإشعارات',
        ),
      ),
      body: Column(
        children: [
          if (widget.allowRoleSwitch)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      showCheckmark: false,
                      label: const Center(child: Text('إشعارات المستعير')),
                      selected: _currentRole == NotificationTargetRole.borrower,
                      selectedColor: AppColors.primaryDark,
                      labelStyle: TextStyle(
                        color: _currentRole == NotificationTargetRole.borrower
                            ? Colors.white
                            : AppColors.textDark,
                      ),
                      onSelected: (_) =>
                          setState(() => _currentRole = NotificationTargetRole.borrower),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      showCheckmark: false,
                      label: const Center(child: Text('إشعارات صاحب المكتبة')),
                      selected: _currentRole == NotificationTargetRole.librarian,
                      selectedColor: AppColors.primaryDark,
                      labelStyle: TextStyle(
                        color: _currentRole == NotificationTargetRole.librarian
                            ? Colors.white
                            : AppColors.textDark,
                      ),
                      onSelected: (_) =>
                          setState(() => _currentRole = NotificationTargetRole.librarian),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: list.isEmpty
                ? const Center(
              child: Text(
                'لا توجد إشعارات حالياً.',
                style: TextStyle(color: AppColors.textMuted),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (_, idx) {
                final n = list[idx];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: n.isRead ? AppColors.cardSurface : AppColors.surfaceTint,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: n.isRead ? AppColors.borderLight : AppColors.primaryDark,
                    ),
                  ),
                  child: ListTile(
                    leading: Icon(
                      n.targetRole == NotificationTargetRole.borrower
                          ? Icons.alarm
                          : Icons.library_books_outlined,
                      color: AppColors.primaryDark,
                    ),
                    title: Text(
                      n.title,
                      style: TextStyle(
                        fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    subtitle: Text(
                      n.body,
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                    onTap: () => _store.markNotificationAsRead(n.id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
