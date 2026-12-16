# include <iostream>
# include "src/Calculator.h"

int main(int argc, char* argv[]) {
    std::cout << "Hello from main!" << std::endl;

    Calculator calculator;
    std::cout << "Answer is: " << calculator.Subtract(44, 2) << std::endl;

    return 0;
}