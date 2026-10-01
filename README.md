# BatClassify for macOS

<img src="https://img.shields.io/badge/platform-macOS-blue" alt="Platform: macOS"/> <img src="https://img.shields.io/badge/architecture-ARM64-green" alt="Architecture: ARM64"/> <img src="https://img.shields.io/badge/version-1.0.0--mac-orange" alt="Version"/> <img src="https://img.shields.io/badge/license-GPL--3.0-blue" alt="License: GPL-3.0"/>

**Automated UK Bat Call Classifier for macOS** - A native macOS port of Chris Scott's BatClassify with enhanced command-line interface.

BatClassify automates the extraction and classification of echolocation calls for UK bat species from time-expansion and direct-sampling detector recordings using machine learning.

## ✨ Features

- 🦇 **12 UK Bat Species/Groups** - Trained on Pettersson D240X and D500X recordings
- 🖥️ **Native macOS Application** - GUI and CLI modes
- ⚡ **Batch Processing** - Process entire directories with recursive search
- 📊 **Multiple Output Formats** - CSV and JSON
- 🎨 **Spectrogram Export** - Save PNG images of detected calls
- 🔄 **Interactive Mode** - Real-time analysis with JSON output
- 📁 **Flexible Model Loading** - Automatic search in multiple locations
- 🏗️ **ARM64 Native** - Optimized for Apple Silicon (M1/M2/M3)

## 📋 Table of Contents

