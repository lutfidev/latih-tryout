import 'json.dart';

/// Daftar berhalaman Laravel: `data`, `links`, `meta`.
class Paginated<T> {
  const Paginated({
    required this.data,
    required this.meta,
    this.extra = const {},
  });

  final List<T> data;
  final PaginationMeta meta;

  /// Field `meta` tambahan (contoh `weighted_subtests` di review).
  final Json extra;

  bool get hasNext => meta.currentPage < meta.lastPage;

  factory Paginated.fromJson(Json json, T Function(Json json) parse) {
    final meta = json['meta'] == null
        ? const <String, dynamic>{}
        : asJson(json['meta']);
    return Paginated(
      data: asList(json['data'], parse),
      meta: PaginationMeta.fromJson(meta),
      extra: meta,
    );
  }
}

class PaginationMeta {
  const PaginationMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.from,
    this.to,
  });

  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int? from;
  final int? to;

  factory PaginationMeta.fromJson(Json json) => PaginationMeta(
    currentPage: asIntOrNull(json['current_page']) ?? 1,
    lastPage: asIntOrNull(json['last_page']) ?? 1,
    perPage: asIntOrNull(json['per_page']) ?? 0,
    total: asIntOrNull(json['total']) ?? 0,
    from: asIntOrNull(json['from']),
    to: asIntOrNull(json['to']),
  );
}
