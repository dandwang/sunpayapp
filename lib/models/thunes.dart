import 'package:freezed_annotation/freezed_annotation.dart';

import '../common/json_converters.dart';

part 'thunes.freezed.dart';
part 'thunes.g.dart';

@freezed
abstract class ThunesContact with _$ThunesContact {
  const ThunesContact._();

  factory ThunesContact({
    required String avatar,
    required String name,
    required String account,
    @EpochDateTimeConverter()
    required DateTime lastTransferDate,
  }) = _ThunesContact;

  factory ThunesContact.fromJson(Map<String, dynamic> json) =>
      _$ThunesContactFromJson(json);
}
