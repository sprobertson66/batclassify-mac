/*************************************************************************

  Copyright 2011-2014 Chris Scott (fbscds@gmail.com)
  Copyright 2026 Mac Port

  This program is free software: you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation, either version 3 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with This program.  If not, see <http://www.gnu.org/licenses/>.

*************************************************************************/

#include "mainwindow.h"
#include "classifieruk.h"
#include <QApplication>
#include <QCoreApplication>
#include <QCommandLineParser>
#include <QCommandLineOption>
#include <QString>
#include <QStringList>
#include <QDir>
#include <QDirIterator>
#include <QFileInfo>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QTextStream>
#include <iostream>

const QString VERSION = "1.1.0-mac";

// Forward declarations
void showHelp();
void runInteractive(ClassifierUK& classifier);
void runStdin(ClassifierUK& classifier, bool saveSpectrograms);
void processSingleFile(ClassifierUK& classifier, const QString& filepath, bool saveSpectrograms, QTextStream* csvOutput = nullptr);
void processDirectory(ClassifierUK& classifier, const QString& dirPath, bool recursive, bool saveSpectrograms, const QString& outputFormat, const QString& outputDir);
void writeCsvHeader(QTextStream& out);
void writeCsvRow(QTextStream& out, const RecordingResults& result);

int main(int argc, char *argv[]) {

    // Check for GUI mode first (no args or --gui flag)
    bool guiMode = false;
    for (int i = 1; i < argc; i++) {
        if (QString(argv[i]) == "--gui") {
            guiMode = true;
            break;
        }
    }

    if (guiMode) {
        QApplication a(argc, argv);
        QCoreApplication::setApplicationName("BatClassify");
        QCoreApplication::setApplicationVersion(VERSION);

        MainWindow w;
        w.setWindowTitle("BatClassify");
        w.show();

        return a.exec();
    }

    // CLI mode - use QCoreApplication
    QCoreApplication a(argc, argv);
    QCoreApplication::setApplicationName("BatClassify");
    QCoreApplication::setApplicationVersion(VERSION);

    QCommandLineParser parser;
    parser.setApplicationDescription("BatClassify - Automated UK Bat Call Classifier");
    parser.addHelpOption();
    parser.addVersionOption();

    // Add options
    QCommandLineOption interactiveOption(QStringList() << "i" << "interactive",
        "Interactive mode (enter filenames one by one)");
    parser.addOption(interactiveOption);

    QCommandLineOption stdinOption("stdin",
        "Read WAV paths from standard input, one per line (UTF-8), and write\n"
        "one JSON line per file, as -f json does for a single file. For\n"
        "programs: the models load once, and each answer is flushed at once.");
    parser.addOption(stdinOption);

    QCommandLineOption guiOption("gui", "Launch GUI mode");
    parser.addOption(guiOption);

    QCommandLineOption outputDirOption(QStringList() << "o" << "output",
        "Output directory for results (default: current directory)",
        "directory", ".");
    parser.addOption(outputDirOption);

    QCommandLineOption spectrogramsOption(QStringList() << "s" << "spectrograms",
        "Save spectrogram images of extracted calls");
    parser.addOption(spectrogramsOption);

    QCommandLineOption recursiveOption(QStringList() << "r" << "recursive",
        "Process subdirectories recursively");
    parser.addOption(recursiveOption);

    QCommandLineOption formatOption(QStringList() << "f" << "format",
        "Output format: csv or json (default: csv)",
        "format", "csv");
    parser.addOption(formatOption);

    // Add positional argument for input
    parser.addPositionalArgument("input", "Input file or directory to process");

    // Parse arguments
    parser.process(a);

    const QStringList args = parser.positionalArguments();
    bool interactive = parser.isSet(interactiveOption);
    QString outputDir = parser.value(outputDirOption);
    bool saveSpectrograms = parser.isSet(spectrogramsOption);
    bool recursive = parser.isSet(recursiveOption);
    QString format = parser.value(formatOption).toLower();

    // Validate format
    if (format != "csv" && format != "json") {
        std::cerr << "Error: Invalid format '" << format.toStdString() << "'. Use 'csv' or 'json'.\n";
        return 1;
    }

    // Create classifier
    ClassifierUK classifier;

    // One process for many files, driven by another program
    if (parser.isSet(stdinOption)) {
        runStdin(classifier, saveSpectrograms);
        return 0;
    }

    // Interactive mode
    if (interactive || args.isEmpty()) {
        runInteractive(classifier);
        return 0;
    }

    // Batch mode - process input
    QString input = args.at(0);
    QFileInfo inputInfo(input);

    if (!inputInfo.exists()) {
        std::cerr << "Error: Input path does not exist: " << input.toStdString() << "\n";
        return 1;
    }

    // Create output directory if needed
    QDir outDir(outputDir);
    if (!outDir.exists()) {
        if (!outDir.mkpath(".")) {
            std::cerr << "Error: Could not create output directory: " << outputDir.toStdString() << "\n";
            return 1;
        }
    }

    if (inputInfo.isFile()) {
        // Process single file
        std::cout << "Processing file: " << input.toStdString() << "\n";

        if (format == "csv") {
            QString csvPath = outDir.filePath("Results.csv");
            QFile csvFile(csvPath);
            if (!csvFile.open(QIODevice::WriteOnly | QIODevice::Text)) {
                std::cerr << "Error: Could not create CSV file: " << csvPath.toStdString() << "\n";
                return 1;
            }
            QTextStream csvOut(&csvFile);
            writeCsvHeader(csvOut);
            processSingleFile(classifier, input, saveSpectrograms, &csvOut);
            csvFile.close();
            std::cout << "Results written to: " << csvPath.toStdString() << "\n";
        } else {
            // JSON format - output to stdout
            processSingleFile(classifier, input, saveSpectrograms, nullptr);
        }
    } else if (inputInfo.isDir()) {
        // Process directory
        std::cout << "Processing directory: " << input.toStdString() << "\n";
        if (recursive) {
            std::cout << "Recursive mode enabled\n";
        }
        processDirectory(classifier, input, recursive, saveSpectrograms, format, outputDir);
    } else {
        std::cerr << "Error: Input is neither a file nor a directory: " << input.toStdString() << "\n";
        return 1;
    }

    return 0;
}

