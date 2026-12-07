import 'package:equatable/equatable.dart';

class Doctor extends Equatable {
  final int id;
  final String name;
  final int poliId;
  final String specialization;
  final String? photoUrl;
  final String? photoAsset;
  final String? scheduleSummary;
  final double rating;
  final int priceOffline;
  final int priceOnline;
  final bool active;

  const Doctor({
    required this.id,
    required this.name,
    required this.poliId,
    required this.specialization,
    this.photoUrl,
    this.photoAsset,
    this.scheduleSummary,
    this.rating = 0.0,
    this.priceOffline = 0,
    this.priceOnline = 0,
    this.active = true,
  });

  Doctor copyWith({
    int? id,
    String? name,
    int? poliId,
    String? specialization,
    String? photoUrl,
    String? photoAsset,
    String? scheduleSummary,
    double? rating,
    int? priceOffline,
    int? priceOnline,
    bool? active,
  }) {
    return Doctor(
      id: id ?? this.id,
      name: name ?? this.name,
      poliId: poliId ?? this.poliId,
      specialization: specialization ?? this.specialization,
      photoUrl: photoUrl ?? this.photoUrl,
      photoAsset: photoAsset ?? this.photoAsset,
      scheduleSummary: scheduleSummary ?? this.scheduleSummary,
      rating: rating ?? this.rating,
      priceOffline: priceOffline ?? this.priceOffline,
      priceOnline: priceOnline ?? this.priceOnline,
      active: active ?? this.active,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        poliId,
        specialization,
        photoUrl,
        photoAsset,
        scheduleSummary,
        rating,
        priceOffline,
        priceOnline,
        active,
      ];
}
