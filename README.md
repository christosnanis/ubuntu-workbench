Adapted from: **github.com/SkillPanel/devskiller-sample-cmake-calculator**

> - Assumes installed Ubuntu with GNU MAKE.
> - Debug builds for testing include debugging symbols for debugging with gdb and google test integrations for running the tests.
> - Release builds for app don't include symbols and are optimized.
> - Google Test fixtures are defined by TEST_F or TEST in test/ .
> - For releases, a main C++ file is used as an example.

#### Install the requirements of this skeleton project
```bash
sudo make install
```
#### If you see versions for all tools and there's no error, you're good to go!

Tested for Ubuntu 26.04.1 LTS (resolute) with:

> - **gcc / g++**: 15.2.0-16ubuntu1
> - **CMake**:     4.2.3
> - **GDB**:       17.1-2ubuntu1
> - **Valgrind**:  3.26.0
> - **CTest**:     4.2.3
> - **GTest**:     1.17.0-1build1
> - **boost**:     1.90.0-6ubuntu1

### To build your C++ project from scratch:
```bash
# simple debug build + testing
make dbg

# debug build (optimized) + testing
make dbg_opt

# release build (optimized) + testing
# (yields 'rel' executable on root dir of project)
make rel
```

### Diagnostics tool integrations for builds
```bash
# run GoogleTest test fixtures
make tests

# find memory leaks with valgrind
make memcheck target=testing
make memcheck target=app

# troubleshoot runtime bugs for debug builds with gdb
make check_nonrel
```

You can also enable the following variables in **utils/config.mk** for builds:
```
CMAKE_ASAN_ENABLED=ON
CMAKE_UBSAN_ENABLED=ON
CMAKE_TSAN_ENABLED=OFF
```
- The exact settings above enable both **ASan** + **UBSan** in the debug build to check for memory errors and undefined behavior.
- The default settings disable all ASAN, UBSAN, TSAN.
- You can alternatively enable **TSan** for reasons of thread safety and data races.

### To distribute app release
```bash
make distrib_rel
```

### Make a timed run for release
```bash
make time_rel
```

### Extras
1. Added a .vscode/settings.json for editor styling
2. Added a .clang-format file for auto-formatting
	- Install clang and/or clang-format via system package manager.
	- Install a VSCode implementation (e.g. xaver clang-format extension from ms store) and add the following lines in settings.json just below the first "editor.*" clauses:
	```bash
	"[c]": {
  		"editor.defaultFormatter": "xaver.clang-format",
        	"editor.formatOnSave": true
  	       },
  	"[cpp]": {
		"editor.defaultFormatter": "xaver.clang-format",
        	"editor.formatOnSave": true
		},
	```
