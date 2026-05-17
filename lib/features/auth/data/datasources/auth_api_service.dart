import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/auth_models.dart';

part 'auth_api_service.g.dart';

@RestApi(baseUrl: "http://api.filmylog.com")
abstract class AuthApiService {
  factory AuthApiService(Dio dio, {String baseUrl}) = _AuthApiService;

  @POST("/users/profAuth/loginProfile")
  Future<AuthResponse> login(@Body() LoginRequest request);
  
  @POST("/users/accAuth/register")
  Future<AuthResponse> register(@Body() Map<String, dynamic> request);

  @POST("/users/accAuth/verify-Register-otp")
  Future<AuthResponse> verifyOtp(@Body() Map<String, dynamic> request);

  @POST("/users/profAuth/createProfile")
  Future<AuthResponse> createProfile(@Body() Map<String, dynamic> request);
}
