import 'package:flutter/foundation.dart';
import '../models/landlord.dart';
import '../repositories/landlord_repository.dart';

class LandlordProvider extends ChangeNotifier {
  final LandlordRepository _repository = LandlordRepository();
  Landlord? _landlord;

  Landlord? get landlord => _landlord;
  bool get isLandlordSetup => _landlord != null;

  /// Loads the landlord from database.
  void loadLandlord() {
    _landlord = _repository.getFirst();
    notifyListeners();
  }

  /// Creates a new landlord profile.
  Future<void> addLandlord(Landlord landlord) async {
    await _repository.add(landlord);
    _landlord = landlord;
    notifyListeners();
  }

  /// Updates the existing landlord profile.
  Future<void> updateLandlord(Landlord landlord) async {
    await _repository.update(landlord);
    _landlord = landlord;
    notifyListeners();
  }

  /// Deletes the landlord profile.
  Future<void> deleteLandlord(String id) async {
    await _repository.delete(id);
    _landlord = null;
    notifyListeners();
  }
}
