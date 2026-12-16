.ONESHELL:
.DEFAULT_GOAL=info

include config.mk 		# include versioning info
include requirements.mk # include apt-get install package names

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
GDBFLAGS=-iex "add-auto-load-safe-path $(CMAKE_PREF_DIR)/"

VG=$(shell which valgrind)
VG_VERSION=$(shell valgrind --version | grep valgrind)
VGFLAGS=--leak-check=full -s

CMAKE=$(shell which cmake)
CMAKE_VERSION=$(shell cmake --version)
CMAKE_PREF_DIR=$(CURDIR)

CMAKE_CMD=$(CMAKE) -S . -B ./build \
	-DCMAKE_PREF_VER=$(CMAKE_PREF_VER) \
	-DCMAKE_PREF_DIR=$(CMAKE_PREF_DIR) \
	-DCMAKE_CSTANDARD_VER=$(CMAKE_CSTANDARD_VER) \
	-DCMAKE_CXXSTANDARD_VER=$(CMAKE_CXXSTANDARD_VER) \
	-DCMAKE_CXXSTANDARD_REQUIRED=$(CMAKE_CXXSTANDARD_REQUIRED) \
	-DCMAKE_ASAN_ENABLED=$(CMAKE_ASAN_ENABLED) \
	-DCMAKE_UBSAN_ENABLED=$(CMAKE_UBSAN_ENABLED) \
	-DCMAKE_TSAN_ENABLED=$(CMAKE_TSAN_ENABLED) \
	-DCMAKE_CPP_SYS_DEPS=$(CMAKE_CPP_SYS_DEPS) \
	-DCMAKE_CPP_BOOST_DEPS=$(CMAKE_CPP_BOOST_DEPS) \
	-DCMAKE_CPP_LINK_LIBS=$(CMAKE_CPP_LINK_LIBS)

CMAKE_APPMAIN=main.cpp
CMAKE_OUT=rel

clean:
	@rm -rf ./build

install:
	@sudo -n apt-get install $(.DEFAULT_PACKAGES)
	@$(MAKE) _info

dbg: clean
	@$(CMAKE_CMD) -DCMAKE_BUILD_TYPE=Debug \
				  -DCMAKE_APPMAIN=./$(CMAKE_APPMAIN) \
				  $(CMAKE_FLAGS)
	@$(MAKE) _build
	@$(MAKE) _tests

dbg_opt: clean
	@$(CMAKE_CMD) -DCMAKE_BUILD_TYPE=RelWithDebInfo \
				  -DCMAKE_APPMAIN=./$(CMAKE_APPMAIN) \
				  $(CMAKE_FLAGS)
	@$(MAKE) _build
	@$(MAKE) _tests

check_mem:
	@$(VG) $(VGFLAGS) ./build/app

check_nonrel:
	@$(GDB) $(GDBFLAGS) --args ./build/app

testing:
	@./build/testing

info:
	@echo "No default option provided for Make!"
	@echo "GCC version: ""$(CC_VERSION)"
	@echo "G++ version: ""$(GPP_VERSION)"
	@echo "Boost version: ""$(BOOST_VERSION)"
	@echo "CMake version: ""$(CMAKE_VERSION)"
	@echo "GDB version: ""$(GDB_VERSION)"
	@echo "Valgrind version: ""$(VG_VERSION)"
	@echo "CTest version: ""$(CTEST_VERSION)"
	@echo "GTest version: ""$(GTEST_VERSION)"

rel: clean
	@$(CMAKE_CMD) -DCMAKE_BUILD_TYPE=Release \
				  -DCMAKE_APPMAIN=./$(CMAKE_APPMAIN) \
				  $(CMAKE_FLAGS)
	@$(MAKE) _build

distrib_rel:
	@rm -rf ./build/testing
	@strip  ./build/app
	@mv     ./build/app $(CMAKE_PREF_DIR)/$(CMAKE_OUT)
	@rm -rf ./build
	@file   $(CMAKE_PREF_DIR)/$(CMAKE_OUT)
	@ls -la .

# internal
_tests:
	@$(CTEST) --test-dir ./build $(CTESTFLAGS)

# internal
_build:
	@$(CMAKE) --build ./build