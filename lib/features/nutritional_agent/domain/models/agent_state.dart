import 'nutritional_result.dart';

sealed class AgentState {}

class AgentInitial extends AgentState {}

class AgentThinking extends AgentState {
  final String currentStep;
  AgentThinking(this.currentStep);
}

class AgentSuccess extends AgentState {
  final NutritionalResult result;
  AgentSuccess(this.result);
}

class AgentError extends AgentState {
  final String error;
  AgentError(this.error);
}
