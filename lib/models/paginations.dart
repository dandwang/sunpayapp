import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:quiver/iterables.dart' as quiver show partition;

part 'paginations.freezed.dart';

@Freezed(genericArgumentFactories: true)
abstract class Pagination<T> with _$Pagination<T> {
  const Pagination._();

  const factory Pagination({
    required int total,
    required int limit,
    required int skip,
    required List<T> items,
  }) = _Pagination;

  factory Pagination.fromJson(
    Map<String, dynamic> json,
    T Function(Object?) fromJsonT, [
    String itemsFieldName = 'items',
  ]) {
    return _Pagination<T>(
      total: (json['total'] as num).toInt(),
      limit: (json['limit'] as num).toInt(),
      skip: (json['skip'] as num).toInt(),
      items: (json[itemsFieldName] as List).map(fromJsonT).toList(),
    );
  }

  bool get hasMoreItems {
    return items.length < total;
  }

  int get pageNumber {
    return (skip / limit).toInt() + 1;
  }

  List<List<T>> partition(int size) => quiver.partition(items, size).toList();

  Pagination<T> merged(List<T> lastItems) =>
      copyWith(items: [...lastItems, ...items]);
}

// @Freezed(genericArgumentFactories: true)
// class Pagination<T> with _$Pagination<T> {
//   const Pagination._();

//   factory Pagination({
//     @JsonKey(name: 'pageIndex') required int pageNumber,
//     required int pageSize,
//     @JsonKey(name: 'totalNum') required int totalItems,
//     required int totalPages,
//     @JsonKey(name: 'rows') required List<T> items,
//   }) = _Pagination;

//   factory Pagination.fromJson(
//     Map<String, dynamic> json,
//     T Function(Object? json) fromJsonT,
//   ) =>
//       _$PaginationFromJson(json, fromJsonT);

//   bool get hasMoreItems {
//     return items.length < totalItems;
//   }
// }

// @freezed
// class Pagination with _$Pagination {
//   const Pagination._();

//   factory Pagination({
//     required int total,
//     required int skip,
//     required int limit,
//     List? items,
//   }) = _Pagination;

//   factory Pagination.fromJson(Map<String, dynamic> json) =>
//       _$PaginationFromJson(json);
// }
