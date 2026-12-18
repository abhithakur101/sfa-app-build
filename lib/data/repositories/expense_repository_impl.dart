import 'dart:typed_data';
import '../../domain/repositories/expense_repository.dart';
import '../datasource/remote/expense_api_service.dart';
import '../models/expense_models.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final ExpenseApiService _apiService;

  ExpenseRepositoryImpl(this._apiService);

  @override
  Future<List<EligiblePlanModel>> getEligiblePlans() async {
    return await _apiService.getEligiblePlans();
  }

  @override
  Future<ExpenseFormOptionsData> getExpenseFormOptions() async {
    final response = await _apiService.getExpenseFormOptions();
    return response.data;
  }

  @override
  Future<List<ExpenseCategoryModel>> getExpenseCategories() async {
    final response = await _apiService.getExpenseCategories();
    return response.data;
  }

  @override
  Future<List<ExpenseLimitData>> getExpenseLimits() async {
    final response = await _apiService.getExpenseLimits();
    return response.data;
  }

  @override
  Future<ExpenseClaimListData> getExpenseClaims({
    required String claimType,
    String? statusGroup,
    String? q,
    String? fromDate,
    String? toDate,
    int page = 0,
    int size = 20,
  }) async {
    final response = await _apiService.getExpenseClaims(
      claimType: claimType,
      statusGroup: statusGroup,
      q: q,
      fromDate: fromDate,
      toDate: toDate,
      page: page,
      size: size,
    );
    return response.data;
  }

  @override
  Future<ExpenseClaimDetailModel> getExpenseClaimDetail(String claimUuid) async {
    final response = await _apiService.getExpenseClaimDetail(claimUuid);
    return response.data;
  }

  @override
  Future<ExpenseClaimDetailModel> createExpenseClaim(
    ExpenseClaimCreateRequest request,
    List<String> filePaths, {
    String? idempotencyKey,
  }) async {
    final response = await _apiService.createExpenseClaim(
      request,
      filePaths,
      idempotencyKey: idempotencyKey,
    );
    return response.data;
  }

  @override
  Future<void> cancelExpenseClaim(String claimUuid, {String? remarks}) async {
    await _apiService.cancelExpenseClaim(claimUuid, remarks: remarks);
  }

  @override
  Future<ExpenseClaimDetailModel> resubmitExpenseClaim(
    String claimUuid,
    ExpenseClaimCreateRequest request,
    List<String> newFilePaths, {
    String? idempotencyKey,
  }) async {
    final response = await _apiService.resubmitExpenseClaim(
      claimUuid,
      request,
      newFilePaths,
      idempotencyKey: idempotencyKey,
    );
    return response.data;
  }

  @override
  Future<void> uploadClaimDocuments(String claimUuid, List<String> filePaths) async {
    await _apiService.uploadClaimDocuments(claimUuid, filePaths);
  }

  @override
  Future<void> deleteClaimDocument(String claimUuid, String documentUuid) async {
    await _apiService.deleteClaimDocument(claimUuid, documentUuid);
  }

  @override
  Future<Uint8List> downloadDocumentFile(String claimUuid, String documentUuid) async {
    return await _apiService.downloadDocumentFile(claimUuid, documentUuid);
  }
}
