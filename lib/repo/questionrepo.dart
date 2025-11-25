import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/question_model.dart';

class QuestionFireBaseProvider {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<QuestionModel>> getQuestionList() {
    return _firestore
        .collection('question')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => QuestionModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> addQuestion(QuestionModel question) {
    return _firestore.collection("question").add(question.toMap());
  }
}
