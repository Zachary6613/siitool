# project file for siitool

CC = gcc
LD = gcc

INSTALL = install

WARNINGS = -Wall -Wextra
OPTIMIZATION = -O2
DEBUG ?= 0

CFLAGS = -g $(WARNINGS) $(OPTIMIZATION) -std=gnu99 -DDEBUG=$(DEBUG)
LDFLAGS = -g  $(WARNINGS)

PLATTFORM = $(shell uname -s)

ifeq (Linux, $(PLATTFORM))
  INSTFLAGS = -D -b
else
ifeq (Darwin, $(PLATTFORM))
  INSTFLAGS = -b
else
  INSTFLAGS =
endif
endif

# directories
SRC_DIR = src
INC_DIR = include
BUILD_DIR = build

# bundled libxml static library
CFLAGS += -I$(INC_DIR)

H2MFLAGS = --help-option "-h" --version-option "-v" --no-discard-stderr --no-info

TARGET = siitool
SRCS = $(wildcard $(SRC_DIR)/*.c)
OBJECTS = $(patsubst $(SRC_DIR)/%.c, $(BUILD_DIR)/%.o, $(SRCS))

DESTDIR = /usr/local/bin
ifeq (Darwin, $(PLATTFORM))
MANPATH = /usr/local/share/man/man1
else
MANPATH = $(DESTDIR)/../man/man1
endif

SOURCEDIR = `pwd`
VERSION = $(shell git describe --always)

CFLAGS += -DVERSION=\"$(VERSION)\"

# Detect cross-compilation for Windows
ifdef CROSS_WIN
  CC = $(CROSS_WIN)-gcc
  LD = $(CROSS_WIN)-gcc
  TARGET = siitool.exe
  LDFLAGS += $(BUILD_DIR)/libxml2.lib -lws2_32
  CFLAGS += -D_WIN32
else
  LDFLAGS += $(BUILD_DIR)/libxml2.a -lm
endif

$(BUILD_DIR)/%.o: $(SRC_DIR)/%.c | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c -o $@ $<

all: $(BUILD_DIR)/libxml2.a $(TARGET)

man: $(TARGET).1

# copy the correct static library based on platform
$(BUILD_DIR)/libxml2.a: $(INC_DIR)/libxml/libxml2.a
	cp $< $@

$(BUILD_DIR)/libxml2.lib: $(INC_DIR)/libxml/libxml2.lib
	cp $< $@

$(TARGET): $(OBJECTS)
	$(LD) -o $@ $^ $(LDFLAGS)

$(BUILD_DIR):
	mkdir -p $@

$(TARGET).1: $(TARGET) misc/mansections.txt
	help2man -o $@ $(H2MFLAGS) -i misc/mansections.txt ./${TARGET}

.PHONY: clean cleanall install install-man install-prg uninstall lint tarball help

help:
	@echo "Available make targets:"
	@echo "  all        builds binary"
	@echo "  man        builds man page"
	@echo "  install    installs this software at $(DESTDIR)"
	@echo "  uninstall  removes installed software from $(DESTDIR)"
	@echo "  clean      clean all objects"
	@echo "  cleanall   clean all objects, also prebuild ones"
	@echo "  lint       static code analyzing (works best with clang v3.4+)"
	@echo "  tarball    packages a software release tar.gz file."

install: install-man install-prg

install-prg:
	strip $(TARGET)
	$(INSTALL) $(INSTFLAGS) $(TARGET) $(DESTDIR)

install-man:
	$(INSTALL) $(INSTFLAGS) $(TARGET).1 $(MANPATH)/$(TARGET).1
ifeq (Linux, $(PLATTFORM))
	@mandb -f $(MANPATH)/$(TARGET).1
endif

uninstall:
	rm -f $(DESTDIR)/$(TARGET)
	rm -f $(MANPATH)/$(TARGET).1

clean:
	rm -f $(TARGET) $(OBJECTS) $(BUILD_DIR)/libxml2.a $(BUILD_DIR)/libxml2.lib

cleanall: clean
	rm -f $(TARGET).1

lint:
	clang --analyze -I$(INC_DIR) $(SRC_DIR)/main.c $(SRC_DIR)/sii.c $(SRC_DIR)/esi.c $(SRC_DIR)/esifile.c

tarball:
	git archive --format=tar --prefix="$(TARGET)-$(VERSION)/" HEAD | gzip > $(TARGET)-$(VERSION).tar.gz
