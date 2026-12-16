include Makefile-config
MAKEFLAGS += -rR --no-print-directory

buildir := build
subdirs := src

.PHONY: all $(subdirs)
all: $(subdirs)

$(subdirs): | $(build)
	$(Q)$(MAKE) -f Makefile-cbuild subdir=$@ buildir=$(buildir)

$(build):
	@mkdir -p $@

export-compile-commands:
	$@
