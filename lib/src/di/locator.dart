import 'package:bulao_app/src/cubits/booking/booking_cubit.dart';
import 'package:bulao_app/src/cubits/chat/chat_cubit.dart';
import 'package:bulao_app/src/services/ai_service.dart';
import 'package:bulao_app/src/services/booking_service.dart';
import 'package:bulao_app/src/services/mock_data_service.dart';
import 'package:bulao_app/src/services/provider_service.dart';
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
