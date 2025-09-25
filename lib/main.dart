import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maps/business_logic/cubit/history_cubit.dart';
import 'package:maps/presentation/screens/map_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // https://www.youtube.com/watch?v=3G8QYPZOSJo
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => HistoryCubit()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: MapScreen(),
        ));
  }
}
