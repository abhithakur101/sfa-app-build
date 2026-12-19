import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../data/datasource/remote/visit_api_service.dart';
import '../../data/models/visit_check_in_models.dart';
import '../../data/models/visit_history_models.dart';

/// A date header followed by the visit cards of that day.
class VisitHistoryGroup {
  final String dateKey; // yyyy-MM-dd
  final List<VisitHistoryItem> items;
  VisitHistoryGroup(this.dateKey, this.items);
}

class VisitHistoryViewModel extends GetxController {
  static const int pageSize = 20;

  final VisitApiService _visitApiService = VisitApiService();

  final Rx<DateTime?> _selectedDate = Rx<DateTime?>(null);
  final RxString result = 'ALL'.obs; // ALL | WITH_ORDER | WITHOUT_ORDER
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxnString errorMessage = RxnString();
  final RxList<VisitHistoryItem> items = <VisitHistoryItem>[].obs;
  final Rx<VisitHistorySummary> summary = VisitHistorySummary().obs;

  int _page = 0;
  int _totalPages = 0;
  int _requestSeq = 0;

  static final NumberFormat _rupee =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);

  DateTime? get selectedDate => _selectedDate.value;
  bool get hasMore => _page < _totalPages - 1;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  // ---------------- Date control ----------------

  String get dateText {
    final d = _selectedDate.value;
    if (d == null) return 'All Visit';
    return DateFormat('dd MMM yyyy').format(d);
  }

  bool get canClearDate => _selectedDate.value != null;
  bool get canGoPrevious => _selectedDate.value != null;
  bool get canGoNext {
    final d = _selectedDate.value;
    if (d == null) return false;
    final today = DateTime.now();
    return DateTime(d.year, d.month, d.day)
        .isBefore(DateTime(today.year, today.month, today.day));
  }

  String get emptyHint {
    final d = _selectedDate.value;
    if (d == null) return 'No visits recorded yet';
    return 'No visits recorded on ${DateFormat('d MMM yyyy').format(d)}';
  }

  void nextDate() {
    final d = _selectedDate.value;
    if (d == null || !canGoNext) return;
    _setDate(DateTime(d.year, d.month, d.day + 1));
  }

  void previousDate() {
    final d = _selectedDate.value;
    if (d == null) return;
    _setDate(DateTime(d.year, d.month, d.day - 1));
  }

  void clearDate() {
    if (_selectedDate.value == null) return;
    _setDate(null);
  }

  void selectDate(DateTime date) {
    _setDate(DateTime(date.year, date.month, date.day));
  }

  void _setDate(DateTime? d) {
    _selectedDate.value = d;
    load();
  }

  void setResult(String value) {
    if (result.value == value) return;
    result.value = value;
    load();
  }

  // ---------------- Loading ----------------

  Future<void> load() => _fetch(reset: true);

  Future<void> refreshList() => _fetch(reset: true, showSpinner: false);

  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || !hasMore) return;
    await _fetch(reset: false);
  }

  Future<void> _fetch({required bool reset, bool showSpinner = true}) async {
    final seq = ++_requestSeq;
    final targetPage = reset ? 0 : _page + 1;

    if (reset) {
      if (showSpinner) isLoading.value = true;
      isLoadingMore.value = false;
      errorMessage.value = null;
    } else {
      isLoadingMore.value = true;
    }

    try {
      final d = _selectedDate.value;
      final res = await _visitApiService.getVisitHistory(
        date: d == null ? null : DateFormat('yyyy-MM-dd').format(d),
        result: result.value,
        page: targetPage,
        size: pageSize,
      );
      if (seq != _requestSeq) return; // a newer request superseded this one

      final data = res.data;
      if (data == null) {
        if (reset) items.clear();
        _page = 0;
        _totalPages = 0;
        return;
      }
      summary.value = data.summary;
      _page = data.page;
      _totalPages = data.totalPages;
      if (reset) {
        items.assignAll(data.content);
      } else {
        items.addAll(data.content);
      }
    } catch (e) {
      if (seq != _requestSeq) return;
      final msg = e is VisitApiException
          ? e.message
          : 'Unable to load visit history. Please try again.';
      if (reset) {
        items.clear();
        errorMessage.value = msg;
      } else {
        Get.snackbar('Visit History', msg, snackPosition: SnackPosition.BOTTOM);
      }
    } finally {
      if (seq == _requestSeq) {
        isLoading.value = false;
        isLoadingMore.value = false;
      }
    }
  }

  /// Groups [items] by visitDate, preserving API order (newest first).
  List<VisitHistoryGroup> get groups {
    final map = <String, List<VisitHistoryItem>>{};
    for (final it in items) {
      map.putIfAbsent(it.visitDate, () => <VisitHistoryItem>[]).add(it);
    }
    return map.entries.map((e) => VisitHistoryGroup(e.key, e.value)).toList();
  }

  // ---------------- Formatting helpers ----------------

  static String formatRupees(num? v) => _rupee.format(v ?? 0);

  /// "18 Dec 2026" from yyyy-MM-dd.
  static String formatGroupDate(String ymd) {
    final d = DateTime.tryParse(ymd);
    return d == null ? ymd : DateFormat('dd MMM yyyy').format(d);
  }

  /// "18 Dec '26" from yyyy-MM-dd.
  static String formatCardDate(String ymd) {
    final d = DateTime.tryParse(ymd);
    return d == null ? '-' : DateFormat("dd MMM ''yy").format(d);
  }

  /// "12:30 PM" in the device time zone; "-" when null.
  static String formatTime(DateTime? utc) {
    if (utc == null) return '-';
    return DateFormat('hh:mm a').format(utc.toLocal());
  }

  /// "<1 min", "21 min", "1h 5m"; "-" when null.
  static String formatDuration(int? seconds) {
    if (seconds == null) return '-';
    final mins = seconds ~/ 60;
    if (mins < 1) return '<1 min';
    if (mins < 60) return '$mins min';
    final h = mins ~/ 60;
    final m = mins % 60;
    return '${h}h ${m}m';
  }

  /// "PENDING" / "partially_approved" -> "Pending" / "Partially Approved".
  static String titleCase(String? s) {
    if (s == null || s.trim().isEmpty) return '';
    return s
        .trim()
        .replaceAll('_', ' ')
        .toLowerCase()
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}
