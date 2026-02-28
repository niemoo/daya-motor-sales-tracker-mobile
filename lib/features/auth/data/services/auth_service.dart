import 'package:dio/dio.dart';
import 'package:mobile/features/auth/data/models/login_model.dart';
import 'package:retrofit/retrofit.dart';

part 'auth_service.g.dart';

@RestApi()
abstract class AuthService {
  factory AuthService(Dio dio, {String baseUrl}) = _AuthService;

  @POST('/login')
  @FormUrlEncoded()
  Future<LoginModel> login(
    @Field('email') String email,
    @Field('password') String password,
  );
}
