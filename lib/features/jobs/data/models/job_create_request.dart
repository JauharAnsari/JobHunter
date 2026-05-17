import 'package:json_annotation/json_annotation.dart';
import 'location_model.dart';
import 'salary_model.dart';
import '../../domain/entities/job_enums.dart';

part 'job_create_request.g.dart';

@JsonSerializable(includeIfNull: false)
class JobCreateRequest {
  final String title;
  final String description;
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

  JobCreateRequest({
    required this.title,
    required this.description,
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
  });

  factory JobCreateRequest.fromJson(Map<String, dynamic> json) =>
      _$JobCreateRequestFromJson(json);
  Map<String, dynamic> toJson() => _$JobCreateRequestToJson(this);
}
