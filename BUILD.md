# Building BatClassify for macOS

This document describes how to build BatClassify from source on macOS.

## System Requirements

### Supported Platforms

- **macOS 14.0+** (Sonoma or later recommended)
- **Architecture:** Apple Silicon (ARM64) or Intel x86_64
- **Xcode Command Line Tools** (required for compiler)

### Dependencies

| Library | Version | Purpose |
|---------|---------|---------|
| **Qt** | 6.x | GUI framework and core utilities |
| **libsndfile** | 1.2.x | Audio file I/O (WAV format) |
| **libsamplerate** | 0.2.x | High-quality audio resampling |
| **fftw** | 3.3.x | Fast Fourier Transform library |

## Quick Start

```bash
# Install dependencies via Homebrew
brew install qt libsndfile libsamplerate fftw

# Clone this repository - not upstream BatClassify_RPi, which has no
# command-line interface and reads its models from /home/pi
git clone https://github.com/sprobertson66/batclassify-mac.git
cd batclassify-mac

# Configure and build
./build.sh
```

**Build with `./build.sh`, not `qmake` and `make` directly.** qmake's Makefile
links against the AGL framework, which current macOS SDKs no longer ship, and
the link fails with `framework 'AGL' not found`. Qt adds AGL too late for
`BatClassify.pro` to remove it, so `build.sh` strips it from the generated
Makefile between the two steps. The `qmake` commands further down this
document for debug, Intel and universal builds need the same step:

```bash
sed -i '' 's/ -framework AGL//g' Makefile
```

## Detailed Build Instructions

### Step 1: Install Xcode Command Line Tools

```bash
xcode-select --install
```

Verify installation:
```bash
clang --version
# Should show: Apple clang version 15.0 or later
```

### Step 2: Install Homebrew (if not already installed)

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### Step 3: Install Dependencies

```bash
# Install all dependencies at once
brew install qt libsndfile libsamplerate fftw

# Verify installations
brew list --versions qt libsndfile libsamplerate fftw
```

**Expected output:**
```
qt 6.8.2_1
libsndfile 1.2.2_1
libsamplerate 0.2.2
fftw 3.3.11
```

### Step 4: Get Source Code

```bash
git clone https://github.com/sprobertson66/batclassify-mac.git
cd batclassify-mac
```

### Step 5: Build

```bash
./build.sh
```

This runs `qmake`, removes AGL from the Makefile, runs `make` on every core,
and finishes by printing the version.

**Build time:** ~30-60 seconds on Apple Silicon

**Expected output:**
```
...
/Library/Developer/CommandLineTools/usr/bin/clang++ -stdlib=libc++ ...
ld: warning: building for macOS-14.0, but linking with dylib...
```

**Note:** Linker warnings about macOS version are normal and can be ignored.

### Step 6: Verify Build

```bash
# Check executable exists
ls -lh BatClassify.app/Contents/MacOS/BatClassify

# Test version
./BatClassify.app/Contents/MacOS/BatClassify --version

# Test help
./BatClassify.app/Contents/MacOS/BatClassify --help
```

## Build Configuration

### Project File Structure

```
BatClassify.pro          # Qt project file (qmake)
├── SOURCES             # C++ source files
├── HEADERS             # Header files
├── FORMS               # UI files (mainwindow.ui)
└── LIBS                # Library linking configuration
```

### Customizing the Build

#### Debug Build

```bash
# Clean previous build
make clean

# Configure for debug
qmake CONFIG+=debug BatClassify.pro

# Build with debug symbols
make -j4
```

#### Release Build (default)

```bash
qmake CONFIG+=release BatClassify.pro
make -j4
```

#### Verbose Build

```bash
make VERBOSE=1
```

### Compiler Flags

Current flags (defined in `BatClassify.pro`):
- `-std=c++11` - C++11 standard
- `-Wno-error=implicit-function-declaration` - Suppress Qt6/ARM warnings
- `-O2` - Optimization level 2

### Library Paths

The `.pro` file automatically detects Homebrew library locations:

```qmake
macx: LIBS += -L/opt/homebrew/opt/libsndfile/lib/ -lsndfile
macx: LIBS += -L/opt/homebrew/opt/libsamplerate/lib/ -lsamplerate
macx: LIBS += -L/opt/homebrew/opt/fftw/lib -lfftw3f
```

**Intel Macs:** If on Intel, libraries may be in `/usr/local/opt/` instead of `/opt/homebrew/opt/`. Update paths in `BatClassify.pro` accordingly.

## Troubleshooting

### Build Errors

#### "qmake: command not found"

**Cause:** Qt not in PATH

**Solution:**
```bash
# Check Qt installation
brew list qt

# Add Qt to PATH
export PATH="/opt/homebrew/opt/qt/bin:$PATH"

# Make permanent (add to ~/.zshrc or ~/.bash_profile)
echo 'export PATH="/opt/homebrew/opt/qt/bin:$PATH"' >> ~/.zshrc
```

#### "fatal error: 'sndfile.h' file not found"

**Cause:** libsndfile not installed or not found

**Solution:**
```bash
# Install/reinstall
brew install libsndfile

# Verify
brew --prefix libsndfile
# Should output: /opt/homebrew/opt/libsndfile
```

#### "ld: framework 'AGL' not found"

**Cause:** Deprecated OpenGL framework

