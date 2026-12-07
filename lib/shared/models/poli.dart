import 'package:equatable/equatable.dart';

class Poli extends Equatable {
  final int id;
  final String name;
  final String description;
  final String iconName;
  final String? imageAsset;
  final bool active;

  const Poli({
    required this.id,
    required this.name,
    required this.description,
    required this.iconName,
    this.imageAsset,
    this.active = true,
  });

  Poli copyWith({
    int? id,
    String? name,
    String? description,
    String? iconName,
    String? imageAsset,
    bool? active,
  }) {
    return Poli(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      imageAsset: imageAsset ?? this.imageAsset,
      active: active ?? this.active,
    );
  }

  @override
  List<Object?> get props =>
      [id, name, description, iconName, imageAsset, active];
}
