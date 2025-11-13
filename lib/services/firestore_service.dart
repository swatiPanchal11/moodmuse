import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ---------- USER PROFILE ----------

  /// Creates a user profile if it doesn't already exist.
  Future<void> createUserProfile(String userId, Map<String, dynamic> data) async {
    final userDoc = _db.collection('users').doc(userId);
    final docSnapshot = await userDoc.get();

    if (!docSnapshot.exists) {
      await userDoc.set({
        'createdAt': FieldValue.serverTimestamp(),
        ...data,
      });
    }
  }

  /// Updates user profile settings (e.g., name, preferences, etc.)
  Future<void> updateUserProfile(String userId, Map<String, dynamic> newData) async {
    try {
      await _db.collection('users').doc(userId).update(newData);
    } catch (e) {
      print("❌ Error updating profile: $e");
    }
  }

  /// Retrieves a user’s profile
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final doc = await _db.collection('users').doc(userId).get();
      return doc.exists ? doc.data() : null;
    } catch (e) {
      print("❌ Error fetching user profile: $e");
      return null;
    }
  }

  // ---------- MOOD ENTRIES ----------

  /// Adds a mood entry with optional note and timestamp
  Future<void> addMoodEntry(String userId, Map<String, dynamic> entryData) async {
    try {
      await _db.collection('mood_entries').add({
        'userId': userId,
        'timestamp': FieldValue.serverTimestamp(),
        ...entryData,
      });
    } catch (e) {
      print("❌ Error adding mood entry: $e");
    }
  }

  /// Fetches all mood entries for a user
  Future<List<Map<String, dynamic>>> getMoodEntries(String userId) async {
    final snapshot = await _db
        .collection('mood_entries')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .get();

    return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
  }

  /// Streams mood entries for real-time UI updates
  Stream<List<Map<String, dynamic>>> streamMoodEntries(String userId) {
    return _db
        .collection('mood_entries')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList());
  }

  /// Updates a mood entry
  Future<void> updateMoodEntry(String docId, Map<String, dynamic> newData) async {
    try {
      await _db.collection('mood_entries').doc(docId).update(newData);
    } catch (e) {
      print("❌ Error updating mood entry: $e");
    }
  }

  /// Deletes a mood entry
  Future<void> deleteMoodEntry(String docId) async {
    try {
      await _db.collection('mood_entries').doc(docId).delete();
    } catch (e) {
      print("❌ Error deleting mood entry: $e");
    }
  }

  // ---------- JOURNAL ENTRIES ----------

  /// Adds a journal entry for a user
  Future<void> addJournalEntry(String userId, Map<String, dynamic> entryData) async {
    try {
      await _db.collection('journal_entries').add({
        'userId': userId,
        'timestamp': FieldValue.serverTimestamp(),
        ...entryData,
      });
    } catch (e) {
      print("❌ Error adding journal entry: $e");
    }
  }

  /// Gets journal entries ordered by latest
  Future<List<Map<String, dynamic>>> getJournalEntries(String userId) async {
    final snapshot = await _db
        .collection('journal_entries')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .get();

    return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
  }

  /// Deletes a journal entry
  Future<void> deleteJournalEntry(String docId) async {
    try {
      await _db.collection('journal_entries').doc(docId).delete();
    } catch (e) {
      print("❌ Error deleting journal entry: $e");
    }
  }

  /// Updates a journal entry
  Future<void> updateJournalEntry(String docId, Map<String, dynamic> newData) async {
    try {
      await _db.collection('journal_entries').doc(docId).update(newData);
    } catch (e) {
      print("❌ Error updating journal entry: $e");
    }
  }

  // ---------- APP SETTINGS (Optional) ----------

  /// Store app-specific settings or preferences
  Future<void> setAppSettings(String userId, Map<String, dynamic> settings) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('settings')
        .doc('app')
        .set(settings);
  }

  /// Retrieve app settings
  Future<Map<String, dynamic>?> getAppSettings(String userId) async {
    final doc = await _db.collection('users').doc(userId).collection('settings').doc('app').get();
    return doc.exists ? doc.data() : null;
  }

  // ---------- CHAT ----------

  /// Get or create a chat session for the user
  Future<String> getOrCreateChatSession(String userId) async {
    final userChats = _db.collection('users').doc(userId).collection('chat_sessions');

    final query = await userChats.limit(1).get();

    if (query.docs.isNotEmpty) {
      return query.docs.first.id; // reuse existing
    }

    final docRef = await userChats.add({
      'createdAt': FieldValue.serverTimestamp(),
      'lastMessage': null,
    });

    return docRef.id;
  }

  /// Stream chat messages for real-time updates
  Stream<List<Map<String, dynamic>>> getChatMessagesStream(String userId, String sessionId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('chat_sessions')
        .doc(sessionId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList());
  }

  /// Add a new message to a chat session
  Future<void> addMessageToSession(
      String userId,
      String sessionId,
      String senderId,
      String message, {
        String senderType = "user",
      }) async {
    try {
      final messageData = {
        'senderId': senderId,
        'senderType': senderType, // "user" or "bot"
        'message': message,
        'timestamp': FieldValue.serverTimestamp(),
      };

      await _db
          .collection('users')
          .doc(userId)
          .collection('chat_sessions')
          .doc(sessionId)
          .collection('messages')
          .add(messageData);

      // Update session metadata
      await _db
          .collection('users')
          .doc(userId)
          .collection('chat_sessions')
          .doc(sessionId)
          .update({'lastMessage': message});
    } catch (e) {
      print("❌ Error adding message: $e");
    }
  }
}
