import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/core/constants/pricing.dart';
import 'package:raay/data/models/models.dart';

/// Holds the active survey draft across Create screens (05, 16, 06, 17, 18, 22, 07).
class SurveyDraftState {
  const SurveyDraftState({
    required this.draft,
    this.previousAiQuestions,
    this.aiStudyDescription = '',
    this.fromAi = false,
  });

  final SurveyModel draft;
  final List<QuestionModel>? previousAiQuestions;
  final String aiStudyDescription;
  final bool fromAi;

  SurveyDraftState copyWith({
    SurveyModel? draft,
    List<QuestionModel>? previousAiQuestions,
    bool clearPreviousAi = false,
    String? aiStudyDescription,
    bool? fromAi,
  }) {
    return SurveyDraftState(
      draft: draft ?? this.draft,
      previousAiQuestions: clearPreviousAi
          ? null
          : (previousAiQuestions ?? this.previousAiQuestions),
      aiStudyDescription: aiStudyDescription ?? this.aiStudyDescription,
      fromAi: fromAi ?? this.fromAi,
    );
  }
}

class SurveyDraftNotifier extends StateNotifier<SurveyDraftState> {
  SurveyDraftNotifier(this._ref) : super(SurveyDraftState(draft: _emptyDraft(_ref)));

  final Ref _ref;

  static SurveyModel _emptyDraft(Ref ref) {
    final user = ref.read(authRepositoryProvider).currentUser;
    return SurveyModel(
      id: 'srv_${DateTime.now().millisecondsSinceEpoch}',
      ownerId: user?.uid ?? 'user_draft',
      ownerShortName: user?.displayName ?? 'Researcher',
      ownerReputation: user?.reputation ?? 4.0,
      ownerStudiesCount: user?.createdCount ?? 0,
      title: '',
      description: '',
      audience: const SurveyAudience(
        group: AudienceGroup.universityStudents,
        ageMin: 18,
        ageMax: 25,
      ),
      targetResponses: 150,
      estimatedMinutes: 5,
      mode: CollectionMode.exchange,
      status: SurveyStatus.draft,
      closeRule: CloseRule.target,
      anonymous: true,
      access: SurveyAccess.community,
      questions: const [],
      createdAt: DateTime.now(),
    );
  }

  void startNew() {
    state = SurveyDraftState(draft: _emptyDraft(_ref));
  }

  void loadExisting(SurveyModel survey, {bool fromAi = false}) {
    state = SurveyDraftState(draft: survey, fromAi: fromAi);
  }

  void loadTemplate(SurveyTemplate template) {
    final base = _emptyDraft(_ref);
    state = SurveyDraftState(
      draft: base.copyWith(
        title: template.name,
        estimatedMinutes: template.minutes,
        questions: [
          for (var i = 0; i < template.questions.length; i++)
            template.questions[i].copyWith(
              id: 'q_${DateTime.now().millisecondsSinceEpoch}_$i',
              order: i,
            ),
        ],
      ),
      fromAi: false,
    );
  }

  void setAiDraft({
    required String description,
    required AudienceGroup audience,
    required int targetResponses,
    required List<QuestionModel> questions,
  }) {
    final base = _emptyDraft(_ref);
    final shortTitle = description.trim().split(RegExp(r'[.?!\n]')).first.trim();
    final title = shortTitle.length > 60 ? shortTitle.substring(0, 60) : shortTitle;
    final minutes = (questions.length * 0.5).ceil().clamp(2, 20);
    state = SurveyDraftState(
      draft: base.copyWith(
        title: title.length >= 3 ? title : 'AI Research Survey',
        description: description.trim(),
        audience: SurveyAudience(group: audience),
        targetResponses: targetResponses,
        estimatedMinutes: minutes,
        questions: questions,
      ),
      aiStudyDescription: description,
      fromAi: true,
    );
  }

  void replaceAiQuestions(List<QuestionModel> nextQuestions) {
    final minutes = (nextQuestions.length * 0.5).ceil().clamp(2, 20);
    state = state.copyWith(
      previousAiQuestions: List<QuestionModel>.from(state.draft.questions),
      draft: state.draft.copyWith(
        questions: nextQuestions,
        estimatedMinutes: minutes,
      ),
    );
  }

  void undoAiReprompt() {
    final prev = state.previousAiQuestions;
    if (prev == null) return;
    state = state.copyWith(
      draft: state.draft.copyWith(questions: prev),
      clearPreviousAi: true,
    );
  }

  void updateMeta({
    String? title,
    String? description,
    SurveyAudience? audience,
    int? targetResponses,
  }) {
    state = state.copyWith(
      draft: state.draft.copyWith(
        title: title,
        description: description,
        audience: audience,
        targetResponses: targetResponses,
      ),
    );
  }

  void upsertQuestion(QuestionModel question) {
    final list = List<QuestionModel>.from(state.draft.questions);
    final idx = list.indexWhere((q) => q.id == question.id);
    if (idx >= 0) {
      list[idx] = question;
    } else {
      list.add(question.copyWith(order: list.length));
    }
    _setQuestions(list);
  }

  ({QuestionModel removed, int index})? removeQuestion(String id) {
    final list = List<QuestionModel>.from(state.draft.questions);
    final idx = list.indexWhere((q) => q.id == id);
    if (idx < 0) return null;
    final removed = list.removeAt(idx);
    _setQuestions(list);
    return (removed: removed, index: idx);
  }

  void insertQuestionAt(int index, QuestionModel question) {
    final list = List<QuestionModel>.from(state.draft.questions);
    final safeIdx = index.clamp(0, list.length);
    list.insert(safeIdx, question);
    _setQuestions(list);
  }

  void reorderQuestions(int oldIndex, int newIndex) {
    final list = List<QuestionModel>.from(state.draft.questions);
    var target = newIndex;
    if (target > oldIndex) target -= 1;
    final item = list.removeAt(oldIndex);
    list.insert(target, item);
    _setQuestions(list);
  }

  void appendQuestions(List<QuestionModel> extras) {
    final list = List<QuestionModel>.from(state.draft.questions);
    for (var i = 0; i < extras.length; i++) {
      list.add(
        extras[i].copyWith(
          id: 'demo_${DateTime.now().millisecondsSinceEpoch}_$i',
          order: list.length,
        ),
      );
    }
    _setQuestions(list);
  }

  void _setQuestions(List<QuestionModel> list) {
    final normalized = [
      for (var i = 0; i < list.length; i++) list[i].copyWith(order: i),
    ];
    final minutes = (normalized.length * 0.5).ceil().clamp(2, 20);
    state = state.copyWith(
      draft: state.draft.copyWith(
        questions: normalized,
        estimatedMinutes: minutes,
      ),
    );
  }

  Future<void> saveDraftToRepository() async {
    final user = _ref.read(authRepositoryProvider).currentUser;
    if (user == null) return;
    final draft = state.draft;
    if (draft.title.trim().isEmpty && draft.questions.isEmpty) return;
    final toSave = draft.copyWith(
      title: draft.title.trim().isEmpty ? 'Untitled draft' : draft.title.trim(),
    );
    await _ref.read(surveyRepositoryProvider).saveDraft(toSave);
    _ref.read(dataVersionProvider.notifier).state++;
  }
}

final surveyDraftProvider =
    StateNotifierProvider<SurveyDraftNotifier, SurveyDraftState>(
  (ref) => SurveyDraftNotifier(ref),
);
