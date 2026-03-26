import 'package:flutter/services.dart';

import '../../common/extensions/string.dart';
import '../../common/providers/values.dart';
import '../../common/regular_expressions.dart';
import '../../i18n/strings.g.dart';
import 'keys.dart';

enum ThunesFieldType { credit, beneficiary, sender }

sealed class ThunesField {
  ThunesKey get key;
  String get localizedKeyName;

  String? get hint => switch (key) {
    ThunesKey.firstname ||
    ThunesKey.middlename ||
    ThunesKey.lastname ||
    ThunesKey.lastname2 ||
    ThunesKey.city => t.thunes.hint.inputLetters,
    ThunesKey.dateOfBirth ||
    ThunesKey.idDeliveryDate ||
    ThunesKey.idExpirationDate => t.thunes.hint.select,
    _ => t.thunes.hint.input,
  };

  int? get maxLength => switch (key) {
    ThunesKey.lastname ||
    ThunesKey.firstname ||
    ThunesKey.middlename ||
    ThunesKey.lastname2 => 20,
    ThunesKey.nativename => 40,
    ThunesKey.code || ThunesKey.idNumber => 18,
    ThunesKey.cardNumber || ThunesKey.bankAccountNumber => 19,
    ThunesKey.branchNumber => 12,
    ThunesKey.email => 64,
    ThunesKey.provinceState => 50,
    ThunesKey.city => 50,
    ThunesKey.address => 160,
    ThunesKey.postalCode => 20,
    _ => null,
  };

  TextInputType? get keyboardType => switch (key) {
    ThunesKey.lastname ||
    ThunesKey.firstname ||
    ThunesKey.middlename ||
    ThunesKey.lastname2 => TextInputType.emailAddress,
    ThunesKey.nativename => TextInputType.name,
    ThunesKey.email => TextInputType.emailAddress,
    ThunesKey.cardNumber || ThunesKey.bankAccountNumber => TextInputType.number,
    _ => null,
  };

  const ThunesField();

  factory ThunesField.fromType({
    required ThunesFieldType type,
    required String underlyingValue,
  }) => switch (type) {
    ThunesFieldType.credit => ThunesCreditField(
      ThunesKey.fromUnderlyingValue(underlyingValue),
    ),
    ThunesFieldType.beneficiary => ThunesBeneficiaryField(
      ThunesKey.fromUnderlyingValue(underlyingValue),
    ),
    ThunesFieldType.sender => ThunesSenderField(
      ThunesKey.fromUnderlyingValue(underlyingValue),
    ),
  };

  static List<ThunesField> fieldsFrom1DArrayString({
    required ThunesFieldType type,
    required String oneDArrayString,
  }) => oneDArrayString
      .trimBrackets()
      .split(',')
      .map((e) => ThunesField.fromType(type: type, underlyingValue: e.trim()))
      .toList();

  static List<List<ThunesField>> fieldsListFrom2DArrayString({
    required ThunesFieldType type,
    required String twoDArrayString,
  }) {
    final matches = regexThunesFieldsList.allMatches(
      twoDArrayString.trimBrackets(),
    );
    return [
      for (final match in matches)
        ThunesField.fieldsFrom1DArrayString(
          type: type,
          oneDArrayString: match[0]!,
        ),
    ];
  }

  static const selectedIndexOfFieldsListProviderIdSuffix =
      'selectedIndexOfFieldsList';

  static NullableValueProvider<int> selectedIndexOfFieldsListProvider(
    ThunesFieldType type,
  ) => switch (type) {
    ThunesFieldType.credit =>
      ThunesCreditField.selectedIndexOfFieldsListProvider,
    ThunesFieldType.beneficiary =>
      ThunesBeneficiaryField.selectedIndexOfFieldsListProvider,
    ThunesFieldType.sender =>
      ThunesSenderField.selectedIndexOfFieldsListProvider,
  };

  ValueProvider<String> get inputTextProvider =>
      valueProvider<String>('$runtimeType.${key.name}.input', initialValue: '');
  ValueProvider<String> get resetInputProvider => valueProvider<String>(
    '$runtimeType.${key.name}.reset',
    initialValue: '',
    alwaysUpdateState: true,
  );
  NullableValueProvider<String> get selectedValueProvider =>
      nullableValueProvider('$runtimeType.${key.name}.select');

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ThunesField &&
          runtimeType == other.runtimeType &&
          key.underlyingValue == other.key.underlyingValue;

  @override
  int get hashCode => key.underlyingValue.hashCode;
}

class ThunesCreditField extends ThunesField {
  final ThunesKey thunesKey;

  const ThunesCreditField(this.thunesKey);

  static NullableValueProvider<int> selectedIndexOfFieldsListProvider =
      nullableValueProvider<int>(
        'credit.${ThunesField.selectedIndexOfFieldsListProviderIdSuffix}',
        alwaysUpdateState: true,
      );

  @override
  ThunesKey get key => thunesKey;

  @override
  String get localizedKeyName =>
      t['thunes.credit.${thunesKey.underlyingValue}'];
}

class ThunesBeneficiaryField extends ThunesField {
  final ThunesKey thunesKey;

  const ThunesBeneficiaryField(this.thunesKey);

  static NullableValueProvider<int> selectedIndexOfFieldsListProvider =
      nullableValueProvider<int>(
        'beneficiary.${ThunesField.selectedIndexOfFieldsListProviderIdSuffix}',
        alwaysUpdateState: true,
      );

  @override
  ThunesKey get key => thunesKey;

  @override
  String get localizedKeyName =>
      t['thunes.beneficiary.${thunesKey.underlyingValue}'];
}

class ThunesSenderField extends ThunesField {
  final ThunesKey thunesKey;

  const ThunesSenderField(this.thunesKey);

  static NullableValueProvider<int> selectedIndexOfFieldsListProvider =
      nullableValueProvider<int>(
        'sender.${ThunesField.selectedIndexOfFieldsListProviderIdSuffix}',
        alwaysUpdateState: true,
      );

  @override
  ThunesKey get key => thunesKey;

  @override
  String get localizedKeyName =>
      t['thunes.sender.${thunesKey.underlyingValue}'];
}

extension on String {
  String trimBrackets() {
    final trimmed = trim();
    assert(trimmed.startsWith('[') && trimmed.endsWith(']'));
    return trimmed.trimStart('[').trimEnd(']');
  }
}
