import 'package:flutter/material.dart';
import '../../models/notification_model.dart';
import '../../models/pupr_task_model.dart';
import '../../services/notification_service.dart';
import '../../services/pupr_service.dart';
import '../pupr_form_progres_page.dart';

class PuprNotificationSheet extends StatefulWidget {
  const PuprNotificationSheet({
    super.key,
    this.onSelectTab,
    this.onAfterReturn,
  });

  final ValueChanged<int>? onSelectTab;
  final VoidCallback? onAfterReturn;

  @override
  State<PuprNotificationSheet> createState() => _PuprNotificationSheetState();
}

class _PuprNotificationSheetState extends State<PuprNotificationSheet> {
  final _notifService = NotificationService();
  final _puprService = PuprService();
  String? _openingNotifId;

  @override
  void initState() {
    super.initState();
    _refreshAll();
  }

  Future<void> _refreshAll() async {
    await Future.wait([
      _notifService.fetchNotifications(),
      _puprService.fetchTasks(),
    ]);
  }

  (Color accent, Color bgIcon, IconData icon, int defaultTab) _visualFor(
    AppNotification item,
  ) {
    final hint = '${item.tipe} ${item.judul} ${item.pesan}'.toLowerCase();

    if (hint.contains('tolak') ||
        hint.contains('reject') ||
        hint.contains('revisi')) {
      return (
        const Color(0xFFDC2626),
        const Color(0xFFFEF2F2),
        Icons.error_outline_rounded,
        0,
      );
    }
    if (hint.contains('setuju') ||
        hint.contains('acc') ||
        hint.contains('selesai') ||
        hint.contains('tuntas')) {
      return (
        const Color(0xFF059669),
        const Color(0xFFECFDF5),
        Icons.check_circle_outline_rounded,
        2,
      );
    }
    if (hint.contains('kerjakan') || hint.contains('progres')) {
      return (
        const Color(0xFF2563EB),
        const Color(0xFFEFF6FF),
        Icons.engineering_rounded,
        0,
      );
    }
    return (
      const Color(0xFF2563EB),
      const Color(0xFFEFF6FF),
      Icons.assignment_outlined,
      1,
    );
  }

  int _tabIndexForTask(PuprTaskModel task, int fallbackTab) {
    switch (task.statusTugas) {
      case 'dikerjakan':
        return 0;
      case 'disposisi':
        return 1;
      case 'selesai':
        return 2;
      default:
        return fallbackTab;
    }
  }

  String _formatWaktu(DateTime dt) {
    final local = dt.toLocal();
    final selisih = DateTime.now().difference(local);
    if (selisih.inMinutes < 1) return 'Baru saja';
    if (selisih.inHours < 1) return '${selisih.inMinutes} mnt lalu';
    if (selisih.inDays < 1) return '${selisih.inHours} jam lalu';
    final jam = local.hour.toString().padLeft(2, '0');
    final menit = local.minute.toString().padLeft(2, '0');
    return '${local.day}/${local.month}/${local.year} • $jam:$menit';
  }

