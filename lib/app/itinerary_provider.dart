import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:simeulue_jejak/app/core_providers.dart';
import 'package:simeulue_jejak/features/itinerary/data/repositories/itinerary_repository.dart';

final itineraryRepositoryProvider = Provider<ItineraryRepository>((ref) {
  return ItineraryRepository(ref.watch(appDatabaseProvider));
});
