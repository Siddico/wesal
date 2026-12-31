import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:wassal/core/constants/mosque_amenities.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/features/mosques/presentation/widgets/live/mosque_live_service.dart';
import 'package:wassal/features/mosques/presentation/widgets/live/mosque_live_widgets.dart';

/// Live community engagement section for Mosque Details (Spark-free).
class MosqueLiveSection extends StatefulWidget {
  final String mosqueId;
  final String? currentUserId;
  final VoidCallback onRequireLogin;

  const MosqueLiveSection({
    super.key,
    required this.mosqueId,
    required this.currentUserId,
    required this.onRequireLogin,
  });

  @override
  State<MosqueLiveSection> createState() => _MosqueLiveSectionState();
}

class _MosqueLiveSectionState extends State<MosqueLiveSection> {
  late MosqueLiveService _service;
  int _checkinCount = 0;
  bool _hasCheckedIn = false;
  bool _isTogglingCheckin = false;
  String? _myCrowdLevel;
  final Map<String, int> _crowdCounts = {'quiet': 0, 'moderate': 0, 'crowded': 0};
  bool _isVotingCrowd = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _service = MosqueLiveService(
      firestore: FirebaseFirestore.instance,
      mosqueId: widget.mosqueId,
      todayKey: MosqueAmenities.todayKey(),
    );
    _loadLiveStats();
  }

  @override
  void didUpdateWidget(covariant MosqueLiveSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mosqueId != widget.mosqueId) {
      _service = MosqueLiveService(
        firestore: FirebaseFirestore.instance,
        mosqueId: widget.mosqueId,
        todayKey: MosqueAmenities.todayKey(),
      );
      _loadLiveStats();
    } else if (oldWidget.currentUserId != widget.currentUserId) {
      _loadLiveStats();
    }
  }

  Future<void> _loadLiveStats() async {
    try {
      final stats = await _service.fetch(widget.currentUserId);
      if (!mounted) return;
      setState(() {
        _checkinCount = stats.checkinCount;
        _hasCheckedIn = stats.hasCheckedIn;
        _crowdCounts..clear()..addAll(stats.crowdCounts);
        _myCrowdLevel = stats.myCrowdLevel;
        _loaded = true;
      });
    } catch (_) {
      if (mounted) setState(() => _loaded = true);
    }
  }

  Future<void> _toggleCheckin() async {
    final uid = widget.currentUserId;
    if (uid == null) { widget.onRequireLogin(); return; }
    if (_isTogglingCheckin) return;
    setState(() => _isTogglingCheckin = true);
    try {
      final next = !_hasCheckedIn;
      await _service.setCheckin(uid, next);
      if (!mounted) return;
      setState(() {
        _hasCheckedIn = next;
        _checkinCount = (next ? _checkinCount + 1 : _checkinCount - 1).clamp(0, 999999);
      });
      if (next) ErrorHandler.showSuccessSnackBar(context, 'تقبّل الله طاعتك! سُجّل حضورك لليلة');
    } catch (e) {
      if (mounted) ErrorHandler.showErrorSnackBar(context, e);
    } finally {
      if (mounted) setState(() => _isTogglingCheckin = false);
    }
  }

  Future<void> _voteCrowd(String level) async {
    final uid = widget.currentUserId;
    if (uid == null) { widget.onRequireLogin(); return; }
    if (_isVotingCrowd || _myCrowdLevel == level) return;
    setState(() => _isVotingCrowd = true);
    try {
      await _service.voteCrowd(uid, level);
      if (!mounted) return;
      final prev = _myCrowdLevel;
      setState(() {
        if (prev != null && (_crowdCounts[prev] ?? 0) > 0) _crowdCounts[prev] = _crowdCounts[prev]! - 1;
        _crowdCounts[level] = (_crowdCounts[level] ?? 0) + 1;
        _myCrowdLevel = level;
      });
      ErrorHandler.showSuccessSnackBar(context, 'شكراً لمشاركتك حالة الزحام');
    } catch (e) {
      if (mounted) ErrorHandler.showErrorSnackBar(context, e);
    } finally {
      if (mounted) setState(() => _isVotingCrowd = false);
    }
  }

  String? _dominantCrowd() {
    String? best;
    var maxVotes = 0;
    _crowdCounts.forEach((k, v) { if (v > maxVotes) { maxVotes = v; best = k; } });
    return maxVotes > 0 ? best : null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MosqueCheckinCard(
          loaded: _loaded,
          checkinCount: _checkinCount,
          hasCheckedIn: _hasCheckedIn,
          isBusy: _isTogglingCheckin,
          onToggle: _toggleCheckin,
        ),
        const SizedBox(height: 12),
        MosqueCrowdCard(
          crowdCounts: _crowdCounts,
          myCrowdLevel: _myCrowdLevel,
          dominant: _dominantCrowd(),
          onVote: _voteCrowd,
        ),
      ],
    );
  }
}
