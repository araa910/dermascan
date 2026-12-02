import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/constants.dart';
import 'data/datasources/local_data_source.dart';
import 'data/datasources/remote_data_source.dart';
import 'data/repositories/screening_repository_impl.dart';
import 'domain/repositories/screening_repository.dart';
import 'domain/usecases/analyze_skin.dart';
import 'domain/usecases/delete_history.dart';
import 'domain/usecases/get_history.dart';
import 'presentation/cubit/history_cubit.dart';
import 'presentation/cubit/screening_cubit.dart';
import 'presentation/pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  final dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 60),
  ));

  final ScreeningRepository repository = ScreeningRepositoryImpl(
    remote: RemoteDataSource(dio),
    local: LocalDataSource(),
  );

  runApp(DermaScanApp(repository: repository));
}

class DermaScanApp extends StatelessWidget {
  final ScreeningRepository repository;
  const DermaScanApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ScreeningCubit(AnalyzeSkin(repository))),
        BlocProvider(
          create: (_) => HistoryCubit(
            GetHistory(repository),
            DeleteHistory(repository),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'DermaScan AI',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const HomePage(),
      ),
    );
  }
}
