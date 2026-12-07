/// Supported survey question types (Section 7.1).
enum QuestionType {
  dropdown,
  likert,
  singleChoice,
  multiChoice,
  openText,
  rating,
  yesNo;

  String get jsonKey => switch (this) {
    QuestionType.dropdown => 'dropdown',
    QuestionType.likert => 'likert',
    QuestionType.singleChoice => 'single_choice',
    QuestionType.multiChoice => 'multi_choice',
    QuestionType.openText => 'open_text',
    QuestionType.rating => 'rating',
    QuestionType.yesNo => 'yes_no',
  };

  static QuestionType fromJsonKey(String key) => switch (key) {
    'dropdown' => QuestionType.dropdown,
    'likert' => QuestionType.likert,
    'single_choice' || 'singleChoice' => QuestionType.singleChoice,
    'multi_choice' || 'multiChoice' => QuestionType.multiChoice,
    'open_text' || 'openText' => QuestionType.openText,
    'rating' => QuestionType.rating,
    'yes_no' || 'yesNo' => QuestionType.yesNo,
    _ => QuestionType.singleChoice,
  };
}

/// Embedded survey question model.
class QuestionModel {
  const QuestionModel({
    required this.id,
    required this.type,
    required this.text,
    this.options = const [],
    this.scaleMinLabel = 'Strongly disagree',
    this.scaleMaxLabel = 'Strongly agree',
    this.required = true,
    this.isAttentionCheck = false,
    this.correctAnswer,
    this.maxLength = 500,
    this.order = 0,
  });

  final String id;
  final QuestionType type;
  final String text;
  final List<String> options;
  final String scaleMinLabel;
  final String scaleMaxLabel;
  final bool required;
  final bool isAttentionCheck;
  final String? correctAnswer;
  final int maxLength;
  final int order;

  bool get isScaleOrChoice =>
      type == QuestionType.likert ||
      type == QuestionType.rating ||
      type == QuestionType.singleChoice ||
      type == QuestionType.dropdown ||
      type == QuestionType.yesNo;

  QuestionModel copyWith({
    String? id,
    QuestionType? type,
    String? text,
    List<String>? options,
    String? scaleMinLabel,
    String? scaleMaxLabel,
    bool? required,
    bool? isAttentionCheck,
    String? correctAnswer,
    int? maxLength,
    int? order,
  }) {
    return QuestionModel(
      id: id ?? this.id,
      type: type ?? this.type,
      text: text ?? this.text,
      options: options ?? this.options,
      scaleMinLabel: scaleMinLabel ?? this.scaleMinLabel,
      scaleMaxLabel: scaleMaxLabel ?? this.scaleMaxLabel,
      required: required ?? this.required,
      isAttentionCheck: isAttentionCheck ?? this.isAttentionCheck,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      maxLength: maxLength ?? this.maxLength,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.jsonKey,
    'text': text,
    'options': options,
    'scaleLabels': {'min': scaleMinLabel, 'max': scaleMaxLabel},
    'required': required,
    'isAttentionCheck': isAttentionCheck,
    'correctAnswer': correctAnswer,
    'maxLength': maxLength,
    'order': order,
  };

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    final scaleMap = json['scaleLabels'] as Map?;
    return QuestionModel(
      id: json['id'] as String,
      type: QuestionType.fromJsonKey(json['type'] as String),
      text: json['text'] as String,
      options: (json['options'] as List?)?.cast<String>() ?? const [],
      scaleMinLabel: scaleMap?['min'] as String? ?? 'Strongly disagree',
      scaleMaxLabel: scaleMap?['max'] as String? ?? 'Strongly agree',
      required: json['required'] as bool? ?? true,
      isAttentionCheck: json['isAttentionCheck'] as bool? ?? false,
      correctAnswer: json['correctAnswer'] as String?,
      maxLength: (json['maxLength'] as num?)?.toInt() ?? 500,
      order: (json['order'] as num?)?.toInt() ?? 0,
    );
  }
}
