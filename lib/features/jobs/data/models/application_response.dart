import 'package:json_annotation/json_annotation.dart';
import 'application_model.dart';

part 'application_response.g.dart';

@JsonSerializable()
class ApplicationResponse {
  final bool? success;
  final String? message;
  final List<ApplicationModel>? jobs;
  final List<ApplicationModel>? applicants;
  final String? nextCursor;

  ApplicationResponse({this.success, this.message, this.jobs, this.applicants, this.nextCursor});

  factory ApplicationResponse.fromJson(Map<String, dynamic> json) => _$ApplicationResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ApplicationResponseToJson(this);

  List<ApplicationModel> get list => jobs ?? applicants ?? [];
}
