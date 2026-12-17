Adapted from: **github.com/SkillPanel/devskiller-sample-cmake-calculator**

> - Assumes installed Ubuntu.
> - Debug builds for testing include debugging symbols for debugging with gdb and google test integrations for running the tests.
> - Release builds for app don't include symbols and are optimized.
> - Google Test fixtures are defined by TEST_F or TEST in test/ .
> - For releases, a main C++ file is used as an example.

#### To install the requirements of this skeleton project, you'd need to have Ubuntu Linux with GNU MAKE
```bash
sudo make install
make
```

#### If you see versions for all tools and there's no error, you're good to go!

### To build your C++ project from scratch:
```bash
# simple debug build + testing
make dbg

# debug build (optimized) + testing
make dbg_opt

# release build (optimized) + testing
make rel
```

Tested for Ubuntu 26.04.1 LTS (resolute) with:
> - **gcc / g++**: 15.2.0-16ubuntu1
> - **CMake**:     4.2.3
> - **GDB**:       17.1-2ubuntu1
> - **Valgrind**:  3.26.0
> - **CTest**:     4.2.3
> - **GTest**:     1.17.0-1build1
> - **boost**:     1.90.0-6ubuntu1

#### Also available (via config.mk):
- (ASan + UBSan) for memory errors and undefined behavior
- (TSan) for thread safety and data races

##### Enable by toggling any of the variables below to ON:
- CMAKE_ASAN_ENABLED
- CMAKE_UBSAN_ENABLED
- CMAKE_TSAN_ENABLED

### Diagnostics
```bash
# run tests for app debug builds
# (applies to all build types)
make testing

# you can run gdb for debug builds
make check_nonrel

# you can also run valgrind to find memory leaks
# (applies to all build types)
make check_mem
```

### Distribute
```bash
# this removes the test build and saves the app file in root proj dir
make distrib_rel
```
