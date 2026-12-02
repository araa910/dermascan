import 'package:equatable/equatable.dart';

class PatientData extends Equatable {
  final int age;
  final String sex;
  final String localization;

  const PatientData({
    required this.age,
    required this.sex,
    required this.localization,
  });

  Map<String, dynamic> toJson() => {
        'age': age,
        'sex': sex,
        'localization': localization,
      };

  factory PatientData.fromJson(Map<String, dynamic> json) => PatientData(
        age: json['age'] as int,
        sex: json['sex'] as String,
        localization: json['localization'] as String,
      );

  @override
  List<Object?> get props => [age, sex, localization];
}
