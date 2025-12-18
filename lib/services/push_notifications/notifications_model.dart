import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:intl/intl.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notifications_model.g.dart';

@JsonSerializable()
class NotificationDto extends Equatable {
  final String? id;
  final String? title;
  final String? body;
  final String? image;
  final String? link;
  @JsonKey(
    toJson: dateToJson,
    fromJson: dateFromJson,
  )
  final DateTime? receivedAt;
  @JsonKey(
    fromJson: dateFromJson,
    includeToJson: false,
  )
  final DateTime? createdAt;
  @JsonKey(
    fromJson: dateFromJson,
    includeToJson: false,
  )
  final DateTime? updatedAt;
  @JsonKey(name: 'is_read', defaultValue: false)
  final bool seen;

  const NotificationDto({
    this.id,
    this.title,
    this.body,
    this.image,
    this.link,
    this.receivedAt,
    this.createdAt,
    this.updatedAt,
    required this.seen,
  });
  factory NotificationDto.fromJson(Map<String, dynamic> json) =>
      _$NotificationDtoFromJson(json);
  Map<String, dynamic> toJson() => _$NotificationDtoToJson(this);

  factory NotificationDto.fromRemoteMessage(
    RemoteMessage message,
  ) {
    final id = message.messageId ?? '';
    final sentTime = message.sentTime ?? DateTime.now();
    late String title;
    late String body;
    late String? image;
    late String? link;

    title = message.notification?.title ?? message.data['title'] ?? '';
    body = message.notification?.body ?? message.data['body'] ?? '';
    image = message.data['image'] ?? message.data['CIO']?['push']?['image'];
    link = message.data['link'] ?? message.data['CIO']?['push']?['link'];

    return NotificationDto(
      id: id,
      title: title,
      body: body,
      image: image,
      link: link,
      receivedAt: sentTime,
      seen: false,
    );
  }

  String get toPayload => json.encode(toJson());

  factory NotificationDto.fromPayload(String payload) {
    return NotificationDto.fromJson(json.decode(payload));
  }

  NotificationDto copyWith({
    String? title,
    String? body,
    String? image,
    String? link,
    bool? seen,
    String? userAvatar,
  }) {
    return NotificationDto(
      id: id,
      receivedAt: receivedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
      title: title ?? this.title,
      body: body ?? this.body,
      image: image ?? this.image,
      link: link ?? this.link,
      seen: seen ?? this.seen,
    );
  }

  @override
  List<Object?> get props => [
        id,
        receivedAt,
        createdAt,
        updatedAt,
        title,
        body,
        image,
        link,
        seen,
      ];

  @override
  bool get stringify => true;

  @override
  String toString() => toJson().toString();

  NotificationDto markAsSeen() {
    return copyWith(seen: true);
  }

  static String? dateToJson(DateTime? date) {
    final utcDate = date?.toUtc();
    if (utcDate == null) return null;
    return DateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'").format(utcDate);
  }

  static DateTime? dateFromJson(String? date) {
    return DateTime.tryParse(date ?? '')?.toLocal();
  }
}
