import '../entities/outlet.dart';
import '../entities/paginated_outlets.dart';
import '../repositories/ticket_repository.dart';
import '../../data/models/active_visit_response.dart';

enum TicketType { planned, unplanned }

class GetTicketsUseCase {
  final TicketRepository repository;

  GetTicketsUseCase(this.repository);

  Future<ActiveVisitResponse> executeActiveVisit() {
    return repository.getActiveVisit();
  }

  Future<List<Outlet>> executePlanned({
    String? customerType,
    String? searchQuery,
  }) {
    return repository.getPlannedTickets(
      customerType: customerType,
      searchQuery: searchQuery,
    );
  }

  Future<PaginatedOutlets> executeUnplanned({
    String? customerType,
    required String date,
    int page = 0,
    String planType = 'LOCAL',
    String? searchQuery,
    int size = 20,
  }) {
    return repository.getUnplannedTickets(
      customerType: customerType,
      date: date,
      page: page,
      planType: planType,
      searchQuery: searchQuery,
      size: size,
    );
  }
}
