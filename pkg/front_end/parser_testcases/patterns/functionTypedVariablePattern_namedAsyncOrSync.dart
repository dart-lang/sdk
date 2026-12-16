Object f(Object o) => switch (o) {
  int Function() async => 0,
  int Function() sync => 1,
  int Function()? async => 2,
  int Function() async when true => 3,
  _ => 4,
};
