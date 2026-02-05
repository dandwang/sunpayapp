// ignore_for_file: constant_identifier_names, constant_pattern_never_matches_value_type

import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../common/json_converters.dart';
import '../../extensions/date_time.dart';
import '../../i18n/strings.g.dart';
import '../../utils/colors.dart';

part 'models.freezed.dart';
part 'models.g.dart';

// 站内信 = Note

enum NoteType {
  TRANSACTION_NOTIFICATION,
  SYSTEM_NOTIFICATION;

  factory NoteType.fromName(String name) =>
      NoteType.values.firstWhere((x) => x.name == name.trim());
}

@freezed
abstract class NoteCount with _$NoteCount {
  const NoteCount._();

  const factory NoteCount({required String type, required int count}) =
      _NoteCount;

  factory NoteCount.fromJson(Map<String, dynamic> json) =>
      _$NoteCountFromJson(json);
}

@freezed
abstract class Note with _$Note {
  const Note._();

  const factory Note({
    required int id,
    required String type,
    String? status,
    required String title,
    String? content,
    String? summary,
    String? coverImg,
    @JsonKey(name: 'pushTime')
    @EpochDateTimeConverter()
    required DateTime createdDate,
  }) = _Note;

  factory Note.fromJson(Map<String, dynamic> json) => _$NoteFromJson(json);

  String get timeAgo => createdDate.timeAgo;
  bool get fromTemplate => isSystemType && (content?.startsWith('<') ?? false);
  bool get hasDetail => fromTemplate;
  bool get unread => status == 'UNREAD';
  bool get isSystemType => type == NoteType.SYSTEM_NOTIFICATION.name;
  NoteType get noteType => NoteType.fromName(type);
  Color get transactionBackgroundColor => const Color(0xFFA0FC91).withAlpha(30);
  Color get transactionTextColor => AppColors.primary;
  String get transactionText => title;
  String get titleText => fromTemplate ? t.notes.system : summary ?? '';
  String get scrollText {
    final text = fromTemplate ? summary : content;
    return (text?.isNotEmpty ?? false) ? text! : ' ' * 10;
  }
}
