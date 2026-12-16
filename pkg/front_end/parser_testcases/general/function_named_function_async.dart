Future<void> Function() async => 0;
Future<void> Function() async {}
Stream<int> Function() async* {}
Stream<int> Function() async* => 0;
Iterable<int> Function() sync* {}
Iterable<int> Function() sync* => 0;
int Function() sync {}
int Function() sync => 0;

class C {
  Future<void> Function() async => 0;
  Future<void> Function<T>(T x) async {}
  static Stream<int> Function() async* {}
  Iterable<int> Function(int x) sync* {}
  int Function() async = throw 0;
  int Function() sync = throw 0;
}

void f() {
  Future<void> Function() async => 0;
  Function() async => 0;
}
