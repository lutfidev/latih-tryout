/// Pembantu kecil untuk membaca JSON API dengan tipe yang ketat.
typedef Json = Map<String, dynamic>;

Json asJson(Object? value) => (value as Map).cast<String, dynamic>();

List<T> asList<T>(Object? value, T Function(Json json) parse) => value == null
    ? <T>[]
    : (value as List).map((e) => parse(asJson(e))).toList();

DateTime parseDate(Object? value) => DateTime.parse(value as String);

DateTime? parseDateOrNull(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

int? asIntOrNull(Object? value) => (value as num?)?.toInt();