void runInteractive(ClassifierUK& classifier) {
    std::cout << "BatClassify Interactive Mode\n";
    std::cout << "Enter WAV file paths (or 'quit' to exit)\n\n";

    std::string input;
    do {
        std::cout << "inputfile: ";
        std::cin >> input;
        if(input != "quit") {
            QString filename = QString::fromStdString(input);
            QFileInfo fileInfo(filename);
            if (!fileInfo.exists()) {
                std::cout << "{\"error\": \"File not found\"}\n";
                continue;
            }

            RecordingResults result = classifier.AutoIdFile(filename, false);
            QJsonObject results;
            for (auto i = result.results.begin(); i != result.results.end(); ++i) {
                results.insert(QString::fromStdString(i->first), QJsonValue(i->second));
            }

            std::cout << QJsonDocument(results).toJson(QJsonDocument::Compact).toStdString() << "\n";
        }
    } while(input != "quit");
}

// --stdin: a whole line is a path, so a path may hold spaces ("Tyn y Cwm"),
// which -i's `std::cin >> input` splits. Lines are UTF-8, whatever the
// system code page, so non-ASCII paths arrive intact on Windows too. Every
// answer is one line and is flushed: the program on the other end of the
// pipe waits for it before sending the next path.
void runStdin(ClassifierUK& classifier, bool saveSpectrograms) {
    std::string line;
    while (std::getline(std::cin, line)) {
        if (!line.empty() && line.back() == '\r')
            line.pop_back();    // a Windows line end, if the pipe kept it
        if (line.empty())
            continue;
        QString filepath = QString::fromUtf8(line.c_str(), int(line.size()));
        if (!QFileInfo(filepath).isFile()) {
            QJsonObject err;
            err.insert("filepath", filepath);
            err.insert("error", "File not found");
            std::cout << QJsonDocument(err).toJson(QJsonDocument::Compact).toStdString() << "\n";
        } else {
            processSingleFile(classifier, filepath, saveSpectrograms, nullptr);
        }
        std::cout << std::flush;
    }
}

