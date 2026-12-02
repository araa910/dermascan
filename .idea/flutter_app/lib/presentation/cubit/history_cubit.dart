import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/history_item.dart';
import '../../domain/usecases/delete_history.dart';
import '../../domain/usecases/get_history.dart';

abstract class HistoryState extends Equatable {
  const HistoryState();
  @override
  List<Object?> get props => [];
}

class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

class HistoryLoaded extends HistoryState {
  final List<HistoryItem> items;
  const HistoryLoaded(this.items);
  @override
  List<Object?> get props => [items];
}

class HistoryError extends HistoryState {
  final String message;
  const HistoryError(this.message);
  @override
  List<Object?> get props => [message];
}

class HistoryCubit extends Cubit<HistoryState> {
  final GetHistory getHistory;
  final DeleteHistory deleteHistory;

  HistoryCubit(this.getHistory, this.deleteHistory)
      : super(const HistoryLoading());

  Future<void> load() async {
    emit(const HistoryLoading());
    try {
      emit(HistoryLoaded(await getHistory()));
    } catch (_) {
      emit(const HistoryError('Riwayat tidak dapat dimuat.'));
    }
  }

  Future<void> delete(int id) async {
    await deleteHistory(id);
    await load();
  }
}
