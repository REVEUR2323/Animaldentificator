import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/detection_record.dart';
import '../models/record_filter.dart';
import 'detection_storage_service.dart';

/// Firebase service for real-time synchronization of detection records.
class FirebaseStorageService {
  FirebaseStorageService._();
  static final FirebaseStorageService instance = FirebaseStorageService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  static const String _recordsCollection = 'detection_records';
  static const String _usersCollection = 'users';
  static const String _syncKey = 'firebase_sync_enabled';
  
  bool _isInitialized = false;
  bool _syncEnabled = false;
  StreamSubscription<QuerySnapshot>? _recordsSubscription;
  StreamSubscription<DocumentSnapshot>? _userSubscription;
  
  /// Initialize Firebase storage service
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    // Check if sync is enabled
    final prefs = await SharedPreferences.getInstance();
    _syncEnabled = prefs.getBool(_syncKey) ?? false;
    
    if (_syncEnabled && _auth.currentUser != null) {
      await _startRealtimeSync();
    }
    
    _isInitialized = true;
  }
  
  /// Enable/disable Firebase synchronization
  Future<void> setSyncEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_syncKey, enabled);
    
    _syncEnabled = enabled;
    
    if (enabled && _auth.currentUser != null) {
      await _startRealtimeSync();
    } else {
      await _stopRealtimeSync();
    }
  }
  
  /// Check if sync is enabled
  bool get isSyncEnabled => _syncEnabled;
  
  /// Save record to Firebase
  Future<void> saveRecord(DetectionRecord record) async {
    if (!_syncEnabled || _auth.currentUser == null) return;
    
    try {
      await _firestore
          .collection(_usersCollection)
          .doc(_auth.currentUser!.uid)
          .collection(_recordsCollection)
          .doc(record.id)
          .set(record.toJson());
    } catch (e) {
      print('Error saving record to Firebase: $e');
    }
  }
  
  /// Delete record from Firebase
  Future<void> deleteRecord(String recordId) async {
    if (!_syncEnabled || _auth.currentUser == null) return;
    
    try {
      await _firestore
          .collection(_usersCollection)
          .doc(_auth.currentUser!.uid)
          .collection(_recordsCollection)
          .doc(recordId)
          .delete();
    } catch (e) {
      print('Error deleting record from Firebase: $e');
    }
  }
  
  /// Delete multiple records from Firebase
  Future<void> deleteRecords(List<String> recordIds) async {
    if (!_syncEnabled || _auth.currentUser == null) return;
    
    final batch = _firestore.batch();
    final userRef = _firestore
        .collection(_usersCollection)
        .doc(_auth.currentUser!.uid)
        .collection(_recordsCollection);
    
    for (final recordId in recordIds) {
      batch.delete(userRef.doc(recordId));
    }
    
    try {
      await batch.commit();
    } catch (e) {
      print('Error deleting records from Firebase: $e');
    }
  }
  
  /// Clear all records from Firebase
  Future<void> clearAllRecords() async {
    if (!_syncEnabled || _auth.currentUser == null) return;
    
    try {
      final records = await _firestore
          .collection(_usersCollection)
          .doc(_auth.currentUser!.uid)
          .collection(_recordsCollection)
          .get();
      
      final batch = _firestore.batch();
      for (final doc in records.docs) {
        batch.delete(doc.reference);
      }
      
      await batch.commit();
    } catch (e) {
      print('Error clearing records from Firebase: $e');
    }
  }
  
  /// Update record verification status
  Future<void> updateRecordVerification(String recordId, bool isVerified, String? groundTruthClass, int? groundTruthIndex) async {
    if (!_syncEnabled || _auth.currentUser == null) return;
    
    try {
      final updates = <String, dynamic>{
        'isVerified': isVerified,
        'verifiedAt': Timestamp.now(),
      };
      
      if (groundTruthClass != null) {
        updates['groundTruthClass'] = groundTruthClass;
      }
      
      if (groundTruthIndex != null) {
        updates['groundTruthIndex'] = groundTruthIndex;
      }
      
      await _firestore
          .collection(_usersCollection)
          .doc(_auth.currentUser!.uid)
          .collection(_recordsCollection)
          .doc(recordId)
          .update(updates);
    } catch (e) {
      print('Error updating record verification in Firebase: $e');
    }
  }
  
  /// Start real-time synchronization
  Future<void> _startRealtimeSync() async {
    if (_auth.currentUser == null) return;
    
    // Listen to Firebase records
    _recordsSubscription = _firestore
        .collection(_usersCollection)
        .doc(_auth.currentUser!.uid)
        .collection(_recordsCollection)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen(_onFirebaseRecordsChanged);
    
    // Listen to user document for settings
    _userSubscription = _firestore
        .collection(_usersCollection)
        .doc(_auth.currentUser!.uid)
        .snapshots()
        .listen(_onUserDocumentChanged);
  }
  
  /// Stop real-time synchronization
  Future<void> _stopRealtimeSync() async {
    await _recordsSubscription?.cancel();
    await _userSubscription?.cancel();
    _recordsSubscription = null;
    _userSubscription = null;
  }
  
  /// Handle Firebase records changes
  void _onFirebaseRecordsChanged(QuerySnapshot snapshot) async {
    final firebaseRecords = snapshot.docs
        .map((doc) => DetectionRecord.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
    
    final localRecords = DetectionStorageService.instance.records;
    
    // Merge records (Firebase is source of truth for synced records)
    final mergedRecords = <String, DetectionRecord>{};
    
    // Add Firebase records
    for (final record in firebaseRecords) {
      mergedRecords[record.id] = record;
    }
    
    // Add local-only records (not in Firebase)
    for (final record in localRecords) {
      if (!mergedRecords.containsKey(record.id)) {
        mergedRecords[record.id] = record;
      }
    }
    
    // Update local storage
    final sortedRecords = mergedRecords.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    
    // Use public method to update records
    await DetectionStorageService.instance.replaceAllRecords(sortedRecords);
  }
  
  /// Handle user document changes
  void _onUserDocumentChanged(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>?;
    if (data != null) {
      // Handle user settings synchronization if needed
      // This can be extended to sync app settings, preferences, etc.
    }
  }
  
  /// Sync all local records to Firebase
  Future<void> syncAllToFirebase() async {
    if (!_syncEnabled || _auth.currentUser == null) return;
    
    final localRecords = DetectionStorageService.instance.records;
    
    final batch = _firestore.batch();
    final userRef = _firestore
        .collection(_usersCollection)
        .doc(_auth.currentUser!.uid)
        .collection(_recordsCollection);
    
    for (final record in localRecords) {
      batch.set(userRef.doc(record.id), record.toJson());
    }
    
    try {
      await batch.commit();
      print('Synced ${localRecords.length} records to Firebase');
    } catch (e) {
      print('Error syncing records to Firebase: $e');
    }
  }
  
  /// Get sync status information
  Map<String, dynamic> getSyncInfo() {
    return {
      'enabled': _syncEnabled,
      'initialized': _isInitialized,
      'userSignedIn': _auth.currentUser != null,
      'userId': _auth.currentUser?.uid,
      'syncing': _recordsSubscription != null,
    };
  }
  
  /// Dispose resources
  void dispose() {
    _stopRealtimeSync();
  }
}
