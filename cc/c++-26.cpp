#include <meta>
#include <iostream>

struct Person {
  char name[16];
  int age;
};

int main() {
  auto person = Person{"Alice", 30};
  std::cout << "{ ";
  template for (constexpr auto member : std::meta::nonstatic_data_members_of(^^Person)) {
    std::cout
    << std::meta::identifier_of(member)
    << " = "
    << person.[:member:]
    << ", ";
  }
  std::cout << "}\n";
}
