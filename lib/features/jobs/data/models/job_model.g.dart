// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JobModel _$JobModelFromJson(Map<String, dynamic> json) => JobModel(
  id: json['_id'] as String?,
  title: json['title'] as String?,
  description: json['description'] as String?,
  requirements: (json['requirements'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  responsibilities: (json['responsibilities'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  skills: (json['skills'] as List<dynamic>?)?.map((e) => e as String).toList(),
  industry: json['industry'] as String?,
  roleCategory: json['roleCategory'] as String?,
  location: json['location'] == null
      ? null
      : LocationModel.fromJson(json['location'] as Map<String, dynamic>),
  salary: json['salary'] == null
      ? null
      : SalaryModel.fromJson(json['salary'] as Map<String, dynamic>),
  openings: (json['openings'] as num?)?.toInt(),
  experienceLevel: $enumDecodeNullable(
    _$ExperienceLevelEnumMap,
    json['experienceLevel'],
  ),
  visibility: $enumDecodeNullable(_$JobVisibilityEnumMap, json['visibility']),
  applicationType: $enumDecodeNullable(
    _$ApplicationTypeEnumMap,
    json['applicationType'],
  ),
  applicationDeadline: json['applicationDeadline'] == null
      ? null
      : DateTime.parse(json['applicationDeadline'] as String),
  status: $enumDecodeNullable(_$JobStatusEnumMap, json['status']),
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
  creatorId: json['creatorId'] as String?,
  isSaved: json['isSaved'] as bool?,
  job: json['job'] == null
      ? null
      : JobModel.fromJson(json['job'] as Map<String, dynamic>),
  jobId: json['jobId'] as String?,
  creatorInfo: json['creatorInfo'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$JobModelToJson(JobModel instance) => <String, dynamic>{
  '_id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'requirements': instance.requirements,
  'responsibilities': instance.responsibilities,
  'skills': instance.skills,
  'industry': instance.industry,
  'roleCategory': instance.roleCategory,
  'location': instance.location,
  'salary': instance.salary,
  'openings': instance.openings,
  'experienceLevel': _$ExperienceLevelEnumMap[instance.experienceLevel],
  'visibility': _$JobVisibilityEnumMap[instance.visibility],
  'applicationType': _$ApplicationTypeEnumMap[instance.applicationType],
  'applicationDeadline': instance.applicationDeadline?.toIso8601String(),
  'status': _$JobStatusEnumMap[instance.status],
  'createdAt': instance.createdAt?.toIso8601String(),
  'creatorId': instance.creatorId,
  'isSaved': instance.isSaved,
  'job': instance.job,
  'jobId': instance.jobId,
  'creatorInfo': instance.creatorInfo,
};

const _$ExperienceLevelEnumMap = {
  ExperienceLevel.fresher: 'fresher',
  ExperienceLevel.junior: 'junior',
  ExperienceLevel.mid: 'mid',
  ExperienceLevel.senior: 'senior',
};

const _$JobVisibilityEnumMap = {
  JobVisibility.public: 'public',
  JobVisibility.private: 'private',
};

const _$ApplicationTypeEnumMap = {
  ApplicationType.public_apply: 'public_apply',
  ApplicationType.offer_only: 'offer_only',
};

const _$JobStatusEnumMap = {
  JobStatus.active: 'active',
  JobStatus.closed: 'closed',
  JobStatus.expired: 'expired',
  JobStatus.draft: 'draft',
};
