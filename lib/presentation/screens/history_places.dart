import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maps/business_logic/cubit/history_cubit.dart';

class HistoryPlacesScreen extends StatelessWidget {
  final Function(double lat, double lon) onPlaceSelected;

  const HistoryPlacesScreen({super.key, required this.onPlaceSelected});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("History Places")),
      body: BlocBuilder<HistoryCubit, HistoryState>(
        builder: (context, state) {
          if (state.places.isEmpty) {
            return const Center(child: Text("No history yet"));
          }
          return ListView.builder(
            itemCount: state.places.length,
            itemBuilder: (context, index) {
              final place = state.places[index];
              return ListTile(
                leading: const Icon(Icons.history),
                title: Text(place['display_name']),
                onTap: () {
                  final lat = double.parse(place['lat'].toString());
                  final lon = double.parse(place['lon'].toString());
                  onPlaceSelected(lat, lon);
                  Navigator.pop(context);
                },
              );
            },
          );
        },
      ),
    );
  }
}
