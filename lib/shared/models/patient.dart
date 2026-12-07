import 'package:equatable/equatable.dart';

class Patient extends Equatable {
  final int id;
  final String name;
  final String phone;
  final String email;
  final String? dateOfBirth;
  final String? gender;
  final String? address;

  const Patient({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    this.dateOfBirth,
    this.gender,
    this.address,
  });

  Patient copyWith({
    int? id,
    String? name,
    String? phone,
    String? email,
    String? dateOfBirth,
    String? gender,
    String? address,
  }) {
    return Patient(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      address: address ?? this.address,
    );
  }

  @override
  List<Object?> get props => [id, name, phone, email, dateOfBirth, gender, address];
}
