// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JobResponse _$JobResponseFromJson(Map<String, dynamic> json) => JobResponse(
  success: json['success'] as bool?,
  nextCursor: json['nextCursor'] as String?,
  jobs: (json['jobs'] as List<dynamic>?)
      ?.map((e) => JobModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  jobsPosted: (json['jobsPosted'] as List<dynamic>?)
      ?.map((e) => JobModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  savedJobs: (json['savedJobs'] as List<dynamic>?)
      ?.map((e) => JobModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  jobsSaved: (json['jobsSaved'] as List<dynamic>?)
      ?.map((e) => JobModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  saved_jobs: (json['saved_jobs'] as List<dynamic>?)
      ?.map((e) => JobModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => JobModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  list_jobs: (json['list_jobs'] as List<dynamic>?)
      ?.map((e) => JobModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  saved: (json['saved'] as List<dynamic>?)
      ?.map((e) => JobModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$JobResponseToJson(JobResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'nextCursor': instance.nextCursor,
      'jobs': instance.jobs,
      'jobsPosted': instance.jobsPosted,
      'savedJobs': instance.savedJobs,
      'jobsSaved': instance.jobsSaved,
      'saved_jobs': instance.saved_jobs,
      'data': instance.data,
      'list_jobs': instance.list_jobs,
      'saved': instance.saved,
    };
