import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

class MedicineData {
  final String id;
  final String userId; // Link to user
  final String name;
  final String schedule;
  final String mealTiming;
  final int timesPerDay;
  final List<String> times;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool remindersEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;

  MedicineData({
    String? id,
    required this.userId,
    required this.name,
    required this.schedule,
    required this.mealTiming,
    required this.timesPerDay,
    required this.times,
    this.startDate,
    this.endDate,
    required this.remindersEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'schedule': schedule,
      'mealTiming': mealTiming,
      'timesPerDay': timesPerDay,
      'times': times,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'remindersEnabled': remindersEnabled,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create from JSON
  factory MedicineData.fromJson(Map<String, dynamic> json) {
    return MedicineData(
      id: json['id'] as String,
      userId: json['userId'] as String,
      name: json['name'] as String,
      schedule: json['schedule'] as String,
      mealTiming: json['mealTiming'] as String,
      timesPerDay: json['timesPerDay'] as int,
      times: List<String>.from(json['times'] as List),
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'] as String)
          : null,
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'] as String)
          : null,
      remindersEnabled: json['remindersEnabled'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  // Create a copy with updated fields
  MedicineData copyWith({
    String? id,
    String? userId,
    String? name,
    String? schedule,
    String? mealTiming,
    int? timesPerDay,
    List<String>? times,
    DateTime? startDate,
    DateTime? endDate,
    bool? remindersEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MedicineData(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      schedule: schedule ?? this.schedule,
      mealTiming: mealTiming ?? this.mealTiming,
      timesPerDay: timesPerDay ?? this.timesPerDay,
      times: times ?? this.times,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class MedicineService {
  late CollectionReference _medicinesCollection;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> init() async {
    final user = _auth.currentUser;
    if (user != null) {
      _medicinesCollection = _firestore
          .collection('users')
          .doc(user.uid)
          .collection('medicines');
    }
  }

  // Create - Add a new medicine
  Future<MedicineData> addMedicine(MedicineData medicine) async {
    try {
      await _medicinesCollection.doc(medicine.id).set(medicine.toJson());
      print(
        '✅ Medicine added to Firestore: ${medicine.name} (ID: ${medicine.id})',
      );
      return medicine;
    } catch (e) {
      print('❌ Error adding medicine: $e');
      rethrow;
    }
  }

  // Read - Get all medicines
  Future<List<MedicineData>> getAllMedicines() async {
    try {
      final snapshot = await _medicinesCollection.get();
      final medicines = <MedicineData>[];

      for (final doc in snapshot.docs) {
        try {
          final medicineJson = doc.data() as Map<String, dynamic>;
          medicines.add(MedicineData.fromJson(medicineJson));
        } catch (e) {
          print('❌ Error parsing medicine: $e');
        }
      }

      return medicines;
    } catch (e) {
      print('❌ Error loading medicines from Firestore: $e');
      return [];
    }
  }

  // Read - Get medicine by ID
  Future<MedicineData?> getMedicineById(String id) async {
    try {
      final snapshot = await _medicinesCollection.doc(id).get();
      if (!snapshot.exists) {
        return null;
      }

      final medicineJson = snapshot.data() as Map<String, dynamic>;
      return MedicineData.fromJson(medicineJson);
    } catch (e) {
      print('❌ Error getting medicine: $e');
      return null;
    }
  }

  // Update - Update an existing medicine
  Future<MedicineData> updateMedicine(MedicineData medicine) async {
    try {
      final updatedMedicine = medicine.copyWith(updatedAt: DateTime.now());
      await _medicinesCollection
          .doc(medicine.id)
          .update(updatedMedicine.toJson());
      print(
        '✅ Medicine updated in Firestore: ${medicine.name} (ID: ${medicine.id})',
      );
      return updatedMedicine;
    } catch (e) {
      print('❌ Error updating medicine: $e');
      rethrow;
    }
  }

  // Delete - Remove a medicine
  Future<void> deleteMedicine(String id) async {
    try {
      await _medicinesCollection.doc(id).delete();
      print('✅ Medicine deleted from Firestore: ID: $id');
    } catch (e) {
      print('❌ Error deleting medicine: $e');
      rethrow;
    }
  }

  // Toggle reminders for a medicine
  Future<MedicineData> toggleReminders(String id, bool enabled) async {
    try {
      final medicine = await getMedicineById(id);
      if (medicine == null) {
        throw Exception('Medicine not found');
      }

      final updated = medicine.copyWith(
        remindersEnabled: enabled,
        updatedAt: DateTime.now(),
      );
      return updateMedicine(updated);
    } catch (e) {
      print('❌ Error toggling reminders: $e');
      rethrow;
    }
  }

  // Clear all medicines (for testing)
  Future<void> clearAll() async {
    try {
      final snapshot = await _medicinesCollection.get();
      for (final doc in snapshot.docs) {
        await doc.reference.delete();
      }
      print('✅ All medicines cleared from Firestore');
    } catch (e) {
      print('❌ Error clearing medicines: $e');
      rethrow;
    }
  }
}
