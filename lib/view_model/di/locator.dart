import 'package:bulao_app/view_model/cubits/booking/booking_cubit.dart';
import 'package:bulao_app/view_model/cubits/chat/chat_cubit.dart';
import 'package:bulao_app/view_model/services/ai_service.dart';
import 'package:bulao_app/view_model/services/booking_service.dart';
import 'package:bulao_app/view_model/services/mock_data_service.dart';
import 'package:bulao_app/view_model/services/provider_service.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

void setupLocator() {
  // Services
  getIt.registerLazySingleton<ProviderService>(() => ProviderService());
  getIt.registerLazySingleton<MockDataService>(() => MockDataService());
  getIt.registerLazySingleton<BookingService>(() => BookingService());
  getIt.registerLazySingleton<AiService>(() => AiService());
  
  // Cubits
  getIt.registerFactory<ChatCubit>(() => ChatCubit());
  getIt.registerFactory<BookingCubit>(() => BookingCubit());
}
