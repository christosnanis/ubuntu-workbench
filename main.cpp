# include <iostream>
# include <stdexcept>
# include <sstream>

# include <boost/exception/diagnostic_information.hpp>
# include <boost/throw_exception.hpp>
# include <boost/range/iterator_range.hpp>
// # include <boost/algorithm/string.hpp>

# include <boost/chrono.hpp>
// # include <boost/filesystem.hpp>
// # include <boost/beast.hpp>
// # include <boost/asio.hpp>

# include "src/Calculator.h"
# include "utils/ctrl_csignal.h"

int main(int argc, char* argv[]) {
    try {
        // register ctrl+C signal handler for main
        ctrl_csignal_register(std::ref(ctrl_csignal_handler));

        // test implemented class
        Calculator calculator;
        std::cout << "Calculator answer is: " << calculator.Subtract(44, 2) << std::endl;

        // user input loop until Ctrl + C
        int input {};
        while (!(gotctrl_csignal())) {
            if (std::cin >> input) {
                std::cout << input * 3 << std::endl;
            }
        };

        // test boost integration
        std::vector<int> values{10, 20, 30, 40, 50, 60};
        std::cout << "Values: ";
        for (int value : boost::make_iterator_range(values.begin(), values.end())) {
            std::cout << value << '~';
        }
        std::cout << std::endl;

        // test boost + system integration at exception paths
        BOOST_THROW_EXCEPTION(std::runtime_error("Interrupted!"));
    } catch (const std::exception& e) {
        std::cerr << boost::diagnostic_information(e) << std::endl;
        return -1;
    } catch (...) {
        std::cerr << "Unknown exception!" << std::endl;
        return -1;
    }

    return 0;
}