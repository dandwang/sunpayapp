import 'package:freezed_annotation/freezed_annotation.dart';

part 'paginations.freezed.dart';
part 'paginations.g.dart';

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

@Freezed(genericArgumentFactories: true)
abstract class LimitedPagination<T> with _$LimitedPagination<T> {
  const LimitedPagination._();

  factory LimitedPagination({
    int? lastId,
    required bool hasMoreItems,
    required List<T> items,
  }) = _LimitedPagination;

  LimitedPagination<T> mergeLastItems(List<T> lastItems) =>
      copyWith(items: [...lastItems, ...items]);
}
