import 'package:freezed_annotation/freezed_annotation.dart';

part 'paginations.freezed.dart';
part 'paginations.g.dart';

// @Freezed(genericArgumentFactories: true)
// abstract class Pagination<T> with _$Pagination<T> {
//   const Pagination._();

//   const factory Pagination({
//     required int total,
//     required int limit,
//     required int skip,
//     required List<T> items,
//   }) = _Pagination;

//   factory Pagination.fromJson(
//     Map<String, dynamic> json,
//     T Function(Object?) fromJsonT, [
//     String itemsFieldName = 'items',
//   ]) {
//     return _Pagination<T>(
//       total: (json['total'] as num).toInt(),
//       limit: (json['limit'] as num).toInt(),
//       skip: (json['skip'] as num).toInt(),
//       items: (json[itemsFieldName] as List).map(fromJsonT).toList(),
//     );
//   }

//   bool get hasMoreItems {
//     return items.length < total;
//   }

//   int get pageNumber {
//     return (skip / limit).toInt() + 1;
//   }

//   List<List<T>> partition(int size) => quiver.partition(items, size).toList();

//   Pagination<T> merged(List<T> lastItems) =>
//       copyWith(items: [...lastItems, ...items]);
// }

@Freezed(genericArgumentFactories: true)
abstract class Pagination<T> with _$Pagination<T> {
  const Pagination._();

  factory Pagination({
    @JsonKey(name: 'pageIndex') required int pageNumber,
    required int pageSize,
    @JsonKey(name: 'totalNum') required int totalItems,
    required int totalPages,
    @JsonKey(name: 'rows') required List<T> items,
  }) = _Pagination;

  factory Pagination.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) => _$PaginationFromJson(json, fromJsonT);

  bool get hasMoreItems {
    return items.length < totalItems;
  }

  Pagination<T> mergeLastItems(List<T> lastItems) =>
      copyWith(items: [...lastItems, ...items]);
}
