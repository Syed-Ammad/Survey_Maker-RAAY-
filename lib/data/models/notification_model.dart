/// In-app notification item for researcher & respondent updates.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.uid,
    required this.title,
    required this.body,
    required this.createdAt,
    this.route,
    this.read = false,
  });

  final String id;
  final String uid;
  final String title;
  final String body;
  final DateTime createdAt;
  final String? route;
  final bool read;

  AppNotification copyWith({bool? read}) => AppNotification(
    id: id,
    uid: uid,
    title: title,
    body: body,
    createdAt: createdAt,
    route: route,
    read: read ?? this.read,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'uid': uid,
    'title': title,
    'body': body,
    'createdAt': createdAt.toIso8601String(),
    'route': route,
    'read': read,
  };

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
    id: json['id'] as String,
    uid: json['uid'] as String,
    title: json['title'] as String,
    body: json['body'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    route: json['route'] as String?,
    read: json['read'] as bool? ?? false,
  );
}
