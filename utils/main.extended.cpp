# include <iostream>
# include <vector>
# include <list>
# include <numeric>

# include <boost/algorithm/string.hpp>
# include <boost/range/iterator_range.hpp>

# include <boost/thread/locks.hpp>
# include <boost/thread/lock_types.hpp>

// for scoped locking
# include <boost/thread/mutex.hpp>
# include <boost/thread/lock_guard.hpp>

// for reader-writer locking
# include <boost/thread/shared_mutex.hpp>

// for atomic ops
# include <boost/atomic.hpp>

// other goodies
# include <boost/thread/shared_lock_guard.hpp>
# include <boost/thread/recursive_mutex.hpp>
# include <boost/thread/condition_variable.hpp>
// for timing tasks with chrono
# include <boost/thread/executors/scheduler.hpp>
// threadpool
# include <boost/thread/executors/basic_thread_pool.hpp>

// Boost.Scope is a collection of RAII utilities like:
//boost::scope::scope_exit
// execute cleanup code when leaving scope
// # include <boost/scope/scope_exit.hpp>
//boost::scope::scope_success
// execute only on successful scope exit.
// # include <boost/scope/scope_success.hpp>
//boost::scope::scope_fail
// execute when an exception escapes.
// # include <boost/scope/scope_success.hpp>

# include "src/Calculator.h"
# include "utils/signal_main.h"

/*
# include <boost/filesystem.hpp>
# include <boost/asio.hpp>
# include <boost/beast.hpp>
# include <boost/core/noncopyable.hpp>
# include <boost/system/error_code.hpp>
# include <boost/io/ios_state.hpp>
# include <boost/lambda/lambda.hpp>

namespace asio  = boost::asio;
namespace beast = boost::beast;
namespace http  = beast::http;
*/

boost::mutex mutex;
boost::shared_mutex shmutex;
boost::atomic<int> counter{0};

void increment() {
    counter.fetch_add(1, boost::memory_order_relaxed);
    return;
}

// scoped locks are auto-unlocked on leaving the scope
void read() {
    // Multiple readers allowed
    boost::shared_lock<boost::shared_mutex> lock(shmutex);

    std::cout << "Reading\n";

    return;
}

void write() {
    // Exclusive access
    boost::unique_lock<boost::shared_mutex> lock(shmutex);

    std::cout << "Writing\n";

    return;
}

void critical() {
    // Exclusive access to critical section
    boost::lock_guard<boost::mutex> lock(mutex);

    std::cout << "Critical section\n";
    // code 
    read();

    increment();

    // code 
    write();

    return;
}

void operation() {
    auto cleanup = boost::scope::scope_exit([] {
        std::cout << "Cleanup executed\n";
    });
    // Do work
}

int main(int argc, char* argv[]) {
    main_register_signal_handler(std::ref(signal_handler_main));
    std::cout << "Hello from main!" << std::endl;
    Calculator calculator;
    std::cout << "Answer is: " << calculator.Subtract(44, 2) << std::endl;
    /////////////////////////////////////////////////////////////////////////////
    /*
    // Asio test
    asio::io_context ioc;
    asio::ip::tcp::endpoint endpoint(
        asio::ip::make_address("127.0.0.1"), 8080
    );

    std::cout << "Asio endpoint: " << endpoint << '\n';

    // Beast test
    http::request<http::string_body> req{
        http::verb::get, "/", 11
    };

    req.set(http::field::host, "localhost");
    req.body() = "Hello Boost!";
    req.prepare_payload();

    std::cout << "Beast HTTP method: " << req.method_string() << '\n';
    std::cout << "Beast HTTP target: " << req.target()        << '\n';
    std::cout << "Beast HTTP body: "   << req.body()          << '\n';

    boost::filesystem::path p("/tmp/test.txt");
    std::cout << "Filename: " << p.filename()                 << '\n';
    std::cout << "Exists: "   << boost::filesystem::exists(p) << '\n';
    */
    /////////////////////////////////////////////////////////////////////////////
    std::string text = "  Hello Boost World!  ";

    boost::trim(text);
    boost::to_upper(text);

    std::cout << text << '\n';

    std::cout << "Contains BOOST: "
              << boost::contains(text, "BOOST") << '\n';
    /////////////////////////////////////////////////////////////////////////////
    std::vector<int> values{10, 20, 30, 40, 50};

    auto range = boost::make_iterator_range(
        values.begin() + 1,
        values.begin() + 4
    );

    for (int value : range)
        std::cout << value << ' ';

    std::cout << '\n';

    critical();

    return 0;
}