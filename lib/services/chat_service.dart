import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/match_model.dart';
import '../models/message_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

 
  Stream<List<MatchModel>> getMatchesStream(String currentUserId) {
    return _firestore
        .collection('matches')
        .where('users', arrayContains: currentUserId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return MatchModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Stream<List<MessageModel>> getMessagesStream(String matchId) {
    return _firestore
        .collection('matches')
        .doc(matchId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        
        return MessageModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<void> sendMessage(String matchId, MessageModel message) async {
    try {
    
      await _firestore
          .collection('matches')
          .doc(matchId)
          .collection('messages')
          .add(message.toMap());

      
      await _firestore.collection('matches').doc(matchId).update({
        'lastMessage': message.text,
        'lastMessageTime': message.timestamp,
      });
    } catch (e) {
      print("Error sending message: $e");
    }
  }

  Future<void> markMessagesAsRead(String matchId, String currentUserId) async {
    try {
   
      final querySnapshot = await _firestore
          .collection('matches')
          .doc(matchId)
          .collection('messages')
          .where('isRead', isEqualTo: false)
          .get();

      if (querySnapshot.docs.isEmpty) return;

      final batch = _firestore.batch();
      bool hasUpdates = false;

      for (var doc in querySnapshot.docs) {
        final data = doc.data();
    
        if (data['senderId'] != currentUserId) {
          batch.update(doc.reference, {'isRead': true});
          hasUpdates = true;
        }
      }

      if (hasUpdates) {
        await batch.commit();
      }
    } catch (e) {
      print("Error marking messages as read: $e");
    }
  }


  Future<void> deleteMessage(String matchId, String messageId) async {
    try {
      await _firestore
          .collection('matches')
          .doc(matchId)
          .collection('messages')
          .doc(messageId)
          .delete();
    } catch (e) {
      print("Error deleting message: $e");
    }
  }
}
