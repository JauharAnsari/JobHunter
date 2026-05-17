import 'dart:io';
import 'package:dio/dio.dart';
import '../../domain/repositories/job_repository.dart';
import '../datasources/job_api_service.dart';
import '../models/job_model.dart';
import '../models/job_create_request.dart';
import '../models/application_model.dart';
import '../models/offer_model.dart';
import '../models/preference_model.dart';
import '../models/job_response.dart';
import '../models/application_response.dart';
import '../models/offer_response.dart';
import '../../domain/entities/job_enums.dart';

class JobRepositoryImpl implements JobRepository {
  final JobApiService _apiService;

  JobRepositoryImpl(this._apiService);

  @override
  Future<JobModel> createJob(JobCreateRequest request) async {
    final response = await _apiService.createJob(request);
    return response.data!;
  }

  @override
  Future<JobResponse> getCreatedJobs({int? limit, String? cursor}) async {
    final response = await _apiService.getCreatedJobs(limit: limit, cursor: cursor);
    return response.data ?? JobResponse();
  }

  @override
  Future<JobResponse> getRecommendedJobs({int? limit, String? cursor}) async {
    final response = await _apiService.getRecommendedJobs(limit: limit, cursor: cursor);
    return response.data ?? JobResponse();
  }

  @override
  Future<JobModel> getJobInfo(String jobId) async {
    final response = await _apiService.getJobInfo(jobId);
    return response.data!;
  }

  @override
  Future<void> deleteJob(String jobId) async {
    await _apiService.deleteJob(jobId);
  }

  @override
  Future<void> applyJob(String jobId, File file) async {
    final multipartFile = await MultipartFile.fromFile(file.path, filename: file.path.split('/').last);
    await _apiService.applyJob(jobId, multipartFile);
  }

  @override
  Future<ApplicationResponse> getAppliedJobs({int? limit, String? cursor}) async {
    final response = await _apiService.getAppliedJobs(limit: limit, cursor: cursor);
    print('Applied jobs raw: ${response.data?.toJson()}');
    return response.data ?? ApplicationResponse();
  }

  @override
  Future<ApplicationResponse> getApplicants(String jobId, {int? limit, String? cursor}) async {
    final response = await _apiService.getApplicants(jobId, limit: limit, cursor: cursor);
    return response.data ?? ApplicationResponse();
  }

  @override
  Future<void> updateApplicationStatus(String applicationId, String status) async {
    await _apiService.updateApplicationStatus({'applicationId': applicationId, 'status': status});
  }

  @override
  Future<void> withdrawApplication(String applicationId) async {
    await _apiService.withdrawApplication({'applicationId': applicationId});
  }

  @override
  Future<OfferModel> offerJob(String jobId, String offUserId, String source, String message, DateTime expiresAt) async {
    final response = await _apiService.offerJob(jobId, {
      'offUserId': offUserId,
      'source': source,
      'message': message,
      'expiresAt': expiresAt.toIso8601String(),
    });
    return response.data!;
  }

  @override
  Future<OfferResponse> getOfferedJobs({int? limit, String? cursor, String? status}) async {
    final response = await _apiService.getOfferedJobs(limit: limit, cursor: cursor, status: status);
    return response.data ?? OfferResponse(offers: []);
  }

  @override
  Future<OfferResponse> getJobsUserOffered({int? limit, String? cursor, String? status}) async {
    final response = await _apiService.getJobsUserOffered(limit: limit, cursor: cursor, status: status);
    return response.data ?? OfferResponse(offers: []);
  }

  @override
  Future<void> respondToOffer(String offerId, String status) async {
    await _apiService.respondToOffer(offerId, {'status': status});
  }

  @override
  Future<void> withdrawOffer(String offerId) async {
    await _apiService.withdrawOffer(offerId);
  }

  @override
  Future<PreferenceModel> getMyPreferences() async {
    try {
      final response = await _apiService.getMyPreferences();
      return response.data ?? PreferenceModel();
    } catch (e) {
      print("⚠️ Preference Load Warning: $e");
      return PreferenceModel(); // Always return something to unlock the UI
    }
  }

  @override
  Future<PreferenceModel> updatePreferences(PreferenceModel preferences) async {
    final response = await _apiService.updatePreferences(preferences);
    return response.data!;
  }

  @override
  Future<String?> toggleSaveJob(String jobId) async {
    print("🔖 Toggling Save for Job ID: $jobId");
    final response = await _apiService.toggleSaveJob(jobId);
    print("✅ Toggle Response: ${response.data}");
    
    // Safely convert data to string if possible, otherwise use message
    if (response.data is String) {
      return response.data as String;
    } else if (response.data is Map && (response.data as Map).containsKey('message')) {
      return (response.data as Map)['message'] as String?;
    }
    return response.message;
  }

  @override
  Future<JobResponse> getSavedJobs({int? limit, String? cursor}) async {
    final response = await _apiService.getSavedJobs(limit: limit, cursor: cursor);
    final data = response.data;
    print('Saved jobs raw: $data');
    
    if (data is Map<String, dynamic>) {
      // Handle the specific structure: response.data['data']['savedJobs']
      if (data.containsKey('data') && data['data'] is Map && (data['data'] as Map).containsKey('savedJobs')) {
        final innerData = data['data'] as Map<String, dynamic>;
        return JobResponse(
          success: true,
          jobs: (innerData['savedJobs'] as List).map((e) => JobModel.fromJson(e as Map<String, dynamic>)).toList(),
          nextCursor: innerData['nextCursor'] as String?,
        );
      }
      return JobResponse.fromJson(data);
    }
    return JobResponse();
  }
}