**Solution:** This has been fixed in the Mac port. If you encounter this:
```bash
# Remove AGL from Makefile
sed -i '' 's/-framework AGL //g' Makefile

# Rebuild
make
```

#### "undefined reference to `__yield`"

**Cause:** Qt6 ARM64 intrinsics issue

**Solution:** Already fixed with `-Wno-error=implicit-function-declaration`. If still occurs:
```bash
# Clean and rebuild
make clean
qmake BatClassify.pro
make -j4
```

### Runtime Errors

#### "dyld: Library not loaded"

**Cause:** Qt or other libraries not found at runtime

**Solution:**
```bash
# Check library paths
otool -L BatClassify.app/Contents/MacOS/BatClassify

# Set library path (temporary)
export DYLD_LIBRARY_PATH="/opt/homebrew/lib:$DYLD_LIBRARY_PATH"

# Or rebuild with correct rpaths (already configured in .pro)
```

#### Models not found

**Cause:** `models/` directory not in search path

**Solution:**
```bash
# Copy models to executable directory
cp -r models/ BatClassify.app/Contents/MacOS/

# Or to home directory
cp -r models/ ~/
```

### Clean Build

If you encounter persistent issues:

```bash
# Clean all generated files
make distclean

# Remove build artifacts
rm -rf *.o moc_* ui_* BatClassify.app

# Reconfigure from scratch
qmake BatClassify.pro
make -j4
```

## Cross-Compilation

### Building for Intel from ARM Mac

```bash
# Install Intel Homebrew
arch -x86_64 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install dependencies for Intel
arch -x86_64 /usr/local/bin/brew install qt libsndfile libsamplerate fftw

# Configure for x86_64
qmake -spec macx-clang CONFIG+=x86_64 BatClassify.pro

# Build
make -j4
```

### Universal Binary (ARM64 + x86_64)

```bash
# Configure for universal build
qmake CONFIG+="arm64 x86_64" BatClassify.pro

# Build
make -j4

# Verify
file BatClassify.app/Contents/MacOS/BatClassify
# Should show: Mach-O universal binary with 2 architectures
```

## Installation

### System-Wide Installation

```bash
# Copy to Applications
sudo cp -r BatClassify.app /Applications/

# Create command-line symlink
sudo ln -s /Applications/BatClassify.app/Contents/MacOS/BatClassify /usr/local/bin/batclassify

# Test
batclassify --version
```

### User Installation

```bash
# Copy to user Applications
cp -r BatClassify.app ~/Applications/

# Add to PATH
echo 'export PATH="$HOME/Applications/BatClassify.app/Contents/MacOS:$PATH"' >> ~/.zshrc
```

## Distribution

### Creating a .app Bundle

The build already creates a macOS application bundle (`BatClassify.app`). To prepare for distribution:

```bash
# Copy models into bundle
cp -r models/ BatClassify.app/Contents/Resources/

# Copy dependencies (optional, for standalone distribution)
macdeployqt BatClassify.app

# Create DMG (requires create-dmg)
brew install create-dmg
create-dmg BatClassify.app
```

### Code Signing (for distribution)

```bash
# Sign the application
codesign --force --deep --sign "Developer ID Application: Your Name" BatClassify.app

# Verify signature
codesign --verify --deep --strict --verbose=2 BatClassify.app
```

## Development

### IDE Setup

#### Qt Creator

1. Open `BatClassify.pro` in Qt Creator
2. Configure kit for macOS
3. Build → Run

#### Visual Studio Code

```bash
# Install C++ extensions
code --install-extension ms-vscode.cpptools
code --install-extension ms-vscode.cmake-tools

# Open project
code .
```

#### Xcode

```bash
# Generate Xcode project
qmake -spec macx-xcode BatClassify.pro

# Open in Xcode
open BatClassify.xcodeproj
```

### Debugging

```bash
# Build debug version
qmake CONFIG+=debug BatClassify.pro
make -j4

# Debug with lldb
lldb ./BatClassify.app/Contents/MacOS/BatClassify
(lldb) run --help
```

## Continuous Integration

Example GitHub Actions workflow:

```yaml
name: Build macOS

on: [push, pull_request]

jobs:
  build:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v3

      - name: Install dependencies
        run: brew install qt libsndfile libsamplerate fftw

      - name: Build
        run: |
          qmake BatClassify.pro
          make -j4

      - name: Test
        run: ./BatClassify.app/Contents/MacOS/BatClassify --version
```

## Performance Optimization

### Compiler Optimizations

```bash
# Aggressive optimization
qmake QMAKE_CXXFLAGS+="-O3 -march=native" BatClassify.pro
make -j4
```

### Link-Time Optimization

```bash
# Enable LTO
qmake QMAKE_CXXFLAGS+="-flto" QMAKE_LFLAGS+="-flto" BatClassify.pro
make -j4
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for development guidelines.

## Support

For build issues:
1. Check this document first
2. Search existing issues on GitHub
3. Create new issue with:
   - macOS version (`sw_vers`)
   - Xcode version (`xcode-select --version`)
   - Homebrew versions (`brew list --versions qt libsndfile libsamplerate fftw`)
   - Full error output

## References

- **Qt Documentation:** https://doc.qt.io/
- **qmake Manual:** https://doc.qt.io/qt-6/qmake-manual.html
- **Homebrew:** https://brew.sh/
- **Apple Developer:** https://developer.apple.com/

---

**Last Updated:** August 2026
