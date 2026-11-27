# Changelog

All notable changes to the macOS port of BatClassify are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0-mac] - 2026-11-27

### Added
- `--stdin`: read WAV paths from standard input, one per line, and answer
  each with a JSON line (the same object `-f json` prints for one file, or
  `{"filepath", "error"}`), flushed at once. For a program classifying many
  files: the models load once instead of once per run, which was two thirds
  of each file's time on a Mac (0.27 s a file against 0.09 s). A whole line is
  a path, so paths with spaces work, unlike `-i`; lines are UTF-8 on every
  system. Robat's pipeline uses it from BatClassify 1.1.

### Fixed
- `batclassify.sh` run from outside the checkout found no models and printed
  all-zero scores without failing. `models/` beside `BatClassify.app` is now
  searched, after the executable's own directory, so it is found from
  anywhere without changing directory.

## [1.0.0-mac] - 2026-08-04

### Added - macOS Native Port

#### Platform Support
- ✅ Native macOS ARM64 (Apple Silicon M1/M2/M3) support
- ✅ macOS Intel x86_64 compatibility
- ✅ Built against macOS 14.0+ SDK
- ✅ Homebrew dependency management

#### Command-Line Interface (NEW)
- **Argument Parsing** - Qt-based command-line parser
- **Help System** - `--help` / `-h` displays usage information
- **Version Display** - `--version` / `-v` shows version
- **Interactive Mode** - `--interactive` / `-i` for one-by-one file processing
- **Batch Processing** - Directory analysis with progress reporting
- **Recursive Search** - `--recursive` / `-r` processes subdirectories
- **Output Control** - `--output` / `-o` specifies output directory
- **Format Selection** - `--format` / `-f` chooses CSV or JSON
- **Spectrogram Export** - `--spectrograms` / `-s` saves PNG images
- **GUI Launch** - `--gui` flag to explicitly start GUI mode

#### Enhanced Features
- **Flexible Model Loading** - Searches multiple paths automatically:
  - Executable directory (`./models/`)
  - Current working directory (`./models/`)
  - User home directory (`~/models/`)
  - Original RPi path (`/home/pi/models/`)
- **JSON Output Format** - Modern JSON format alongside CSV
- **Progress Indicators** - Real-time progress for batch operations
- **Error Handling** - Improved error messages and validation
- **Wrapper Script** - `batclassify.sh` convenience launcher

#### Code Improvements
- **Dynamic Path Resolution** - No hardcoded paths
- **Qt6 Compatibility** - Updated for Qt 6.x framework
- **ARM64 Warnings Fixed** - Suppressed Qt6/ARM intrinsics warnings
- **AGL Framework Removed** - Deprecated OpenGL framework eliminated
- **QCoreApplication** - Added for CLI mode Qt functionality
- **Memory Efficiency** - Optimized buffer management

### Changed - From Original

#### Build System
- **Library Paths** - Updated to Homebrew paths (`/opt/homebrew/`)
- **Compiler Flags** - Added `-Wno-error=implicit-function-declaration`
- **Framework Linking** - Removed obsolete AGL framework
- **SDK Version** - Updated for macOS Sonoma SDK

#### Behavior
- **GUI Mode** - Now requires explicit `--gui` flag or no arguments
- **Interactive Mode** - Default when no arguments provided
- **Model Search** - Automatic multi-path search (no manual config)
- **CSV Format** - Maintained compatibility with original

#### File Organization
- **Renamed Files**:
  - `BatClassify` → `BatClassify.app` (macOS bundle)
  - Added `batclassify.sh` wrapper script
- **New Documentation**:
  - `README.md` - Comprehensive guide
  - `BUILD.md` - Build instructions
  - `USAGE.md` - Usage examples
  - `CHANGELOG.md` - This file

### Fixed - From RPi Version

#### Critical Fixes
- **Hardcoded Paths** - Removed `/home/pi/` dependencies
- **Username Dependency** - No longer requires "pi" username
- **Qt Headers** - Added missing `QDir`, `QFile`, `QDirIterator`
- **Application Object** - Fixed CLI mode Qt application instantiation
- **AGL Linker Error** - Removed deprecated framework

#### Warnings
- **Implicit Function Declaration** - Suppressed Qt6 ARM warnings
- **Sign Comparison** - Acknowledged warnings (utilities.h:56)
- **Unused Variables** - Cleaned up unused code

### Removed - From Original

#### Deprecated Features
- **Split Mode** - Not yet implemented (GUI-only in original)
- **Windows-Specific Code** - Removed Windows library paths
- **RPi-Specific Code** - Removed Linux ARM paths

### Security
- **No Known Issues** - GPL v3.0 licensed open source
- **Dependency Versions** - Using latest stable Homebrew packages

## [0.1.0-rpi] - Original RPi Version

### Base Features (Inherited)
- UK bat species classification (12 groups)
- Random Forest classifier with tree ensemble
- Spectrogram analysis and blob detection
- Time-expansion and direct-sampling support
- Qt5 GUI interface
- Simple interactive CLI mode
- CSV output format
- D240X/D500X Pettersson detector support

### Original Authors
- **Chris Scott** - Original BatClassify
- **FloMee** - Raspberry Pi port
- **University of Leeds** - Research and algorithms

---

## Future Releases

### [1.1.0] - Planned

#### Enhancements
- [ ] Progress bar for large batches
- [ ] Parallel processing option
- [ ] Custom threshold configuration
- [ ] Batch file list input
- [ ] Filter by species
- [ ] Summary statistics report

#### Documentation
- [ ] Video tutorials
- [ ] Integration guide with BatDetect2
- [ ] Comparison scripts
- [ ] Field deployment guide

### [1.2.0] - Planned

#### Advanced Features
- [ ] Split mode CLI implementation
- [ ] Call parameter extraction
- [ ] Automated quality filtering
- [ ] Multi-threaded processing
- [ ] GPU acceleration (Metal)
- [ ] Real-time monitoring mode

#### Integration
- [ ] R package interface
- [ ] Python wrapper
- [ ] Web service API
- [ ] Database export

### [2.0.0] - Future

#### Major Changes
- [ ] Deep learning integration
- [ ] Additional species models
- [ ] Multi-region support (beyond UK)
- [ ] Cloud processing option
- [ ] Mobile app companion

---

## Version Naming Convention

- **Format:** `MAJOR.MINOR.PATCH-platform`
- **Example:** `1.0.0-mac`
- **Suffix:**
  - `-mac` - macOS version
  - `-rpi` - Raspberry Pi version
  - `-win` - Windows version
  - (none) - Original version

## Links

- **Original BatClassify:** https://bitbucket.org/chrisscott/batclassify
- **RPi Port:** https://github.com/FloMee/BatClassify_RPi
- **Issues:** [GitHub Issues](https://github.com/your-repo/BatClassify_Mac/issues)

## Contributors

### macOS Port (2026)
- Port development and CLI implementation
- Build system modernization
- Documentation

### Original Authors
- **Chris Scott** - Algorithm development
- **Altringham Lab** - Research and validation

### Funding
- BCT (Bat Conservation Trust)
- DEFRA (UK Government)
- PTES (People's Trust for Endangered Species)

---

**Legend:**
- ✅ Implemented
- 🚧 In Progress
- 📋 Planned
- ❌ Removed
- 🔧 Fixed

---

*For detailed commit history, see Git log.*
