import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bulao_app/src/models/provider_model.dart';
import 'package:bulao_app/src/utils/logger_util.dart';

class ProviderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<ProviderModel>> getProvidersByCategory(String category) async {
    LoggerUtil.logs('Querying Firestore for providers with category: $category');
    final snapshot = await _firestore
        .collection('providers')
        .where('category', isEqualTo: category)
        .get();

    LoggerUtil.logs('Firestore returned ${snapshot.docs.length} documents.');
    return snapshot.docs
        .map((doc) => ProviderModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }
}
