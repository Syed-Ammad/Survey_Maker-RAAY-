import 'dart:async';
import 'dart:convert';

import 'package:raay/data/models/models.dart';
import 'package:raay/data/repositories/mock/mock_seed.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shared in-memory state + JSON persistence for Mock Mode.
class MockStore {
  MockStore({this.prefs});

  static const String _storageKey = 'raay_mock_store_v1';

  final SharedPreferences? prefs;
  final StreamController<AppUser?> _userController =
      StreamController<AppUser?>.broadcast();

  bool _initialized = false;
  String? currentUid;
  final Map<String, AppUser> users = {};
  final Map<String, String> phoneToUid = {};
  final Map<String, Wallet> wallets = {};
  final List<LedgerEntry> ledger = [];
  final Map<String, SurveyModel> surveys = {};
  final List<SurveyResponse> responses = [];
  final Map<String, ShareLinkModel> shareLinks = {};
  final Map<String, Map<String, Object>> answerDrafts = {};
  final List<AppNotification> notifications = [];
  int responseCounter = 400;

  Stream<AppUser?> get userStream => _userController.stream;

  AppUser? get currentUser => currentUid != null ? users[currentUid] : null;

  void addNotification({
    required String uid,
    required String title,
    required String body,
    String? route,
  }) {
    notifications.insert(
      0,
      AppNotification(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}_${notifications.length}',
        uid: uid,
        title: title,
        body: body,
        route: route,
        createdAt: DateTime.now(),
      ),
    );
  }

  void ensureInitialized() {
    if (_initialized) return;
    _initialized = true;

    final raw = prefs?.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        _hydrate(jsonDecode(raw) as Map<String, dynamic>);
        return;
      } catch (_) {
        // Fall through to clean seed on corrupt local cache.
      }
    }
    _seedDefaults();
  }

  void _seedDefaults() {
    users
      ..clear()
      ..addAll(MockSeedData.buildUsers());
    phoneToUid
      ..clear()
      ..addAll({
        '+923001234512': MockSeedData.ayeshaUid,
        '+923011238821': MockSeedData.bilalUid,
        '+923021231920': MockSeedData.sanaUid,
        '+923031237740': MockSeedData.hamzaUid,
      });
    wallets
      ..clear()
      ..addAll(MockSeedData.buildWallets());
    ledger
      ..clear()
      ..addAll(MockSeedData.buildLedger());
    surveys
      ..clear()
      ..addEntries(MockSeedData.buildSurveys().map((s) => MapEntry(s.id, s)));
    responses
      ..clear()
      ..addAll(MockSeedData.buildResponses());
    shareLinks
      ..clear()
      ..addAll(MockSeedData.buildShareLinks());
    notifications
      ..clear()
      ..addAll([
        AppNotification(
          id: 'notif_seed_1',
          uid: MockSeedData.ayeshaUid,
          title: '6 responses flagged for review',
          body: 'Online learning survey has 6 flagged responses waiting for your decision.',
          route: '/surveys/${MockSeedData.onlineLearningSurveyId}/responses?filter=flagged',
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        AppNotification(
          id: 'notif_seed_2',
          uid: MockSeedData.ayeshaUid,
          title: 'Results report updated',
          body: '87 accepted responses are ready in charts and statistical CSV export.',
          route: '/surveys/${MockSeedData.onlineLearningSurveyId}/results',
          createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        ),
      ]);
    currentUid = null;
  }

  void _hydrate(Map<String, dynamic> data) {
    currentUid = data['currentUid'] as String?;
    responseCounter = (data['responseCounter'] as num?)?.toInt() ?? 400;

    users.clear();
    final rawUsers = data['users'] as Map? ?? const {};
    for (final entry in rawUsers.entries) {
      users[entry.key as String] = AppUser.fromJson(
        Map<String, dynamic>.from(entry.value as Map),
      );
    }

    phoneToUid.clear();
    final rawPhones = data['phoneToUid'] as Map? ?? const {};
    for (final entry in rawPhones.entries) {
      phoneToUid[entry.key as String] = entry.value as String;
    }

    wallets.clear();
    final rawWallets = data['wallets'] as Map? ?? const {};
    for (final entry in rawWallets.entries) {
      wallets[entry.key as String] = Wallet.fromJson(
        Map<String, dynamic>.from(entry.value as Map),
      );
    }

    ledger
      ..clear()
      ..addAll(
        (data['ledger'] as List? ?? const []).map(
          (e) => LedgerEntry.fromJson(Map<String, dynamic>.from(e as Map)),
        ),
      );

    surveys.clear();
    final rawSurveys = data['surveys'] as Map? ?? const {};
    for (final entry in rawSurveys.entries) {
      surveys[entry.key as String] = SurveyModel.fromJson(
        Map<String, dynamic>.from(entry.value as Map),
      );
    }

    responses
      ..clear()
      ..addAll(
        (data['responses'] as List? ?? const []).map(
          (e) => SurveyResponse.fromJson(Map<String, dynamic>.from(e as Map)),
        ),
      );

    shareLinks.clear();
    final rawShares = data['shareLinks'] as Map? ?? const {};
    for (final entry in rawShares.entries) {
      shareLinks[entry.key as String] = ShareLinkModel.fromJson(
        Map<String, dynamic>.from(entry.value as Map),
      );
    }

    answerDrafts.clear();
    final rawDrafts = data['answerDrafts'] as Map? ?? const {};
    for (final entry in rawDrafts.entries) {
      final map = Map<String, dynamic>.from(entry.value as Map);
      answerDrafts[entry.key as String] = map.map(
        (k, v) => MapEntry(k, v is List ? v.map((e) => e.toString()).toList() : v.toString()),
      );
    }

    notifications
      ..clear()
      ..addAll(
        (data['notifications'] as List? ?? const []).map(
          (e) => AppNotification.fromJson(Map<String, dynamic>.from(e as Map)),
        ),
      );
  }

  Future<void> persist() async {
    if (prefs == null) return;
    final payload = {
      'currentUid': currentUid,
      'responseCounter': responseCounter,
      'users': users.map((k, v) => MapEntry(k, v.toJson())),
      'phoneToUid': phoneToUid,
      'wallets': wallets.map((k, v) => MapEntry(k, v.toJson())),
      'ledger': ledger.map((e) => e.toJson()).toList(),
      'surveys': surveys.map((k, v) => MapEntry(k, v.toJson())),
      'responses': responses.map((e) => e.toJson()).toList(),
      'shareLinks': shareLinks.map((k, v) => MapEntry(k, v.toJson())),
      'answerDrafts': answerDrafts,
      'notifications': notifications.map((n) => n.toJson()).toList(),
    };
    await prefs!.setString(_storageKey, jsonEncode(payload));
  }

  void notifyUser() => _userController.add(currentUser);

  String nextDisplayCode() {
    responseCounter++;
    return '#${responseCounter.toString().padLeft(4, '0')}';
  }

  void dispose() {
    _userController.close();
  }
}
