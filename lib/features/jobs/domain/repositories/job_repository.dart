import 'dart:io';
import '../../data/models/job_model.dart';
import '../../data/models/job_create_request.dart';
import '../../data/models/application_model.dart';
import '../../data/models/offer_model.dart';
import '../../data/models/preference_model.dart';

import '../../data/models/application_response.dart';
import '../../data/models/job_response.dart';
import '../../data/models/offer_response.dart';

abstract class JobRepository {
  Future<JobModel> createJob(JobCreateRequest request);
  Future<JobResponse> getCreatedJobs({int? limit, String? cursor});
  Future<JobResponse> getRecommendedJobs({int? limit, String? cursor});
  Future<JobModel> getJobInfo(String jobId);
  Future<void> deleteJob(String jobId);

  Future<void> applyJob(String jobId, File file);
  Future<ApplicationResponse> getAppliedJobs({int? limit, String? cursor});
  Future<ApplicationResponse> getApplicants(String jobId, {int? limit, String? cursor});
  Future<void> updateApplicationStatus(String applicationId, String status);
  Future<void> withdrawApplication(String applicationId);

  Future<OfferModel> offerJob(String jobId, String offUserId, String source, String message, DateTime expiresAt);
  Future<OfferResponse> getOfferedJobs({int? limit, String? cursor, String? status});
  Future<OfferResponse> getJobsUserOffered({int? limit, String? cursor, String? status});
  Future<void> respondToOffer(String offerId, String status);
  Future<void> withdrawOffer(String offerId);

  Future<PreferenceModel> getMyPreferences();
  Future<PreferenceModel> updatePreferences(PreferenceModel preferences);

  Future<String?> toggleSaveJob(String jobId);
  Future<JobResponse> getSavedJobs({int? limit, String? cursor});
}
