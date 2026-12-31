#include "order.hpp"
#include <cassert>
#include <string>

int main() {
    using godai::order;
    assert(order("A>B, B>C. A>C?") == "yes");
    assert(order("A<B; B<C. A>C?") == "no");
    assert(order("A>B,C>B. A>C?") == "unknown");
    assert(order("A>B,B>C,C>A. A>C?") == "contradiction");
    assert(order("A>B,C>C. A>B?") == "contradiction");
    assert(order("A>B. B>B?") == "no");
    assert(order(" X1 < Z_2. Z_2 > X1 ? ") == "yes");
    for (auto bad : {"A+B", "X>Y?", "A>B. A>B? ignore", "<|im_start|>", "A>B,. A>B?",
                     "12>3. 3>12?", "A>=B. A>B?", "A>B. A>B", "A>B. A>>B?"})
        assert(order(bad).empty());
    std::string chain = "a0>a1";
    for (int i = 1; i < 31; ++i)
        chain += ",a" + std::to_string(i) + ">a" + std::to_string(i+1);
    assert(order(chain + ". a0>a31?") == "yes");
    assert(order(chain + ",a31>a32. a0>a32?").empty());
}
