import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../../core/firebase_setup.dart';
import '../models.dart';

class NotificationRepository {
  final _db = FirebaseFirestore.instance;

  Stream<List<NotificationDoc>> ofUser(String uid) {
    return _db
        .collection('notifications')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((s) => s.docs.map(NotificationDoc.fromDoc).toList());
  }

  Future<void> markRead(String id) async {
    await _db.collection('notifications').doc(id).update({'read': true});
  }
}

class AdminRepository {
  final _db = FirebaseFirestore.instance;

  Stream<List<AppUserDoc>> users() {
    return _db.collection('users').orderBy('displayName').snapshots().map((s) => s.docs.map(AppUserDoc.fromDoc).toList());
  }

  Stream<String?> myClinicId(String adminUid) {
    return _db
        .collection('clinics')
        .where('adminUid', isEqualTo: adminUid)
        .limit(1)
        .snapshots()
        .map((s) => s.docs.isEmpty ? null : s.docs.first.id);
  }
}

class AiRepository {
  final _fn = FirebaseFunctions.instanceFor(region: functionsRegion);

  // Sends the chat history and gets the assistant's answer.
  Future<AiMessage> ask(List<AiMessage> history) async {
    final res = await _fn.httpsCallable(
      'aiAssistant',
      options: HttpsCallableOptions(timeout: const Duration(seconds: 90)),
    ).call({
      'messages': [
        for (final m in history) {'role': m.role, 'text': m.text},
      ],
    });
    final data = res.data as Map;
    return AiMessage(
      role: 'assistant',
      text: data['text'] as String,
      emergency: data['emergency'] == true,
      doctorIds: [for (final id in (data['doctorIds'] as List? ?? [])) id as String],
    );
  }
}
