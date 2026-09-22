import '../read_model/empire_overview_view.dart';

sealed class EmpireOverviewState {
  const EmpireOverviewState();
}

final class EmpireOverviewLoading extends EmpireOverviewState {
  const EmpireOverviewLoading();
}

final class EmpireOverviewReady extends EmpireOverviewState {
  const EmpireOverviewReady(this.view);
  final EmpireOverviewView view;
}

final class EmpireOverviewFailure extends EmpireOverviewState {
  const EmpireOverviewFailure(this.code);
  final EmpireOverviewFailureCode code;
}

enum EmpireOverviewFailureCode {
  requestFailed,
  responseIncompatible,
  sessionUnavailable,
}
