import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/models/subscription.dart';

class FirestoreSubscriptionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference _userSubscriptionRef(String uid) {
    return _firestore.collection('users').doc(uid).collection('subscriptions');
  }
  Stream<List<Subscription>> watchSubscriptions(String uid){
    return _userSubscriptionRef(uid)
        .orderBy('nextBillingDate', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Subscription.fromFirestore(doc))
              .toList(),
    );
  }

  Future<void> saveSubscription(String uid, Subscription subscription) async {
    final collection = _userSubscriptionRef(uid);
    final docRef = subscription.id.trim().isEmpty
        ? collection.doc()
        : collection.doc(subscription.id);

    await docRef.set(subscription.toFirestore());
  }
  //Eliminar una suscripcion
  Future<void> deleteSubscription(String uid, String subscriptionId) async {
    await _userSubscriptionRef(uid).doc(subscriptionId).delete();
  }

  Future<void> seedMockDataIfNewUser(
      String uid,
      List<Subscription> initialSubscriptions,
    ) async {
      final userDocRef = _firestore.collection('users').doc(uid);
      final userDoc = await userDocRef.get();

      if (userDoc.exists && userDoc.data()?['hasSeededMocks'] == true) {
        return;
      }

      final batch = _firestore.batch();
      final subsCollection = _userSubscriptionRef(uid);

      for(final sub in initialSubscriptions){
        final docRef = sub.id.trim().isEmpty
            ? subsCollection.doc()
            : subsCollection.doc(sub.id);
        batch.set(docRef, sub.toFirestore());
      }

      batch.set(
        userDocRef,
        {
          'hasSeededMocks': true,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      await batch.commit();
  }
}