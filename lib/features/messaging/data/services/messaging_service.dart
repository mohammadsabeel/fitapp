import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/message_model.dart';

class MessagingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Send a message
  Future<void> sendMessage(MessageModel message) async {
    try {
      // Add message to messages collection
      await _firestore.collection('messages').add(message.toFirestore());

      // Update or create conversation
      await _updateConversation(message);
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  // Get messages between two users
  Stream<List<MessageModel>> getMessages(String userId1, String userId2) {
    return _firestore
        .collection('messages')
        .where('senderId', whereIn: [userId1, userId2])
        .where('receiverId', whereIn: [userId1, userId2])
        .orderBy('sentAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MessageModel.fromFirestore(doc))
              .where(
                (message) =>
                    (message.senderId == userId1 &&
                        message.receiverId == userId2) ||
                    (message.senderId == userId2 &&
                        message.receiverId == userId1),
              )
              .toList(),
        );
  }

  // Get user conversations
  Stream<List<ConversationModel>> getUserConversations(String userId) {
    return _firestore
        .collection('conversations')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ConversationModel.fromFirestore(doc))
              .toList(),
        );
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(String conversationId, String userId) async {
    try {
      final batch = _firestore.batch();

      final messages = await _firestore
          .collection('messages')
          .where('receiverId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      for (final doc in messages.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      // Update conversation unread count
      final conversationRef = _firestore
          .collection('conversations')
          .doc(conversationId);
      batch.update(conversationRef, {'unreadCount.$userId': 0});

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to mark messages as read: $e');
    }
  }

  // Create announcement (Admin only)
  Future<void> createAnnouncement(AnnouncementModel announcement) async {
    try {
      await _firestore
          .collection('announcements')
          .add(announcement.toFirestore());
    } catch (e) {
      throw Exception('Failed to create announcement: $e');
    }
  }

  // Get announcements for user role
  Stream<List<AnnouncementModel>> getAnnouncements(String userRole) {
    return _firestore
        .collection('announcements')
        .where('targetRoles', arrayContains: userRole)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AnnouncementModel.fromFirestore(doc))
              .where(
                (announcement) =>
                    announcement.expiresAt == null ||
                    announcement.expiresAt!.isAfter(DateTime.now()),
              )
              .toList(),
        );
  }

  // Delete announcement (Admin only)
  Future<void> deleteAnnouncement(String announcementId) async {
    try {
      await _firestore.collection('announcements').doc(announcementId).update({
        'isActive': false,
      });
    } catch (e) {
      throw Exception('Failed to delete announcement: $e');
    }
  }

  // Send workout recommendation
  Future<void> sendWorkoutRecommendation({
    required String trainerId,
    required String traineeId,
    required String workoutId,
    required String message,
  }) async {
    try {
      final workoutMessage = MessageModel(
        id: '',
        senderId: trainerId,
        receiverId: traineeId,
        content: message,
        type: MessageType.workout,
        sentAt: DateTime.now(),
        metadata: {'workoutId': workoutId},
      );

      await sendMessage(workoutMessage);
    } catch (e) {
      throw Exception('Failed to send workout recommendation: $e');
    }
  }

  // Send feedback
  Future<void> sendFeedback({
    required String trainerId,
    required String traineeId,
    required String feedback,
    double? rating,
  }) async {
    try {
      final feedbackMessage = MessageModel(
        id: '',
        senderId: trainerId,
        receiverId: traineeId,
        content: feedback,
        type: MessageType.feedback,
        sentAt: DateTime.now(),
        metadata: {'rating': rating},
      );

      await sendMessage(feedbackMessage);
    } catch (e) {
      throw Exception('Failed to send feedback: $e');
    }
  }

  // Private method to update conversation
  Future<void> _updateConversation(MessageModel message) async {
    final participants = [message.senderId, message.receiverId]..sort();
    final conversationId = '${participants[0]}_${participants[1]}';

    final conversationRef = _firestore
        .collection('conversations')
        .doc(conversationId);

    await _firestore.runTransaction((transaction) async {
      final conversationDoc = await transaction.get(conversationRef);

      final unreadCount = <String, int>{};
      if (conversationDoc.exists) {
        final data = conversationDoc.data() as Map<String, dynamic>;
        final currentUnread = Map<String, int>.from(data['unreadCount'] ?? {});
        unreadCount.addAll(currentUnread);
      }

      // Increment unread count for receiver
      unreadCount[message.receiverId] =
          (unreadCount[message.receiverId] ?? 0) + 1;
      // Keep sender's unread count as is
      unreadCount[message.senderId] = unreadCount[message.senderId] ?? 0;

      final conversation = ConversationModel(
        id: conversationId,
        participants: participants,
        lastMessage: message.content,
        lastMessageTime: message.sentAt,
        unreadCount: unreadCount,
        createdAt: conversationDoc.exists
            ? (conversationDoc.data() as Map<String, dynamic>)['createdAt']
                  .toDate()
            : DateTime.now(),
      );

      transaction.set(conversationRef, conversation.toFirestore());
    });
  }
}

// Providers
final messagingServiceProvider = Provider<MessagingService>(
  (ref) => MessagingService(),
);

final userConversationsProvider =
    StreamProvider.family<List<ConversationModel>, String>((ref, userId) {
      final service = ref.read(messagingServiceProvider);
      return service.getUserConversations(userId);
    });

final messagesProvider =
    StreamProvider.family<List<MessageModel>, MessageQuery>((ref, query) {
      final service = ref.read(messagingServiceProvider);
      return service.getMessages(query.userId1, query.userId2);
    });

final announcementsProvider =
    StreamProvider.family<List<AnnouncementModel>, String>((ref, userRole) {
      final service = ref.read(messagingServiceProvider);
      return service.getAnnouncements(userRole);
    });

class MessageQuery {
  final String userId1;
  final String userId2;

  MessageQuery({required this.userId1, required this.userId2});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MessageQuery &&
          runtimeType == other.runtimeType &&
          userId1 == other.userId1 &&
          userId2 == other.userId2;

  @override
  int get hashCode => userId1.hashCode ^ userId2.hashCode;
}
