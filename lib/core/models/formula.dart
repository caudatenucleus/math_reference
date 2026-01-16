/// Represents a mathematical formula with its visualization parameters
class Formula {
  final String id;
  final String category;
  final String latex;
  final String description;
  final String? hint;
  final Map<String, dynamic>? parameters;

  const Formula({
    required this.id,
    required this.category,
    required this.latex,
    required this.description,
    this.hint,
    this.parameters,
  });

  /// Create a formula from JSON data
  factory Formula.fromJson(Map<String, dynamic> json) {
    return Formula(
      id: json['id'] as String,
      category: json['category'] as String,
      latex: json['latex'] as String,
      description: json['description'] as String,
      hint: json['hint'] as String?,
      parameters: json['parameters'] as Map<String, dynamic>?,
    );
  }

  /// Convert formula to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'latex': latex,
      'description': description,
      if (hint != null) 'hint': hint,
      if (parameters != null) 'parameters': parameters,
    };
  }
}

/// Represents a category of formulas
class FormulaCategory {
  final String id;
  final String name;
  final String description;
  final String icon;
  final List<Formula> formulas;

  const FormulaCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.formulas,
  });
}

/// Represents user progress on a formula/category
class UserProgress {
  final String formulaId;
  final bool viewed;
  final bool practiced;
  final int quizScore;
  final DateTime? lastAccessed;

  const UserProgress({
    required this.formulaId,
    this.viewed = false,
    this.practiced = false,
    this.quizScore = 0,
    this.lastAccessed,
  });

  UserProgress copyWith({
    bool? viewed,
    bool? practiced,
    int? quizScore,
    DateTime? lastAccessed,
  }) {
    return UserProgress(
      formulaId: formulaId,
      viewed: viewed ?? this.viewed,
      practiced: practiced ?? this.practiced,
      quizScore: quizScore ?? this.quizScore,
      lastAccessed: lastAccessed ?? this.lastAccessed,
    );
  }
}
