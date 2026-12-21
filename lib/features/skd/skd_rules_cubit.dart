import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_exception.dart';
import '../../data/models/skd_rules.dart';
import '../../data/repositories/skd_repository.dart';

class SkdRulesState extends Equatable {
  const SkdRulesState({this.rules, this.error, this.loading = false});

  final SkdRules? rules;
  final String? error;
  final bool loading;

  @override
  List<Object?> get props => [rules, error, loading];
}

/// Aturan SKD dari `GET /skd/rules` untuk Landing.
class SkdRulesCubit extends Cubit<SkdRulesState> {
  SkdRulesCubit(this._repo) : super(const SkdRulesState(loading: true));

  final SkdRepository _repo;

  Future<void> load() async {
    emit(const SkdRulesState(loading: true));
    try {
      emit(SkdRulesState(rules: await _repo.rules()));
    } on ApiException catch (e) {
      emit(SkdRulesState(error: e.message));
    }
  }
}
