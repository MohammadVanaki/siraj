import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:mawsueat/app/core/services/firebase_auth_service.dart';
import 'package:mawsueat/app/core/services/firestore_service.dart';
import 'salati_db.dart';

/// Offline-first sync service for Salati.
/// Uses deterministic document IDs (`client_op_id` for records) to prevent duplicates.
class SalatiSyncService {
  static String get activeUserId {
    if (Get.isRegistered<FirebaseAuthService>()) {
      final auth = Get.find<FirebaseAuthService>();
      if (auth.uid != null && auth.uid!.isNotEmpty) {
        return auth.uid!;
      }
    }
    return 'local_guest';
  }

  static bool get canSyncToCloud {
    if (!Get.isRegistered<FirebaseAuthService>() ||
        !Get.isRegistered<FirestoreService>()) {
      return false;
    }
    final auth = Get.find<FirebaseAuthService>();
    final firestore = Get.find<FirestoreService>();
    return auth.isLoggedIn && auth.uid != null && firestore.instance != null;
  }

  /// Push all unsynced local rows for the active user to Firestore.
  static Future<bool> syncAllPending() async {
    if (!canSyncToCloud) return false;

    final uid = activeUserId;
    final firestore = Get.find<FirestoreService>().instance!;
    final userDoc = firestore.collection('users').doc(uid);

    try {
      await _syncTable(
        table: 'prayer_settings',
        userId: uid,
        collection: userDoc.collection('salati_settings'),
        docIdForRow: (_) => 'default',
      );
      await _syncTable(
        table: 'daily_prayers',
        userId: uid,
        collection: userDoc.collection('salati_daily_prayers'),
        docIdForRow: (row) => '${row['prayer_date']}_${row['prayer_key']}',
      );
      await _syncTable(
        table: 'qadha_balances',
        userId: uid,
        collection: userDoc.collection('salati_qadha_balances'),
        docIdForRow: (row) => '${row['prayer_key']}',
      );
      await _syncTable(
        table: 'qadha_records',
        userId: uid,
        collection: userDoc.collection('salati_qadha_records'),
        docIdForRow: (row) => '${row['client_op_id']}',
      );
      await _syncTable(
        table: 'qadha_plans',
        userId: uid,
        collection: userDoc.collection('salati_qadha_plans'),
        docIdForRow: (_) => 'active_plan',
      );
      await _syncTable(
        table: 'prayer_notifications',
        userId: uid,
        collection: userDoc.collection('salati_notifications'),
        docIdForRow: (row) => '${row['prayer_key']}',
      );
      return true;
    } catch (e) {
      debugPrint('SalatiSyncService syncAllPending error: $e');
      return false;
    }
  }

  static Future<void> _syncTable({
    required String table,
    required String userId,
    required CollectionReference<Map<String, dynamic>> collection,
    required String Function(Map<String, dynamic> row) docIdForRow,
  }) async {
    final pending = await SalatiDatabase.getUnsyncedRows(table, userId);
    for (final row in pending) {
      final docId = docIdForRow(row);
      final payload = Map<String, dynamic>.from(row)
        ..remove('id')
        ..['sync_status'] = 1
        ..['cloud_synced_at'] = FieldValue.serverTimestamp();
      await collection.doc(docId).set(payload, SetOptions(merge: true));
      final localId = row['id'] as int?;
      if (localId != null) {
        await SalatiDatabase.markRowSynced(table, localId);
      }
    }
  }
}
