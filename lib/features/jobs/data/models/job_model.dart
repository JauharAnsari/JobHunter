import 'package:json_annotation/json_annotation.dart';
import 'location_model.dart';
import 'salary_model.dart';
import '../../domain/entities/job_enums.dart';

part 'job_model.g.dart';

@JsonSerializable()
class JobModel {
  @JsonKey(name: '_id')
  final String? id;
  final String? title;
  final String? description;
  final List<String>? requirements;
  final List<String>? responsibilities;
  final List<String>? skills;
  final String? industry;
  final String? roleCategory;
  final LocationModel? location;
  final SalaryModel? salary;
  final int? openings;
  final ExperienceLevel? experienceLevel;
  final JobVisibility? visibility;
  final ApplicationType? applicationType;
  final DateTime? applicationDeadline;
  final JobStatus? status;
  final DateTime? createdAt;
  final String? creatorId;
  final bool? isSaved;
  final JobModel? job;
  final String? jobId;
  final Map<String, dynamic>? creatorInfo;

  JobModel({
    this.id,
    this.title,
    this.description,
    this.requirements,
    this.responsibilities,
    this.skills,
    this.industry,
    this.roleCategory,
    this.location,
    this.salary,
    this.openings,
    this.experienceLevel,
    this.visibility,
    this.applicationType,
    this.applicationDeadline,
    this.status,
    this.createdAt,
    this.creatorId,
    this.isSaved,
    this.job,
    this.jobId,
    this.creatorInfo,
  });

  // Helper to get job details even if they are nested (common in "Saved Jobs" responses)
  JobModel get displayJob => job ?? this;
  
  // Specific getters for the structure provided by the user
  String? get actualJobId => job?.jobId ?? jobId ?? id;
  String? get creatorName => job?.creatorInfo?['name'] ?? creatorInfo?['name'] ?? industry;

  factory JobModel.fromJson(Map<String, dynamic> json) =>
      _$JobModelFromJson(json);
  Map<String, dynamic> toJson() => _$JobModelToJson(this);
}
