import 'package:flutter_kinori/core/utils/logger.dart';
import 'package:flutter_kinori/domain/repositories/user_repo.dart';
import 'package:get/get.dart';
import '../../../../data/models/document_model.dart';

class TermsAndPolicyCtrl extends GetxController {
  final UserRepo userRepo;

  TermsAndPolicyCtrl(this.userRepo);

  Rxn<DocumentModel> document = Rxn<DocumentModel>();
  RxBool isLoading = true.obs;

  late String slug;

  @override
  void onInit() {
    super.onInit();
    slug = Get.arguments as String;
    fetchDocument();
  }

  Future<void> fetchDocument() async {
    try {
      isLoading.value = true;

      final response = await userRepo.getDocumentBySlug(slug: slug);

      if (response.isSuccess && response.data != null) {
        if (response.data is Map) {
          if (response.data.containsKey('r')) {
            document.value = DocumentModel.fromJson(response.data['r']);
          } else {
            document.value = DocumentModel.fromJson(response.data);
          }
        }
        logger.i('Document fetched: ${document.value?.title}');
      } else {
        logger.e('Failed to fetch document: ${response.message}');
      }
    } catch (e) {
      logger.e('Error fetching document: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> retry() async {
    await fetchDocument();
  }
}