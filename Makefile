.ONESHELL:
.DEFAULT_GOAL=info
.TRAP_CTRLC=trap 'echo "Makefile Interrupted by Ctrl+C signal!"; exit 0' INT

.PREFDIR=$(CURDIR)
.OUT=$(.PREFDIR)/rel
.MAIN=$(.PREFDIR)/main.cpp
.BUILD=$(.PREFDIR)/build
.APP=$(.BUILD)/app
.TEST=$(.BUILD)/testing

include $(.PREFDIR)/utils/config.mk 	   # include versioning info
include $(.PREFDIR)/utils/requirements.mk  # include apt-get install package names

# cmake specifics
CMAKE=$(shell which cmake)
CMAKE_VERSION=$(shell cmake --version)
CMAKE_CMD=$(CMAKE) -S $(.PREFDIR) -B $(.BUILD) \
	-DCMAKE_PREF_VER=$(CMAKE_PREF_VER) \
	-DCMAKE_PREF_DIR=$(.PREFDIR) \
	-DCMAKE_CSTANDARD_VER=$(CMAKE_CSTANDARD_VER) \
	-DCMAKE_CXXSTANDARD_VER=$(CMAKE_CXXSTANDARD_VER) \
	-DCMAKE_CXXSTANDARD_REQUIRED=$(CMAKE_CXXSTANDARD_REQUIRED) \
	-DCMAKE_ASAN_ENABLED=$(CMAKE_ASAN_ENABLED) \
	-DCMAKE_UBSAN_ENABLED=$(CMAKE_UBSAN_ENABLED) \
	-DCMAKE_TSAN_ENABLED=$(CMAKE_TSAN_ENABLED) \
	-DCMAKE_CPP_SYS_DEPS=$(CMAKE_CPP_SYS_DEPS) \
	-DCMAKE_CPP_BOOST_DEPS=$(CMAKE_CPP_BOOST_DEPS) \
	-DCMAKE_CPP_LINK_LIBS=$(CMAKE_CPP_LINK_LIBS)

# tooling availability and versions
CC=$(shell which gcc)
CC_VERSION=$(shell gcc --version | grep gcc)

CTEST=$(shell which ctest)
CTEST_VERSION=$(shell ctest --version | grep ctest)
CTESTFLAGS=--output-on-failure --force-new-ctest-process

GPP=$(shell which g++)
GPP_VERSION=$(shell g++ --version | grep g++)
BOOST_VERSION=$(shell dpkg-query -W 'libboost*' | grep ubuntu)
GTEST_VERSION=$(shell dpkg-query -W 'libgtest*')

GDB=$(shell which gdb)
GDB_VERSION=$(shell gdb --version | grep gdb)
GDBFLAGS=-iex "add-auto-load-safe-path $(.PREFDIR)/"

VG=$(shell which valgrind)
VG_VERSION=$(shell valgrind --version | grep valgrind)
VGFLAGS=--leak-check=full -s

clean:
	@rm -rf $(.BUILD)

install:
	@sudo -n apt-get install $(.DEFAULT_PACKAGES)
	@$(MAKE) info

dbg: clean
	@$(.TRAP_CTRLC)
	@$(CMAKE_CMD) -DCMAKE_BUILD_TYPE=Debug -DCMAKE_APPMAIN=$(.MAIN) $(CMAKE_FLAGS)
	@$(MAKE) _build
	@$(MAKE) _tests

dbg_opt: clean
	@$(.TRAP_CTRLC)
	@$(CMAKE_CMD) -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_APPMAIN=$(.MAIN) $(CMAKE_FLAGS)
	@$(MAKE) _build
	@$(MAKE) _tests

memcheck:
	@$(.TRAP_CTRLC)
	@$(VG) $(VGFLAGS) $(.BUILD)/$(target)

check_nonrel:
	@$(.TRAP_CTRLC)
	@$(GDB) $(GDBFLAGS) --args $(.APP)

tests:
	@$(.TRAP_CTRLC)
	@$(.TEST)

info:
	@echo "No default option provided for Make!"
	@echo "GCC version:      ""$(CC_VERSION)"
	@echo "G++ version:      ""$(GPP_VERSION)"
	@echo "Boost version:    ""$(BOOST_VERSION)"
	@echo "CMake version:    ""$(CMAKE_VERSION)"
	@echo "GDB version:      ""$(GDB_VERSION)"
	@echo "Valgrind version: ""$(VG_VERSION)"
	@echo "CTest version:    ""$(CTEST_VERSION)"
	@echo "GTest version:    ""$(GTEST_VERSION)"

rel: clean
	@$(.TRAP_CTRLC)
	@$(CMAKE_CMD) -DCMAKE_BUILD_TYPE=Release -DCMAKE_APPMAIN=$(.MAIN) $(CMAKE_FLAGS)
	@$(MAKE) _build

distrib_rel:
	@rm -rf $(.TEST)
	@strip  $(.APP)
	@mv     $(.APP) $(.OUT)
	@rm -rf $(.BUILD)
	@file   $(.OUT)

time_rel:
	@$(.TRAP_CTRLC)
	@/bin/time -v $(.OUT)

# internal
_tests:
	@$(CTEST) --test-dir $(.BUILD) $(CTESTFLAGS)

_build:
	@$(CMAKE) --build $(.BUILD)