import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wassal/core/di/injection_container.dart';
import 'package:wassal/core/services/app_update_watcher.dart';
import 'package:wassal/features/notifications/data/datasources/notification_remote_datasource.dart';

class HomeAlertsController {
  static const String superAdminUid = '8cvwKNwZroQElQqKxyrMqgRtRv42';
  static const String dismissedAnnouncementKey = 'WASSAL_DISMISSED_ANNOUNCEMENT_ID';

  final void Function(String? id, Map<String, dynamic>? data, bool isBrandNew) onAnnouncement;
  final void Function(int pendingMosques, int openReports, String? toastError, String? toastSuccess)
      onAdminCounts;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _announcementSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _adminReportsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _adminPendingSub;
  final AppUpdateWatcher _updateWatcher = AppUpdateWatcher();

  String? _lastPoppedAnnouncementId;
  int _pendingMosquesCount = 0;
  int _openReportsCount = 0;
  bool _initialReportsLoaded = false;
  bool _initialPendingLoaded = false;

  HomeAlertsController({required this.onAnnouncement, required this.onAdminCounts});

  Future<void> syncNotificationTopics(User? user) async {
    try {
      final fcm = getIt<NotificationRemoteDataSource>();
      await fcm.subscribeToTopic(NotificationRemoteDataSourceImpl.allUsersTopic);
      if (user?.uid == superAdminUid) {
        await fcm.subscribeToTopic(NotificationRemoteDataSourceImpl.adminAlertsTopic);
      } else {
        await fcm.unsubscribeFromTopic(NotificationRemoteDataSourceImpl.adminAlertsTopic);
      }
    } catch (_) {}
  }

  void startAnnouncementListener() {
    _announcementSub?.cancel();
    _announcementSub = FirebaseFirestore.instance
        .collection('announcements')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .listen(
      (snap) {
        if (snap.docs.isEmpty) {
          onAnnouncement(null, null, false);
          return;
        }
        final doc = snap.docs.first;
        if (getIt<SharedPreferences>().getString(dismissedAnnouncementKey) == doc.id) return;
        final isNew = _lastPoppedAnnouncementId != null && _lastPoppedAnnouncementId != doc.id;
        _lastPoppedAnnouncementId = doc.id;
        onAnnouncement(doc.id, doc.data(), isNew);
      },
      onError: (_) {},
    );
  }

  void syncAdminAlertListeners(User? user) {
    _adminReportsSub?.cancel();
    _adminPendingSub?.cancel();
    _adminReportsSub = null;
    _adminPendingSub = null;
    _initialReportsLoaded = false;
    _initialPendingLoaded = false;

    if (user == null || user.uid != superAdminUid) {
      _pendingMosquesCount = 0;
      _openReportsCount = 0;
      onAdminCounts(0, 0, null, null);
      return;
    }

    final fs = FirebaseFirestore.instance;
    _adminReportsSub = fs.collection('reports').where('status', isEqualTo: 'open').limit(50).snapshots().listen(
      (snap) {
        final newCount = snap.docs.length;
        final increased = _initialReportsLoaded && newCount > _openReportsCount;
        _initialReportsLoaded = true;
        _openReportsCount = newCount;
        onAdminCounts(
          _pendingMosquesCount,
          _openReportsCount,
          increased ? 'تنبيه للإدارة: وصلك بلاغ جديد يحتاج مراجعة' : null,
          null,
        );
      },
      onError: (_) {},
    );

    _adminPendingSub =
        fs.collection('mosques').where('status', isEqualTo: 'pending').limit(50).snapshots().listen(
      (snap) {
        final newCount = snap.docs.length;
        final increased = _initialPendingLoaded && newCount > _pendingMosquesCount;
        _initialPendingLoaded = true;
        _pendingMosquesCount = newCount;
        onAdminCounts(
          _pendingMosquesCount,
          _openReportsCount,
          null,
          increased ? 'تنبيه للإدارة: تمت إضافة مسجد جديد بانتظار المراجعة' : null,
        );
      },
      onError: (_) {},
    );
  }

  Future<void> dismissAnnouncement(String? id) async {
    if (id != null) {
      await getIt<SharedPreferences>().setString(dismissedAnnouncementKey, id);
    }
  }

  void startAppUpdateListener(BuildContext Function() getContext) {
    _updateWatcher.start(getContext);
  }

  void dispose() {
    _announcementSub?.cancel();
    _adminReportsSub?.cancel();
    _adminPendingSub?.cancel();
    _updateWatcher.dispose();
  }
}
