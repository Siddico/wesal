import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wassal/core/config/app_release_config.dart';
import 'package:wassal/core/di/injection_container.dart';
import 'package:wassal/core/widgets/app_update_dialog.dart';

/// Listens in real time to `settings/app_update` (1 Firestore read per session)
/// and pops up the update dialog immediately whenever Super Admin publishes a build.
class AppUpdateWatcher {
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;
  bool _dialogShowing = false;
  int? _shownBuild;

  void start(BuildContext Function() getContext) {
    _sub?.cancel();
    _sub = FirebaseFirestore.instance
        .collection(AppReleaseConfig.collection)
        .doc(AppReleaseConfig.documentId)
        .snapshots()
        .listen(
      (doc) {
        if (!doc.exists || doc.data() == null) return;
        final info = AppUpdateInfo.fromMap(doc.data()!);
        if (!info.enabled ||
            !info.isNewerThan(
              installedVersion: AppReleaseConfig.currentVersionName,
              installedBuild: AppReleaseConfig.currentBuildNumber,
            )) {
          return;
        }
        final dismissed = getIt<SharedPreferences>()
                .getInt(AppReleaseConfig.dismissedBuildKey) ??
            0;
        if (!info.forceUpdate && dismissed >= info.latestBuild) return;
        if (_dialogShowing && _shownBuild == info.latestBuild) return;

        final ctx = getContext();
        if (!ctx.mounted) return;
        _dialogShowing = true;
        _shownBuild = info.latestBuild;
        showAppUpdateDialog(
          ctx,
          info: info,
          onLater: () {
            getIt<SharedPreferences>().setInt(
              AppReleaseConfig.dismissedBuildKey,
              info.latestBuild,
            );
          },
        ).whenComplete(() {
          _dialogShowing = false;
        });
      },
      onError: (_) {},
    );
  }

  void dispose() {
    _sub?.cancel();
    _sub = null;
  }
}
