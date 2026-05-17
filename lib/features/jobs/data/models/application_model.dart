import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/job_enums.dart';
import 'job_model.dart';

part 'application_model.g.dart';

@JsonSerializable()
class ApplicationModel {
  @JsonKey(name: '_id')
  final String id;
  final ApplicationStatus status;
  final DateTime appliedAt;
  final JobModel? job;
  final String? jobId;
  final String? userId;

  ApplicationModel({
    required this.id,
    required this.status,
    required this.appliedAt,
    this.job,
    this.jobId,
    this.userId,
  });

  // Getters to match AppliedJobModel requirements
  String get applicationId => id;
  String get displayStatus => status.name;
  String get displayJobId => job?.jobId ?? jobId ?? "";
  String get title => job?.title ?? "No Title";
  String get description => job?.description ?? "No Description";
  String get city => job?.location?.city ?? "";
  String get state => job?.location?.state ?? "";
  String get creatorName => job?.creatorInfo?['name'] ?? "Unknown";
  String get creatorAvatar => job?.creatorInfo?['avatar'] ?? "";
  int get salaryMin => job?.salary?.min?.toInt() ?? 0;
  int get salaryMax => job?.salary?.max?.toInt() ?? 0;
  String get experienceLevel => job?.experienceLevel?.name ?? "fresher";

  factory ApplicationModel.fromJson(Map<String, dynamic> json) =>
      _$ApplicationModelFromJson(json);
  Map<String, dynamic> toJson() => _$ApplicationModelToJson(this);
}
