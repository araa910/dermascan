import '../repositories/screening_repository.dart';

class DeleteHistory {
  final ScreeningRepository repository;
  DeleteHistory(this.repository);

  Future<void> call(int id) => repository.deleteHistory(id);
}
