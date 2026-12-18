import 'dart:typed_data';
import '../../data/models/expense_models.dart';

abstract class ExpenseRepository {
  Future<List<EligiblePlanModel>> getEligiblePlans();

  Future<ExpenseFormOptionsData> getExpenseFormOptions();

  Future<List<ExpenseCategoryModel>> getExpenseCategories();

  Future<List<ExpenseLimitData>> getExpenseLimits();

  Future<ExpenseClaimListData> getExpenseClaims({
    required String claimType,
    String? statusGroup,
    String? q,
    String? fromDate,
    String? toDate,
    int page = 0,
    int size = 20,
  });

  Future<ExpenseClaimDetailModel> getExpenseClaimDetail(String claimUuid);

  Future<ExpenseClaimDetailModel> createExpenseClaim(
    ExpenseClaimCreateRequest request,
    List<String> filePaths, {
    String? idempotencyKey,
  });

  Future<void> cancelExpenseClaim(String claimUuid, {String? remarks});

  Future<ExpenseClaimDetailModel> resubmitExpenseClaim(
    String claimUuid,
    ExpenseClaimCreateRequest request,
    List<String> newFilePaths, {
    String? idempotencyKey,
  });

  Future<void> uploadClaimDocuments(String claimUuid, List<String> filePaths);

  Future<void> deleteClaimDocument(String claimUuid, String documentUuid);

  Future<Uint8List> downloadDocumentFile(String claimUuid, String documentUuid);
}
