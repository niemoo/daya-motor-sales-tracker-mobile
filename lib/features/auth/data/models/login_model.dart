import 'package:json_annotation/json_annotation.dart';
import 'package:mobile/features/auth/domain/entities/login_entity.dart';

part 'login_model.g.dart';

@JsonSerializable()
class LoginModel {
  @JsonKey(name: 'success')
  final bool success;

  @JsonKey(name: 'message')
  final String message;

  @JsonKey(name: 'data')
  final LoginDataModel data;

  LoginModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory LoginModel.fromJson(Map<String, dynamic> json) =>
      _$LoginModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginModelToJson(this);

  LoginEntity toEntity() {
    return LoginEntity(
      success: success,
      message: message,
      data: data.toEntity(),
    );
  }
}

@JsonSerializable()
class LoginDataModel {
  @JsonKey(name: 'user')
  final LoginUserModel user;

  @JsonKey(name: 'token')
  final String token;

  LoginDataModel({required this.user, required this.token});

  factory LoginDataModel.fromJson(Map<String, dynamic> json) =>
      _$LoginDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginDataModelToJson(this);

  LoginDataEntity toEntity() {
    return LoginDataEntity(user: user.toEntity(), token: token);
  }
}

@JsonSerializable()
class LoginUserModel {
  @JsonKey(name: 'id')
  final int id;

  @JsonKey(name: 'name')
  final String name;

  @JsonKey(name: 'email')
  final String email;

  @JsonKey(name: 'role')
  final String role;

  LoginUserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory LoginUserModel.fromJson(Map<String, dynamic> json) =>
      _$LoginUserModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginUserModelToJson(this);

  LoginUserEntity toEntity() {
    return LoginUserEntity(id: id, name: name, email: email, role: role);
  }
}
