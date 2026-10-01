#-------------------------------------------------
#
# Project created by QtCreator 2014-07-04T14:09:30
#
#-------------------------------------------------

QT       += core gui

greaterThan(QT_MAJOR_VERSION, 4): QT += widgets

TARGET = BatClassify
TEMPLATE = app

QMAKE_CXXFLAGS += -std=c++11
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
win32:CONFIG(release, debug|release): LIBS += -L$$PWD/libs/libsndfile/ -llibsndfile-1
else:win32:CONFIG(debug, debug|release): LIBS += -L$$PWD/libs/libsndfile/ -llibsndfile-1
else:macx: LIBS += -L/opt/homebrew/opt/libsndfile/lib/ -lsndfile
else:unix: {
    contains(QMAKE_HOST.arch, aarch64):{
        LIBS += /usr/lib/arm-linux-gnueabihf/libsndfile.so
    }else:{
        LIBS += /usr/lib/libsndfile.so
    }
}

win32:INCLUDEPATH += $$PWD/libs/libsndfile
macx:INCLUDEPATH += /opt/homebrew/opt/libsndfile/include

win32:DEPENDPATH += $$PWD/libs/libsndfile
macx:DEPENDPATH += /opt/homebrew/opt/libsndfile/include

##########################   libsamplerate
win32:CONFIG(release, debug|release): LIBS += -L$$PWD/libs/libsamplerate/ -llibsamplerate
else:win32:CONFIG(debug, debug|release): LIBS += -L$$PWD/libs/libsamplerate/ -llibsamplerate
else:macx: LIBS += -L/opt/homebrew/opt/libsamplerate/lib/ -lsamplerate
else:unix: {
    contains(QMAKE_HOST.arch, aarch64):{
        LIBS += /usr/lib/arm-linux-gnueabihf/libsamplerate.so
    }else{
        LIBS += /usr/lib/libsamplerate.so
    }
}

win32:INCLUDEPATH += $$PWD/libs/libsamplerate
macx:INCLUDEPATH += /opt/homebrew/opt/libsamplerate/include

win32:DEPENDPATH += $$PWD/libs/libsamplerate
macx:DEPENDPATH += /opt/homebrew/opt/libsamplerate/include

##########################   FFTW
win32:CONFIG(release, debug|release): LIBS += -L$$PWD/libs/fftw/ -llibfftw3f-3
else:win32:CONFIG(debug, debug|release): LIBS += -L$$PWD/libs/fftw/ -llibfftw3f-3
else:macx: LIBS += -L/opt/homebrew/opt/fftw/lib -lfftw3f
else:unix: {
    contains(QMAKE_HOST.arch, aarch64):{
        LIBS += /usr/lib/arm-linux-gnueabihf/libfftw3f.so
    }else{
        LIBS += /usr/lib/libfftw3f.so
    }
}

win32:INCLUDEPATH += $$PWD/libs/fftw
macx:INCLUDEPATH += /opt/homebrew/opt/fftw/include
win32:DEPENDPATH += $$PWD/libs/fftw
macx:DEPENDPATH += /opt/homebrew/opt/fftw/include
