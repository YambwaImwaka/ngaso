import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/review_model.dart';

abstract class ReviewService {
  Future<void> addReview({
    required String bookingId,
    required String seekerId,
    required String providerId,
    required double rating,
    required String comment,
  });
  Stream<List<ReviewModel>> getReviewsForProvider(String providerId);
}

class FirebaseReviewService implements ReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  @override
  Future<void> addReview({
    required String bookingId,
    required String seekerId,
    required String providerId,
    required double rating,
    required String comment,
  }) async {
    final id = _uuid.v4();
    final review = ReviewModel(
      id: id,
      bookingId: bookingId,
      seekerId: seekerId,
      providerId: providerId,
      rating: rating,
      comment: comment,
      createdAt: DateTime.now(),
    );

    await _firestore.collection('reviews').doc(id).set(review.toMap());
  }

  @override
  Stream<List<ReviewModel>> getReviewsForProvider(String providerId) {
    return _firestore
        .collection('reviews')
        .where('providerId', isEqualTo: providerId)
        .snapshots()
        .map((snapshot) {
      final reviews = snapshot.docs
          .map((doc) => ReviewModel.fromMap(doc.data()))
          .toList();
      reviews.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return reviews;
    });
  }
}