- [Installation](#installation)
- [Quick Start](#quick-start)
- [Usage](#usage)
- [Classified Species](#classified-species)
- [Output Formats](#output-formats)
- [Methods](#methods)
- [Performance](#performance)
- [Building from Source](#building-from-source)
- [Troubleshooting](#troubleshooting)
- [Credits](#credits)
- [License](#license)

## 🚀 Installation

### Prerequisites

- **macOS 14.0+** (Sonoma or later)
- **Apple Silicon (M1/M2/M3)** or Intel Mac
- **Homebrew** (for dependencies)

### Option 1: Use Pre-built Binary

1. Clone or download this repository:
   ```bash
   cd /Users/steven/STM32CubeIDE/workspace/BatClassify_Mac/
   ```

2. The executable is ready to use:
   ```bash
   ./BatClassify.app/Contents/MacOS/BatClassify --help
   ```

3. (Optional) Create a convenient alias:
   ```bash
   # Add to ~/.zshrc or ~/.bash_profile
   alias batclassify="/Users/steven/STM32CubeIDE/workspace/BatClassify_Mac/BatClassify.app/Contents/MacOS/BatClassify"

   # Or use the wrapper script
   ./batclassify.sh --help
   ```

### Option 2: Build from Source

See [BUILD.md](BUILD.md) for detailed compilation instructions.

## ⚡ Quick Start

### GUI Mode

Double-click `BatClassify.app` or:
```bash
./BatClassify.app/Contents/MacOS/BatClassify --gui
```

### Analyze a Single File

```bash
./batclassify.sh recording.wav
# Creates Results.csv
```

### Batch Process a Directory

```bash
./batclassify.sh /path/to/recordings/
# Analyzes all WAV files, creates Results.csv
```

### Recursive Processing with Spectrograms

```bash
./batclassify.sh -r -s -o ./results /Volumes/BATS/Recordings/
```

### Interactive Mode

```bash
./batclassify.sh -i
# Enter filenames one by one, outputs JSON
```

## 📖 Usage

### Command-Line Options

```
Usage: BatClassify [options] input

Options:
  -h, --help                Displays help
  -v, --version             Displays version information
  -i, --interactive         Interactive mode (enter filenames one by one)
  --gui                     Launch GUI mode
  -o, --output <directory>  Output directory (default: current directory)
  -s, --spectrograms        Save spectrogram images of extracted calls
  -r, --recursive           Process subdirectories recursively
  -f, --format <format>     Output format: csv or json (default: csv)

Arguments:
  input                     Input file or directory to process
```

### Examples

#### Single File Analysis

**CSV output (default):**
```bash
./batclassify.sh recording001.wav
# Creates: ./Results.csv
```

**JSON output:**
```bash
./batclassify.sh -f json recording001.wav
```

**With spectrograms:**
```bash
./batclassify.sh -s -o ./analysis recording001.wav
# Creates: ./analysis/Results.csv and spectrogram PNGs
```

#### Batch Directory Processing

**Basic batch:**
```bash
./batclassify.sh /path/to/recordings/
```

**Recursive with custom output:**
```bash
./batclassify.sh -r -o /path/to/output /path/to/recordings/
```

**Full featured batch:**
```bash
./batclassify.sh \
  --recursive \
  --spectrograms \
  --output ./analysis_results \
  --format csv \
  /Volumes/BATS/Recordings/Wales/
```

This will:
- Search all subdirectories for WAV files
- Save spectrogram images for each call
- Write results to `./analysis_results/Results.csv`

#### Interactive Mode

```bash
./batclassify.sh -i
```

Output:
```
BatClassify Interactive Mode
Enter WAV file paths (or 'quit' to exit)

inputfile: recording001.wav
{"Bbar":0.95,"Ppip":0.34,"Mdau":0.12}
inputfile: recording002.wav
{"NSL":0.87,"Ppip":0.23}
inputfile: quit
```

#### JSON Output to File

```bash
./batclassify.sh -f json -r /path/to/recordings > results.json
```

## 🦇 Classified Species

BatClassify identifies 12 UK bat species and species groups:

| Code | Species | Common Name |
|------|---------|-------------|
| **Bbar** | *Barbastella barbastellus* | Barbastelle |
| **Malc** | *Myotis alcathoe* | Alcathoe bat |
| **Mbec** | *Myotis bechsteinii* | Bechstein's bat |
| **MbraMmys** | *Myotis brandtii/mystacinus* | Brandt's/Whiskered bat |
| **Mdau** | *Myotis daubentonii* | Daubenton's bat |
| **Mnat** | *Myotis nattereri* | Natterer's bat |
| **NSL** | *Nyctalus/Eptesicus* group | Noctule/Leisler's/Serotine |
| **Paur** | *Plecotus auritus* | Brown long-eared bat |
| **Ppip** | *Pipistrellus pipistrellus* | Common pipistrelle |
| **Ppyg** | *Pipistrellus pygmaeus* | Soprano pipistrelle |
| **Rfer** | *Rhinolophus ferrumequinum* | Greater horseshoe bat |
| **Rhip** | *Rhinolophus hipposideros* | Lesser horseshoe bat |

### Classification Performance

Precision-Recall metrics (from original paper):

| Species | Precision | Recall | Samples |
|:-------:|:---------:|:------:|:-------:|
| Bbar | 0.9955 | 0.9095 | 243 |
| Malc | 0.8300 | 0.8700 | 23 |
| Mbec | 1.0000 | 0.6250 | 16 |
| MbraMmys | 0.8611 | 0.9511 | 244 |
| Mdau | 0.9944 | 0.8786 | 210 |
| Mnat | 0.9771 | 0.9624 | 133 |
| NSL | 0.9974 | 0.9872 | 391 |
| Paur | 0.9831 | 0.8788 | 198 |
| Ppip | 0.9901 | 0.9804 | 510 |
| Ppyg | 0.9644 | 0.9675 | 308 |
| Rfer | 1.0000 | 1.0000 | 79 |
| Rhip | 1.0000 | 1.0000 | 353 |

**Note:** Training data from Pettersson D240X and D500X detectors. Sample sizes for *M. alcathoe* and *M. bechsteinii* are limited.

## 📊 Output Formats

### CSV Format

`Results.csv` contains one row per recording:

```csv
Filename,Filepath,Date,Time,Bbar,Malc,Mbec,MbraMmys,Mdau,Mnat,NSL,Paur,Ppip,Ppyg,Rfer,Rhip
recording001.wav,/path/to/file,15/07/2024,22:35:12,0.95,0.0,0.0,0.05,0.12,0.0,0.0,0.0,0.34,0.02,0.0,0.0
recording002.wav,/path/to/file,15/07/2024,22:36:45,0.0,0.0,0.0,0.0,0.02,0.0,0.87,0.0,0.23,0.0,0.0,0.0
```

**Values:** Confidence scores from 0.0 (not detected) to 1.0 (high confidence)

### JSON Format

Single file:
```json
{
  "filename": "recording001.wav",
  "filepath": "/path/to/file",
  "date": "15/07/2024",
  "time": "22:35:12",
  "species": {
    "Bbar": 0.95,
    "Ppip": 0.34,
    "Mdau": 0.12,
    "MbraMmys": 0.05,
    "Ppyg": 0.02
  }
}
```

Directory (array of results):
```json
[
  {"filename": "recording001.wav", "species": {...}},
  {"filename": "recording002.wav", "species": {...}}
]
```

## 🔬 Methods

BatClassify uses a sophisticated machine learning pipeline:

1. **Audio Loading** - [libsndfile](http://www.mega-nerd.com/libsndfile/) reads WAV files
2. **Resampling** - Internally normalized to 500 kHz using [libsamplerate](http://www.mega-nerd.com/SRC/)
3. **Spectrogram Generation** - FFT using [FFTW](http://www.fftw.org/)
4. **Background Subtraction** - Local averaging removes noise
5. **Blob Detection** - [Connected component labelling](http://www.iis.sinica.edu.tw/papers/fchang/1362-F.pdf) identifies calls
6. **Feature Extraction** - Spectral/temporal moments and gradient histograms
7. **Classification** - [Tree-based ensemble](http://orbi.ulg.ac.be/bitstream/2268/9357/1/geurts-mlj-advance.pdf) (Random Forest)

### Technical Details

- **Internal sample rate:** 500 kHz
- **Spectrogram:** STFT with Gaussian blur
- **Features:** ~80 per call (frequency, duration, shape descriptors)
- **Classifier:** Ensemble of decision trees (Random Forest)
- **Training:** Supervised learning on labeled field recordings

## ⚡ Performance

### Processing Speed

| Task | Speed | Notes |
|------|-------|-------|
| Single file | 0.5-2 sec | Depends on duration and call count |
| 100 files | 1-3 min | Typical night's survey |
| 1000 files | 10-30 min | Large batch |

**Hardware:** Apple M1/M2/M3 (ARM64)

### Supported File Formats

- ✅ **WAV** (PCM)
- ✅ **Time-expansion** (10x slowed)
- ✅ **Direct-sampling** (real-time)
- ✅ Sample rates: Any (resampled to 500 kHz)
- ✅ Tested detectors: Pettersson D240X, D500X

### Memory Usage

- **Typical:** 50-100 MB per file
- **Peak:** 200 MB for long recordings
- **Models:** ~7 MB (loaded once)

## 🔧 Building from Source

See [BUILD.md](BUILD.md) for complete instructions.

**Quick build:**
```bash
# Install dependencies
brew install qt libsndfile libsamplerate fftw

# Build
qmake BatClassify.pro
make -j4

# Run
./BatClassify.app/Contents/MacOS/BatClassify --help
```

## 🐛 Troubleshooting

### "Could not find models directory"

**Cause:** Classification models not found.

**Solution:** Ensure `models/` directory exists in one of these locations:
- `./models/` (same directory as executable)
- `./models/` (current working directory)
- `~/models/` (home directory)

```bash
# Check models
ls -l models/
# Should show: Bbar.forest, Myotis.forest, NSL.forest, etc.
```

### "File not supported"

**Cause:** Invalid or unsupported audio file.

**Solution:**
- Ensure file is WAV format (not MP3, FLAC, etc.)
- Check file integrity: `soxi filename.wav`
- Verify file permissions: `ls -l filename.wav`

### No Species Detected (All Zeros)

**Possible causes:**
- Recording contains no bat calls
- Calls are from non-UK species
- Poor audio quality (clipping, noise)
- Incorrect time-expansion factor

**Solutions:**
- Listen to recording in Audacity/similar
- Check for ultrasonic content (>16 kHz)
- Verify detector settings
- Try with known good reference recording

### GUI Won't Launch

**Cause:** Qt framework issues.

**Solution:**
```bash
# Check Qt installation
brew list qt

# Reinstall if needed
brew reinstall qt

# Try explicit GUI mode
./BatClassify.app/Contents/MacOS/BatClassify --gui
```

### Slow Processing

**Causes:**
- Large files or many calls per file
- Spectrogram export enabled
- Slow disk I/O

**Solutions:**
- Disable spectrograms: Remove `-s` flag
- Use SSD storage
- Process in parallel batches
- Consider upgrading to Apple Silicon Mac

## 📚 Additional Documentation

- **[USAGE.md](USAGE.md)** - Comprehensive usage guide with examples
- **[BUILD.md](BUILD.md)** - Build instructions and dependencies
- **[CHANGELOG.md](CHANGELOG.md)** - Version history and changes

## 🤝 Credits

### Original Authors

- **Chris Scott** (fbscds@gmail.com) - Original BatClassify
- **Altringham Lab, University of Leeds** - Research and development

### Funding

- **BCT** - Bat Conservation Trust
- **DEFRA** - Department for Environment, Food & Rural Affairs
- **PTES** - People's Trust for Endangered Species

### Mac Port

- **2026 Port** - macOS ARM64 native version with enhanced CLI

### Dependencies

- [Qt](https://www.qt.io/) - Cross-platform GUI framework
- [libsndfile](http://www.mega-nerd.com/libsndfile/) - Audio file I/O
- [libsamplerate](http://www.mega-nerd.com/SRC/) - Audio resampling
- [FFTW](http://www.fftw.org/) - Fast Fourier Transform

## 📄 License

BatClassify is licensed under the **GNU General Public License v3.0**.

```
Copyright (C) 2011-2014 Chris Scott
Copyright (C) 2026 Mac Port Contributors

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.
```

See [LICENSE](gpl-3.0.txt) for full text.

## 🔗 Links

- **Original BatClassify:** https://bitbucket.org/chrisscott/batclassify
- **RPi Port:** https://github.com/FloMee/BatClassify_RPi
- **Bat Conservation Trust:** https://www.bats.org.uk/
- **University of Leeds:** https://biologicalsciences.leeds.ac.uk/

## 📮 Contact

For questions about the macOS port, create an issue in this repository.

For questions about the original BatClassify or scientific methodology, contact:
- **Chris Scott:** fbscds@gmail.com

---

**Version:** 1.0.0-mac | **Platform:** macOS 14.0+ (ARM64/x86_64) | **Updated:** August 2026
