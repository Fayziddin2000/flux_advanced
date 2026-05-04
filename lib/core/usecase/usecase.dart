import '../resources/data_state.dart';

abstract class UseCase<T, P> {
  const UseCase();
  Future<DataState<T>> call(P params);
}

class NoParams {
  const NoParams();
}
