abstract() async {}
abstract() async => 0;
abstract() async* {}
abstract() async* => 0;
abstract() sync {}
abstract() sync => 0;
abstract() sync* {}
abstract() sync* => 0;
static() async => 0;
external() sync* {}
late() async {}
required() async* {}

external (int, int) async;
late (int, int)? sync;

class C {
  abstract() async* {}
  abstract() async* => 0;
  static() async => 0;
  external() async* {}
  late() sync* {}
  required() async {}
  static (int, int) async = (1, 2);
  static (int, int)? sync() => null;
}
