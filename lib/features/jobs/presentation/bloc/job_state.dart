import 'package:equatable/equatable.dart';
import '../../data/models/job_model.dart';
import '../../data/models/application_model.dart';
import '../../data/models/offer_model.dart';

abstract class JobState extends Equatable {
  @override
  List<Object?> get props => [];
}

class JobInitial extends JobState {}

class JobLoading extends JobState {}

class RecommendedJobsLoaded extends JobState {
  final List<JobModel> jobs;
  final String? nextCursor;
  RecommendedJobsLoaded(this.jobs, {this.nextCursor});
}

class SavedJobsLoaded extends JobState {
  final List<JobModel> jobs;
  final String? nextCursor;
  SavedJobsLoaded(this.jobs, {this.nextCursor});
}

class AppliedJobsLoaded extends JobState {
  final List<ApplicationModel> applications;
  final String? nextCursor;
  AppliedJobsLoaded(this.applications, {this.nextCursor});
}

class CreatedJobsLoaded extends JobState {
  final List<JobModel> jobs;
  final String? nextCursor;
  CreatedJobsLoaded(this.jobs, {this.nextCursor});
}

class OfferedJobsLoaded extends JobState {
  final List<OfferModel> offers;
  final String? nextCursor;
  OfferedJobsLoaded(this.offers, {this.nextCursor});
}

class JobError extends JobState {
  final String message;
  JobError(this.message);
}

class JobActionSuccess extends JobState {
  final String message;
  final String? jobId;
  JobActionSuccess(this.message, {this.jobId});

  @override
  List<Object?> get props => [message, jobId];
}
