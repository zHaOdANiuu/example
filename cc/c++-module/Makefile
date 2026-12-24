include Makefile-config
MAKEFLAGS += -rR --no-print-directory

buildir := build
subdirs := src

.PHONY: all
all: $(subdirs)

$(subdirs): $(buildir)
	$(Q)$(MAKE) -f Makefile-cbuild subdir=$@ buildir=$(buildir)

$(buildir):
	@mkdir -p $@
