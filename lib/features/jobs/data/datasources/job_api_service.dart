import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/job_model.dart';
import '../models/job_create_request.dart';
import '../models/application_model.dart';
import '../models/offer_model.dart';
import '../models/preference_model.dart';
import '../models/job_response.dart';
import '../models/api_response.dart';
import '../models/application_response.dart';
import '../models/offer_response.dart';

part 'job_api_service.g.dart';

@RestApi(baseUrl: "http://api.filmylog.com")
abstract class JobApiService {
  factory JobApiService(Dio dio, {String baseUrl}) = _JobApiService;

  // Job Creation
  @POST("/job/job/create-job")
  Future<ApiResponse<JobModel>> createJob(@Body() JobCreateRequest request);

  @GET("/job/job/created-jobs")
  Future<ApiResponse<JobResponse>> getCreatedJobs({
    @Query("limit") int? limit,
    @Query("cursor") String? cursor,
  });

  @GET("/job/job/recommended-jobs")
  Future<ApiResponse<JobResponse>> getRecommendedJobs({
    @Query("limit") int? limit,
    @Query("cursor") String? cursor,
  });

  @GET("/job/job/job-info/{jobId}")
  Future<ApiResponse<JobModel>> getJobInfo(@Path("jobId") String jobId);

  @DELETE("/job/job/delete-job/{jobId}")
  Future<ApiResponse<void>> deleteJob(@Path("jobId") String jobId);

  // Applications
  @POST("/job/application/apply/{jobId}")
  @MultiPart()
  Future<ApiResponse<void>> applyJob(
    @Path("jobId") String jobId,
    @Part(name: "file") MultipartFile file,
  );

  @GET("/job/application/applied-jobs")
  Future<ApiResponse<ApplicationResponse>> getAppliedJobs({
    @Query("limit") int? limit,
    @Query("cursor") String? cursor,
  });

  @GET("/job/application/applicants/{jobId}")
  Future<ApiResponse<ApplicationResponse>> getApplicants(
    @Path("jobId") String jobId, {
    @Query("limit") int? limit,
    @Query("cursor") String? cursor,
  });

  @PATCH("/job/application/update-status")
  Future<ApiResponse<void>> updateApplicationStatus(@Body() Map<String, dynamic> body);

  @PATCH("/job/application/withdraw")
  Future<ApiResponse<void>> withdrawApplication(@Body() Map<String, dynamic> body);

  // Offers
  @POST("/job/offer/offer-job/{jobId}")
  Future<ApiResponse<OfferModel>> offerJob(
    @Path("jobId") String jobId,
    @Body() Map<String, dynamic> body,
  );

  @GET("/job/offer/offered-jobs")
  Future<ApiResponse<OfferResponse>> getOfferedJobs({
    @Query("limit") int? limit,
    @Query("cursor") String? cursor,
    @Query("status") String? status,
  });

  @GET("/job/offer/jobs-user-offered")
  Future<ApiResponse<OfferResponse>> getJobsUserOffered({
    @Query("limit") int? limit,
    @Query("cursor") String? cursor,
    @Query("status") String? status,
  });

  @PATCH("/job/offer/offer-response/{offerId}")
  Future<ApiResponse<void>> respondToOffer(
    @Path("offerId") String offerId,
    @Body() Map<String, dynamic> body,
  );

  @PATCH("/job/offer/withdraw-offer/{offerId}")
  Future<ApiResponse<void>> withdrawOffer(@Path("offerId") String offerId);

  // Preferences
  @GET("/job/preference/my-preferences")
  Future<ApiResponse<PreferenceModel>> getMyPreferences();

  @PATCH("/job/preference/update-preferences")
  Future<ApiResponse<PreferenceModel>> updatePreferences(@Body() PreferenceModel preferences);

  // Saved Jobs
  @POST("/job/save/toggle-save/{jobId}")
  Future<ApiResponse<dynamic>> toggleSaveJob(
    @Path("jobId") String jobId,
  );

  @GET("/job/save/saved-jobs")
  Future<ApiResponse<dynamic>> getSavedJobs({
    @Query("limit") int? limit,
    @Query("cursor") String? cursor,
  });
}
