import 'package:json_annotation/json_annotation.dart';

part 'salary_model.g.dart';

@JsonSerializable()
class SalaryModel {
  final double? min;
  final double? max;
  final String? currency;

  SalaryModel({this.min, this.max, this.currency});

  factory SalaryModel.fromJson(Map<String, dynamic> json) =>
      _$SalaryModelFromJson(json);
  Map<String, dynamic> toJson() => _$SalaryModelToJson(this);
}
