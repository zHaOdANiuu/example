# ==============================
# Project Config
# ==============================
platform      ?= x64
configuration ?= Debug
project-dir   := $(CURDIR)
out-dir       := $(project-dir)/build/$(platform)/$(configuration)

# ==============================
# Complie Config
# ==============================
make-export-compile-commands ?= false

inc-dirs :=
lib-dirs :=
lib-deps :=
lib-rt   :=

# ==============================
# Complie init
# ==============================
CC  ?= clang
CXX ?= clang++
LD  ?= lld

LIBS    := $(if $(lib-dirs),$(addprefix -L$(project-dir)/,$(lib-dirs)))
LIBS    += $(if $(lib-deps),$(addprefix -l,$(lib-deps)))
INCLUDE := $(if $(inc-dirs),$(addprefix -I$(project-dir)/,$(inc-dirs)))

CXXFLAGS := -std=c++23

ifeq ($(platform),x64)
CXXFLAGS += -m64
else ifeq ($(platform),x86)
CXXFLAGS += -m32
else ifeq ($(platform),arm64)
CXXFLAGS += -march=armv8-a
endif

ifeq ($(configuration),Debug)
CXXFLAGS += -D_DEBUG -O0 -g1
else
CXXFLAGS += -O2
endif

CXXFLAGS += -Wall -Wextra -Wpedantic -Werror -ftemplate-backtrace-limit=1 -fno-rtti
CXXFLAGS += $(INCLUDE) $(IMPORT)
LDFLAGS  := -fuse-ld=$(LD)

define c-compile-obj
$(CC) $(CFLAGS) -c -o $@ $<
endef

define cxx-include-dir
$(shell $(CXX) -E -Wp,-v -x c++ - < /dev/null 2>&1 | awk '/\#include/{flag=1;next} flag{gsub(/\r/,"");print;exit}')
endef

define cxx-std-mod-path
$(cxx-include-dir)/bits/std.cc
endef

define cxx-compile-obj
$(CXX) $(CXXFLAGS) -c -o $@ $<
endef

define cxx-compile-stdbmi
$(CXX) $(CXXFLAGS) \
       -Wno-reserved-module-identifier \
       -x c++-module --precompile -o $@\
       $(cxx-std-mod-path)
endef

define cxx-compile-bmi
$(CXX) $(CXXFLAGS) -x c++-module --precompile -o $@ $<
endef

# ==============================
# Target Config
# ==============================
target-dir    ?= dist
target-name   ?= a
target-ext    ?=
target        ?= $(project-dir)/$(target-dir)/$(target-name)$(target-ext)

target-sources-obj        :=
target-sources-cxx-module :=
