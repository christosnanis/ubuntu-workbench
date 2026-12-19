#include <iostream>
#include <limits>

#include "gtest/gtest.h"
#include "../src/Calculator.h"

class CalculatorTestAdvanced : public ::testing::Test {
    protected:
        void SetUp() override {
        }

        void TearDown() override {
            std::cout << "\n\033[1;33m[FIXTURE] Exiting CalculatorTestAdvanced!\033[0m"
            << std::endl;
        }

        Calculator calculator;
};

TEST_F(CalculatorTestAdvanced, Adding) {
    EXPECT_EQ(0, calculator.Add(-1, 1));
    EXPECT_EQ(-2, calculator.Add(-1, -1));
}

TEST_F(CalculatorTestAdvanced, Subtraction) {
    EXPECT_EQ(5, calculator.Subtract(10, 5));
}

TEST_F(CalculatorTestAdvanced, Multiplication) {
    EXPECT_EQ(1, calculator.Multiply(1, 1));
    EXPECT_EQ(0, calculator.Multiply(1, 0));
}

TEST_F(CalculatorTestAdvanced, Division) {
    EXPECT_EQ(2, calculator.Divide(2, 1));
}

TEST_F(CalculatorTestAdvanced, DivisionFloat) {
    EXPECT_EQ(0.5, calculator.Divide(1, 2));
}

TEST_F(CalculatorTestAdvanced, DivisionByZero) {
    EXPECT_EQ(std::numeric_limits<double>::infinity(), calculator.Divide(1, 0));
}