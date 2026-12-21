import 'package:equatable/equatable.dart';

import 'json.dart';

/// Skema `User`.
class User extends Equatable {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.participantNumber,
    this.birthDate,
  });

  final int id;
  final String name;
  final String email;

  /// Nomor peserta, contoh `SIM-26-0418-0731`.
  final String participantNumber;

  /// Tanggal kalender tanpa zona (`2001-03-14`), atau null.
  final String? birthDate;

  factory User.fromJson(Json json) => User(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String,
    email: json['email'] as String,
    participantNumber: json['participant_number'] as String,
    birthDate: json['birth_date'] as String?,
  );

  @override
  List<Object?> get props => [id, name, email, participantNumber, birthDate];
}

/// Skema `AuthResponse`: `token` hanya ada bila `device_name` dikirim.
class AuthResponse {
  const AuthResponse({required this.user, this.token});

  final User user;
  final String? token;

  factory AuthResponse.fromJson(Json json) => AuthResponse(
    user: User.fromJson(asJson(json['user'])),
    token: json['token'] as String?,
  );
}
