import 'dart:io';
import 'package:equatable/equatable.dart';
import '../../domain/entities/job_enums.dart';
import '../../data/models/job_model.dart';
import '../../data/models/application_model.dart';
import '../../data/models/offer_model.dart';
import '../../data/models/preference_model.dart';
import '../../data/models/job_create_request.dart';

abstract class JobEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchRecommendedJobs extends JobEvent {
  final String? cursor;
  FetchRecommendedJobs({this.cursor});
}

class FetchSavedJobs extends JobEvent {
  final String? cursor;
  FetchSavedJobs({this.cursor});
}

class FetchAppliedJobs extends JobEvent {
  final String? cursor;
  FetchAppliedJobs({this.cursor});
}

class FetchCreatedJobs extends JobEvent {
  final String? cursor;
  FetchCreatedJobs({this.cursor});
}

class FetchOfferedJobs extends JobEvent {
  final String? cursor;
  final String? status;
  FetchOfferedJobs({this.cursor, this.status});
}

class ToggleSaveJob extends JobEvent {
  final String jobId;
  ToggleSaveJob(this.jobId);
}

class CreateJob extends JobEvent {
  final JobCreateRequest request;
  CreateJob(this.request);
}

class ApplyJob extends JobEvent {
  final String jobId;
  final File file;
  ApplyJob(this.jobId, this.file);
}

class RespondToOffer extends JobEvent {
  final String offerId;
  final String status;
  RespondToOffer(this.offerId, this.status);
  
  @override
  List<Object?> get props => [offerId, status];
}
