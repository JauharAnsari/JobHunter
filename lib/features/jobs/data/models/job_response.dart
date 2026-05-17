import 'package:json_annotation/json_annotation.dart';
import 'job_model.dart';

part 'job_response.g.dart';

@JsonSerializable()
class JobResponse {
  final bool? success;
  final String? nextCursor;
  final List<JobModel>? jobs;
  final List<JobModel>? jobsPosted;
  final List<JobModel>? savedJobs;
  final List<JobModel>? jobsSaved;
  final List<JobModel>? saved_jobs;
  final List<JobModel>? data;
  final List<JobModel>? list_jobs;
  final List<JobModel>? saved;

  JobResponse({this.success, this.nextCursor, this.jobs, this.jobsPosted, this.savedJobs, this.jobsSaved, this.saved_jobs, this.data, this.list_jobs, this.saved});

  factory JobResponse.fromJson(Map<String, dynamic> json) => _$JobResponseFromJson(json);
  Map<String, dynamic> toJson() => _$JobResponseToJson(this);

  // Helper to get the actual list regardless of the key name
  List<JobModel> get list => jobs ?? jobsPosted ?? savedJobs ?? jobsSaved ?? saved_jobs ?? data ?? list_jobs ?? saved ?? [];
}
