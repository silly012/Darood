// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationDto _$NotificationDtoFromJson(Map<String, dynamic> json) =>
    NotificationDto(
      id: json['id'] as String?,
      title: json['title'] as String?,
      body: json['body'] as String?,
      image: json['image'] as String?,
      link: json['link'] as String?,
      receivedAt: NotificationDto.dateFromJson(json['receivedAt'] as String?),
      createdAt: NotificationDto.dateFromJson(json['createdAt'] as String?),
      updatedAt: NotificationDto.dateFromJson(json['updatedAt'] as String?),
      seen: json['is_read'] as bool? ?? false,
    );

Map<String, dynamic> _$NotificationDtoToJson(NotificationDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'body': instance.body,
      'image': instance.image,
      'link': instance.link,
      'receivedAt': NotificationDto.dateToJson(instance.receivedAt),
      'is_read': instance.seen,
    };
