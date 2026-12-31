import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wassal/core/constants/app_strings.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';

String buildMosqueShareText(MosqueEntity mosque) {
  final mapsUrl =
      'https://www.google.com/maps/dir/?api=1&destination=${mosque.latitude},${mosque.longitude}';
  final duaLine = switch (mosque.duaRepetition) {
    DuaRepetition.always => 'يدعو الإمام بتزويج الشباب دائماً',
    DuaRepetition.sometimes => 'يدعو الإمام بتزويج الشباب أحياناً',
    DuaRepetition.never => '',
  };
  final address = (mosque.detailedAddress?.trim().isNotEmpty == true)
      ? mosque.detailedAddress!.trim()
      : (mosque.formattedAddress?.trim().isNotEmpty == true)
          ? mosque.formattedAddress!.trim()
          : '';
  return [
    'مسجد ${mosque.name} — ${mosque.city}',
    if (duaLine.isNotEmpty) duaLine,
    if (address.isNotEmpty) 'العنوان: $address',
    'الموقع: $mapsUrl',
    '',
    'عبر تطبيق ${AppStrings.appName}',
  ].join('\n');
}

Rect? computeShareOrigin(BuildContext context) {
  final box = context.findRenderObject() as RenderBox?;
  return box == null ? null : box.localToGlobal(Offset.zero) & box.size;
}

Future<String?> captureAndShareStoryImage({
  required GlobalKey cardKey,
  required MosqueEntity mosque,
  required Rect? origin,
}) async {
  await WidgetsBinding.instance.endOfFrame;
  final boundary = cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) return 'تم نسخ تفاصيل المسجد للمشاركة';
  final ui.Image image = await boundary.toImage(pixelRatio: 3.5);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  if (byteData == null) return 'تم نسخ تفاصيل المسجد للمشاركة';
  final file = File('${Directory.systemTemp.path}/wassal_story_${mosque.id}.png');
  await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
  await Share.shareXFiles(
    [XFile(file.path, mimeType: 'image/png')],
    text: 'مسجد ${mosque.name} — ${mosque.city}',
    sharePositionOrigin: origin,
  );
  return null;
}

Future<void> copyMosqueShareText(MosqueEntity mosque) =>
    Clipboard.setData(ClipboardData(text: buildMosqueShareText(mosque)));
