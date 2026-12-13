export module test;
import add;
import std;

export void test();

module: private;

void test() {
  std::println("test value: {}", add(1, 3));
}
