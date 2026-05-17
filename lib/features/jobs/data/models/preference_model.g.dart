// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preference_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PreferenceModel _$PreferenceModelFromJson(Map<String, dynamic> json) =>
    PreferenceModel(
      industries: (json['industries'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      preferredRoles: (json['preferredRoles'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      preferredLocations: (json['preferredLocations'] as List<dynamic>?)
          ?.map((e) => LocationModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      experienceLevels: (json['experienceLevels'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      expectedSalary: json['expectedSalary'] == null
          ? null
          : SalaryModel.fromJson(
              json['expectedSalary'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$PreferenceModelToJson(PreferenceModel instance) =>
    <String, dynamic>{
      'industries': instance.industries,
      'preferredRoles': instance.preferredRoles,
      'preferredLocations': instance.preferredLocations,
      'experienceLevels': instance.experienceLevels,
      'expectedSalary': instance.expectedSalary,
    };
