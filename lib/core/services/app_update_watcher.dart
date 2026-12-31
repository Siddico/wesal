import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wassal/core/config/app_release_config.dart';
import 'package:wassal/core/di/injection_container.dart';
import 'package:wassal/core/widgets/app_update_dialog.dart';
import 'package:wassal/features/auth/data/datasources/auth_helpers.dart';

/// Listens in real time to `settings/app_update` (1 Firestore read per session)
/// and pops up the update dialog immediately whenever Super Admin publishes a build.
class AppUpdateWatcher {
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;
  final _cancelSignal = ValueNotifier<int>(0);
  bool _dialogShowing = false;
  int? _shownBuild;

  /// Super Admin is always exempt so they can never be locked out of managing/cancelling updates.
  static bool isExemptUser(String? uid) =>
      uid != null && AuthProfileHelper.superAdminUids.contains(uid);

  void start(BuildContext Function() getContext) {
    _sub?.cancel();
    _sub = FirebaseFirestore.instance
        .collection(AppReleaseConfig.collection)
        .doc(AppReleaseConfig.documentId)
        .snapshots()
        .listen(
      (doc) {
        if (isExemptUser(FirebaseAuth.instance.currentUser?.uid)) {
          _dismissIfShowing();
          return;
        }
        if (!doc.exists || doc.data() == null) {
          _dismissIfShowing();
          return;
        }
        final info = AppUpdateInfo.fromMap(doc.data()!);
        if (!info.enabled ||
            !info.isNewerThan(
              installedVersion: AppReleaseConfig.currentVersionName,
              installedBuild: AppReleaseConfig.currentBuildNumber,
            )) {
          _dismissIfShowing();
          return;
        }
        final dismissed = getIt<SharedPreferences>()
                .getInt(AppReleaseConfig.dismissedBuildKey) ??
            0;
        if (!info.forceUpdate && dismissed >= info.latestBuild) {
          _dismissIfShowing();
          return;
        }
        if (_dialogShowing && _shownBuild == info.latestBuild) return;
        if (_dialogShowing) _dismissIfShowing();

        final ctx = getContext();
        if (!ctx.mounted) return;
        _dialogShowing = true;
        _shownBuild = info.latestBuild;
        showAppUpdateDialog(
          ctx,
          info: info,
          cancelSignal: _cancelSignal,
          onLater: () {
            getIt<SharedPreferences>().setInt(
              AppReleaseConfig.dismissedBuildKey,
              info.latestBuild,
            );
          },
        ).whenComplete(() {
          if (_shownBuild == info.latestBuild) {
            _dialogShowing = false;
          }
        });
      },
      onError: (_) {},
    );
  }

  void _dismissIfShowing() {
    if (_dialogShowing) {
      _cancelSignal.value++;
      _dialogShowing = false;
    }
    _shownBuild = null;
  }

  void dispose() {
    _sub?.cancel();
    _sub = null;
  }
}
