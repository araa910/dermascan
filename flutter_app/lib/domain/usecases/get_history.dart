import '../entities/history_item.dart';
import '../repositories/screening_repository.dart';

class GetHistory {
  final ScreeningRepository repository;
  GetHistory(this.repository);

  Future<List<HistoryItem>> call() => repository.getHistory();
}
