// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'application_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApplicationResponse _$ApplicationResponseFromJson(Map<String, dynamic> json) =>
    ApplicationResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      jobs: (json['jobs'] as List<dynamic>?)
          ?.map((e) => ApplicationModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      applicants: (json['applicants'] as List<dynamic>?)
          ?.map((e) => ApplicationModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextCursor: json['nextCursor'] as String?,
    );

Map<String, dynamic> _$ApplicationResponseToJson(
  ApplicationResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'jobs': instance.jobs,
  'applicants': instance.applicants,
  'nextCursor': instance.nextCursor,
};
