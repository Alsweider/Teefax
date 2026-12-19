TEMPLATE = app
CONFIG += console c++17
CONFIG -= app_bundle
CONFIG -= qt
# QT += core

LIBS += -lwinmm

VERSION = 0.31.4
# Bei geänderter VERSION muss der inkrementelle Build main.cpp neu kompilieren.
TEEFAX_VERSION_HEADER = $$OUT_PWD/teefax_version.h
TEEFAX_VERSION_CONTENT = "$$LITERAL_HASH define PRG_VERSION \"$$VERSION\""
!write_file("$$TEEFAX_VERSION_HEADER", TEEFAX_VERSION_CONTENT): error("Could not write Teefax version header")
INCLUDEPATH += "$$OUT_PWD"
HEADERS += "$$TEEFAX_VERSION_HEADER"

QMAKE_TARGET_COMPANY     = "Alsweider"
QMAKE_TARGET_PRODUCT     = "Teefax"
QMAKE_TARGET_DESCRIPTION = "Teefax CLI Timer & Utilities"
QMAKE_TARGET_COPYRIGHT   = "Copyright 2025 - 2026 Alsweider | github.com/Alsweider/Teefax"
RC_LANG                  = 1031    # Deutsch (Deutschland)
QMAKE_LFLAGS += -static-libgcc -static-libstdc++ -static
QMAKE_LFLAGS_RELEASE += -s -flto
QMAKE_CXXFLAGS_RELEASE += -flto

RC_ICONS = icon_256.ico

SOURCES += \
        main.cpp

HEADERS += \
    i18n.h \
    sound_array.h