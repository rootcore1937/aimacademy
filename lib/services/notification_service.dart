import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'cache_service.dart';

/// Handles Firestore notifications for AIM Academy.
///
/// Uses one-time `.get()` fetches backed by a short-TTL cache instead of
/// real-time listeners. This avoids persistent network connections and
/// unnecessary snapshot updates while keeping the badge/list reasonably fresh.
class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CacheService _cache = CacheService();

  /// TTL for cached notification lists/counts.
  static const Duration _cacheTtl = Duration(seconds: 30);

  String _listKey(String uid) => 'notifications.list.$uid';
  String _unreadKey(String uid) => 'notifications.unread.$uid';

  /// Fetches notifications for a user (one-time, cached for 30s).
  Future<List<Map<String, dynamic>>> getUserNotifications(String uid) {
    return _cache.getOrFetch(
      _listKey(uid),
      () async {
        debugPrint(
            '[NotificationService] 🔍 FETCH notifications where targetUserId=$uid');
        final snapshot = await _firestore
            .collection('notifications')
            .where('targetUserId', isEqualTo: uid)
            .orderBy('createdAt', descending: true)
            .get();
        final items = snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return data;
        }).toList();
        debugPrint(
            '[NotificationService] ✅ FETCH notifications for $uid delivered ${items.length} item(s).');
        return items;
      },
      ttl: _cacheTtl,
    );
  }

  /// Fetches the count of unread notifications for a user (one-time, cached).
  Future<int> getUnreadCount(String uid) {
    return _cache.getOrFetch(
      _unreadKey(uid),
      () async {
        debugPrint(
            '[NotificationService] 🔍 FETCH unread-count where targetUserId=$uid, read=false');
        final snapshot = await _firestore
            .collection('notifications')
            .where('targetUserId', isEqualTo: uid)
            .where('read', isEqualTo: false)
            .get();
        debugPrint(
            '[NotificationService] ✅ FETCH unread-count for $uid returned ${snapshot.docs.length} unread.');
        return snapshot.docs.length;
      },
      ttl: _cacheTtl,
    );
  }

  /// Marks a notification as read and invalidates the cached data for [uid].
  Future<void> markAsRead(String notificationId, {required String uid}) async {
    try {
      debugPrint(
          '[NotificationService] ✏️ UPDATE notifications/$notificationId { read: true }');
      await _firestore
          .collection('notifications')
          .doc(notificationId)
          .update({'read': true});
      _cache.invalidatePrefix('notifications.$uid');
      debugPrint(
          '[NotificationService] ✅ UPDATE notifications/$notificationId completed.');
    } catch (e) {
      debugPrint(
          '[NotificationService] ❌ UPDATE notifications/$notificationId failed: $e');
    }
  }

  /// Marks all notifications as read for a user.
  Future<void> markAllAsRead(String uid) async {
    try {
      debugPrint(
          '[NotificationService] 🔍 QUERY unread notifications for $uid (markAllAsRead)...');
      final batch = _firestore.batch();
      final snapshot = await _firestore
          .collection('notifications')
          .where('targetUserId', isEqualTo: uid)
          .where('read', isEqualTo: false)
          .get();
      debugPrint(
          '[NotificationService] ✅ QUERY returned ${snapshot.docs.length} unread notification(s).');

      for (final doc in snapshot.docs) {
        batch.update(doc.reference, {'read': true});
      }

      debugPrint(
          '[NotificationService] 💾 COMMIT batch mark-all-read for $uid (${snapshot.docs.length} docs)...');
      await batch.commit();
      _cache.invalidatePrefix('notifications.$uid');
      debugPrint(
          '[NotificationService] ✅ COMMIT mark-all-read completed for $uid.');
    } catch (e) {
      debugPrint('[NotificationService] ❌ markAllAsRead failed for $uid: $e');
    }
  }

  /// Creates a notification for a user.
  Future<void> createNotification({
    required String targetUserId,
    required String title,
    required String body,
    String? type,
  }) async {
    try {
      debugPrint(
          '[NotificationService] 📤 CREATE notification for targetUserId=$targetUserId (type=${type ?? 'info'})');
      await _firestore.collection('notifications').add({
        'targetUserId': targetUserId,
        'title': title,
        'body': body,
        'type': type ?? 'info',
        'read': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
      debugPrint(
          '[NotificationService] ✅ CREATE notification completed for targetUserId=$targetUserId.');
    } catch (e) {
      debugPrint('[NotificationService] ❌ CREATE notification failed: $e');
    }
  }
}

