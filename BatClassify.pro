#-------------------------------------------------
#
# Project created by QtCreator 2014-07-04T14:09:30
#
#-------------------------------------------------

QT       += core gui

greaterThan(QT_MAJOR_VERSION, 4): QT += widgets

TARGET = BatClassify
TEMPLATE = app

# Windows: built in MSYS2 UCRT64 (build-windows.sh), where libsndfile,
# libsamplerate and fftw are on the toolchain's own paths - hence the bare
# -l flags below, and no include paths. A console program: Robat's pipeline
# runs it for its JSON on stdout, which a GUI-subsystem program would not
# show in a terminal.
win32: CONFIG += console

# C++17, which Qt 6 requires. Not -std=c++11 in QMAKE_CXXFLAGS: on the Mac
# Qt's own -std=gnu++1z came after it and won, but on Windows (MSYS2) ours
# came last, and Qt's headers refused to compile.
CONFIG += c++17
QMAKE_CXXFLAGS += -Wno-error=implicit-function-declaration

# AGL is gone from current macOS SDKs, so linking against it fails. It cannot
# be removed here: Qt's gui module adds it (QMAKE_LIBS_OPENGL, via
# QT.gui.uses = opengl) after this file is read, so anything set here is
# overwritten. build.sh removes it from the generated Makefile instead - build
# with that, not qmake and make directly.

SOURCES += main.cpp\
        mainwindow.cpp \
    audiodecoder.cpp \
    blob.cpp \
    blob-finder.cpp \
    decision_forest.cpp \
    decision_tree.cpp \
    fft.cpp \
    image.cpp \
    running_stat.cpp \
    STFT.cpp \
    utilities.cpp \
    classifieruk.cpp

HEADERS  += mainwindow.h \
    audiodecoder.h \
    blob.h \
    blob-finder.h \
    data_struct.h \
    decision_forest.h \
    decision_tree.h \
    fft.h \
    image.h \
    running_stat.h \
    STFT.h \
    utilities.h \
    classifieruk.h

FORMS    += mainwindow.ui

##########################   libsndfile
win32: LIBS += -lsndfile
else:macx: LIBS += -L/opt/homebrew/opt/libsndfile/lib/ -lsndfile
else:unix: {
    contains(QMAKE_HOST.arch, aarch64):{
        LIBS += /usr/lib/arm-linux-gnueabihf/libsndfile.so
    }else:{
        LIBS += /usr/lib/libsndfile.so
    }
}

macx:INCLUDEPATH += /opt/homebrew/opt/libsndfile/include

macx:DEPENDPATH += /opt/homebrew/opt/libsndfile/include

##########################   libsamplerate
win32: LIBS += -lsamplerate
else:macx: LIBS += -L/opt/homebrew/opt/libsamplerate/lib/ -lsamplerate
else:unix: {
    contains(QMAKE_HOST.arch, aarch64):{
        LIBS += /usr/lib/arm-linux-gnueabihf/libsamplerate.so
    }else{
        LIBS += /usr/lib/libsamplerate.so
    }
}

macx:INCLUDEPATH += /opt/homebrew/opt/libsamplerate/include

macx:DEPENDPATH += /opt/homebrew/opt/libsamplerate/include

##########################   FFTW
win32: LIBS += -lfftw3f
else:macx: LIBS += -L/opt/homebrew/opt/fftw/lib -lfftw3f
else:unix: {
    contains(QMAKE_HOST.arch, aarch64):{
        LIBS += /usr/lib/arm-linux-gnueabihf/libfftw3f.so
    }else{
        LIBS += /usr/lib/libfftw3f.so
    }
}

macx:INCLUDEPATH += /opt/homebrew/opt/fftw/include
macx:DEPENDPATH += /opt/homebrew/opt/fftw/include
