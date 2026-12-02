class IngredientModel {
  final String id;
  final String name;
  final bool isEssential;
  final String? substituteName;
  final String? substituteNote;

  const IngredientModel({
    required this.id,
    required this.name,
    required this.isEssential,
    this.substituteName,
    this.substituteNote,
  });

  factory IngredientModel.fromJson(Map<String, dynamic> json) {
    return IngredientModel(
      id: json['id'] as String,
      name: json['name'] as String,
      isEssential: json['is_essential'] as bool? ?? true,
      substituteName: json['substitute_name'] as String?,
      substituteNote: json['substitute_note'] as String?,
    );
  }
}

/// الموديل اللي هيتعرض في الـ UI لكل مكون ناقص
class MissingIngredientDetail {
  final String name;
  final bool canSubstitute;
  final String? substituteName;
  final String? note;

  const MissingIngredientDetail({
    required this.name,
    required this.canSubstitute,
    this.substituteName,
    this.note,
  });
}