  Future<void> _onNotificationTap(AppNotification item, int fallbackTab) async {
    if (_openingNotifId != null) return;
    setState(() => _openingNotifId = item.id);

    try {
      if (!item.isRead) {
        await _notifService.markAsRead(item.id);
      }

      PuprTaskModel? targetTask;
      if (item.idLaporan != null) {
        final targetId = item.idLaporan.toString();
        targetTask = PuprService.tasksNotifier.value
            .where((t) => t.id == targetId)
            .firstOrNull;
        if (targetTask == null) {
          final latestTasks = await _puprService.fetchTasks();
          targetTask = latestTasks.where((t) => t.id == targetId).firstOrNull;
        }
      }

      if (!mounted) return;
      final navigator = Navigator.of(context);
      navigator.pop();

      final resolvedTab = targetTask != null
          ? _tabIndexForTask(targetTask, fallbackTab)
          : fallbackTab;
      widget.onSelectTab?.call(resolvedTab);

      if (targetTask != null) {
        await navigator.push<bool>(
          MaterialPageRoute(
            builder: (_) => PuprFormProgresPage(task: targetTask!),
          ),
        );
        await _refreshAll();
        widget.onAfterReturn?.call();
      }
    } finally {
      if (mounted) {
        setState(() => _openingNotifId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.68,
      minChildSize: 0.42,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return SafeArea(
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF0A1D37,
                            ).withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.notifications_active_rounded,
                            color: Color(0xFF0A1D37),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Notifikasi Tugas',
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ValueListenableBuilder<int>(
                          valueListenable:
                              NotificationService.unreadCountNotifier,
                          builder: (context, unreadCount, _) {
                            if (unreadCount <= 0) {
                              return const SizedBox.shrink();
                            }
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDBEAFE),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '$unreadCount baru',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1D4ED8),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    ValueListenableBuilder<int>(
                      valueListenable: NotificationService.unreadCountNotifier,
                      builder: (context, unreadCount, _) {
                        return TextButton.icon(
                          onPressed: unreadCount > 0
                              ? () => _notifService.markAllAsRead()
                              : null,
                          icon: Icon(
                            Icons.done_all_rounded,
                            size: 16,
                            color: unreadCount > 0
                                ? const Color(0xFF2563EB)
                                : const Color(0xFF94A3B8),
                          ),
                          label: Text(
                            'Tandai Dibaca',
                            style: TextStyle(
                              fontSize: 12,
                              color: unreadCount > 0
                                  ? const Color(0xFF2563EB)
                                  : const Color(0xFF94A3B8),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
              Expanded(
                child: ValueListenableBuilder<bool>(
                  valueListenable: NotificationService.isLoadingNotifier,
                  builder: (context, isLoading, _) {
                    return ValueListenableBuilder<List<AppNotification>>(
                      valueListenable:
                          NotificationService.notificationsNotifier,
                      builder: (context, notifs, _) {
                        if (isLoading && notifs.isEmpty) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF2563EB),
                            ),
                          );
                        }

                        if (notifs.isEmpty) {
                          return RefreshIndicator(
                            onRefresh: _refreshAll,
                            child: ListView(
                              controller: scrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(32),
                              children: const [
                                SizedBox(height: 48),
                                Icon(
                                  Icons.notifications_off_outlined,
                                  size: 52,
                                  color: Color(0xFFCBD5E1),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Belum Ada Notifikasi',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Disposisi penugasan baru dan update verifikasi BAST akan masuk ke sini.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF94A3B8),
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return RefreshIndicator(
                          onRefresh: _refreshAll,
                          child: ListView.separated(
                            controller: scrollController,
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            itemCount: notifs.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final item = notifs[index];
                              final (
                                accentColor,
                                bgIcon,
                                iconData,
                                fallbackTab,
                              ) = _visualFor(
                                item,
                              );
                              final isOpening = _openingNotifId == item.id;

                              return InkWell(
                                onTap: () =>
                                    _onNotificationTap(item, fallbackTab),
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  padding: const EdgeInsets.all(13),
                                  decoration: BoxDecoration(
                                    color: item.isRead
                                        ? Colors.white
                                        : const Color(0xFFF8FAFF),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: item.isRead
                                          ? const Color(0xFFE2E8F0)
                                          : accentColor.withValues(alpha: 0.38),
                                      width: item.isRead ? 1 : 1.4,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.025,
                                        ),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: bgIcon,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: isOpening
                                            ? SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: accentColor,
                                                    ),
                                              )
                                            : Icon(
                                                iconData,
                                                size: 20,
                                                color: accentColor,
                                              ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    item.judul,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 13.5,
                                                      fontWeight: item.isRead
                                                          ? FontWeight.w600
                                                          : FontWeight.bold,
                                                      color: const Color(
                                                        0xFF0F172A,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  _formatWaktu(item.createdAt),
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    fontWeight: item.isRead
                                                        ? FontWeight.normal
                                                        : FontWeight.w600,
                                                    color: item.isRead
                                                        ? const Color(
                                                            0xFF94A3B8,
                                                          )
                                                        : accentColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            if (item.pesan.isNotEmpty) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                item.pesan,
                                                style: const TextStyle(
                                                  fontSize: 12.2,
                                                  color: Color(0xFF475569),
                                                  height: 1.4,
                                                ),
                                              ),
                                            ],
                                            if (item.idLaporan != null) ...[
                                              const SizedBox(height: 8),
                                              Row(
                                                children: [
                                                  Text(
                                                    'Buka detail tugas',
                                                    style: TextStyle(
                                                      fontSize: 11.5,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: accentColor,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 2),
                                                  Icon(
                                                    Icons.arrow_forward_rounded,
                                                    size: 13,
                                                    color: accentColor,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      if (!item.isRead) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          width: 8,
                                          height: 8,
                                          margin: const EdgeInsets.only(top: 5),
                                          decoration: BoxDecoration(
                                            color: accentColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
