import 'package:json_annotation/json_annotation.dart';
import 'location_model.dart';
import 'salary_model.dart';

part 'preference_model.g.dart';

@JsonSerializable()
class PreferenceModel {
  final List<String>? industries;
  final List<String>? preferredRoles;
  final List<LocationModel>? preferredLocations;
  final List<String>? experienceLevels;
  final SalaryModel? expectedSalary;

  PreferenceModel({
    this.industries,
    this.preferredRoles,
    this.preferredLocations,
    this.experienceLevels,
    this.expectedSalary,
  });

  factory PreferenceModel.fromJson(Map<String, dynamic> json) =>
      _$PreferenceModelFromJson(json);
  Map<String, dynamic> toJson() => _$PreferenceModelToJson(this);
}
