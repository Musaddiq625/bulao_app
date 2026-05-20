import 'package:bulao_app/models/user_model.dart';
import 'package:bulao_app/models/service_provider_model.dart';

class AdminCache {
  AdminCache._internal();
  static final AdminCache _instance = AdminCache._internal();
  factory AdminCache() => _instance;

  final Map<String, UserModel> users = {};
  final Map<String, ServiceProviderModel> serviceProviders = {};

  void clear() {
    users.clear();
    serviceProviders.clear();
  }
}
