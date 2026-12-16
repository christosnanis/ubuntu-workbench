#include <iostream>

#include "gtest/gtest.h"
#include "../src/Calculator.h"

class TestBase : public ::testing::Test {
    protected:
        void SetUp() override {
        }

        void TearDown() override {
            std::cout << "\n\033[1;33m[FIXTURE] Exiting TestBase!\033[0m"
            << std::endl;
        }

        Calculator calculator;
};

TEST_F(TestBase, Adding) {
    EXPECT_EQ(2, calculator.Add(1, 1));
}

TEST_F(TestBase, Subtraction) {
    EXPECT_EQ(5, calculator.Subtract(10, 5));
}

TEST_F(TestBase, Multiplication) {
    EXPECT_EQ(2, calculator.Multiply(1, 2));
}

TEST_F(TestBase, Division) {
    EXPECT_EQ(2, calculator.Divide(2, 1));
}