void processSingleFile(ClassifierUK& classifier, const QString& filepath, bool saveSpectrograms, QTextStream* csvOutput) {
    RecordingResults result = classifier.AutoIdFile(filepath, saveSpectrograms);

    if (csvOutput) {
        // Write to CSV
        writeCsvRow(*csvOutput, result);
    } else {
        // Output JSON to stdout
        QJsonObject json;
        json.insert("filename", result.filename.c_str());
        json.insert("filepath", result.filepath.c_str());
        json.insert("date", result.date.c_str());
        json.insert("time", result.time.c_str());

        QJsonObject species;
        for (auto i = result.results.begin(); i != result.results.end(); ++i) {
            species.insert(QString::fromStdString(i->first), i->second);
        }
        json.insert("species", species);

        std::cout << QJsonDocument(json).toJson(QJsonDocument::Compact).toStdString() << "\n";
    }
}

void processDirectory(ClassifierUK& classifier, const QString& dirPath, bool recursive, bool saveSpectrograms, const QString& outputFormat, const QString& outputDir) {
    QDir dir(dirPath);
    QStringList filters;
    filters << "*.wav" << "*.WAV";

    QDir::Filters dirFilters = QDir::Files;
    QDirIterator::IteratorFlags iterFlags = QDirIterator::NoIteratorFlags;
    if (recursive) {
        iterFlags = QDirIterator::Subdirectories;
    }

    // Collect all WAV files
    QStringList wavFiles;
    QDirIterator it(dirPath, filters, QDir::Files, iterFlags);
    while (it.hasNext()) {
        wavFiles << it.next();
    }

    if (wavFiles.isEmpty()) {
        std::cout << "No WAV files found in directory.\n";
        return;
    }

    std::cout << "Found " << wavFiles.size() << " WAV file(s)\n";

    if (outputFormat == "csv") {
        // Create CSV output
        QDir outDir(outputDir);
        QString csvPath = outDir.filePath("Results.csv");
        QFile csvFile(csvPath);
        if (!csvFile.open(QIODevice::WriteOnly | QIODevice::Text)) {
            std::cerr << "Error: Could not create CSV file: " << csvPath.toStdString() << "\n";
            return;
        }
        QTextStream csvOut(&csvFile);
        writeCsvHeader(csvOut);

        int count = 0;
        for (const QString& filepath : wavFiles) {
            count++;
            std::cout << "Processing [" << count << "/" << wavFiles.size() << "]: "
                      << QFileInfo(filepath).fileName().toStdString() << "\r" << std::flush;
            processSingleFile(classifier, filepath, saveSpectrograms, &csvOut);
        }
        std::cout << "\n";

        csvFile.close();
        std::cout << "Results written to: " << csvPath.toStdString() << "\n";
    } else {
        // JSON output - array of results
        std::cout << "[\n";
        int count = 0;
        for (const QString& filepath : wavFiles) {
            count++;
            if (count > 1) std::cout << ",\n";
            processSingleFile(classifier, filepath, saveSpectrograms, nullptr);
        }
        std::cout << "\n]\n";
    }
}

void writeCsvHeader(QTextStream& out) {
    out << "Filename,Filepath,Date,Time,Bbar,Malc,Mbec,MbraMmys,Mdau,Mnat,NSL,Paur,Ppip,Ppyg,Rfer,Rhip\n";
}

void writeCsvRow(QTextStream& out, const RecordingResults& result) {
    out << QString::fromStdString(result.filename) << ","
        << QString::fromStdString(result.filepath) << ","
        << QString::fromStdString(result.date) << ","
        << QString::fromStdString(result.time);

    // Species in order
    QStringList species;
    species << "Bbar" << "Malc" << "Mbec" << "MbraMmys" << "Mdau" << "Mnat"
            << "NSL" << "Paur" << "Ppip" << "Ppyg" << "Rfer" << "Rhip";

    for (const QString& sp : species) {
        auto it = result.results.find(sp.toStdString());
        if (it != result.results.end()) {
            out << "," << it->second;
        } else {
            out << ",0.0";
        }
    }
    out << "\n";
}
