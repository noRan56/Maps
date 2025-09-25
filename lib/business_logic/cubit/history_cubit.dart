import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryState {
  final List<Map<String, dynamic>> places;

  HistoryState({required this.places});

  HistoryState copyWith({List<Map<String, dynamic>>? places}) {
    return HistoryState(places: places ?? this.places);
  }
}

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit() : super(HistoryState(places: [])) {
    loadPlaces();
  }

  Future<void> loadPlaces() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('history_places');
    if (data != null) {
      final places = List<Map<String, dynamic>>.from(jsonDecode(data));
      emit(HistoryState(places: places));
    }
  }

  Future<void> addPlace(Map<String, dynamic> place) async {
    final exists = state.places.any(
      (p) => p['display_name'] == place['display_name'],
    );
    if (!exists) {
      final updated = [...state.places, place];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('history_places', jsonEncode(updated));
      emit(state.copyWith(places: updated));
    }
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('history_places');
    emit(HistoryState(places: []));
  }
}
