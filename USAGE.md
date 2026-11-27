# BatClassify Mac - Comprehensive Usage Guide

Complete guide to using BatClassify for macOS - Automated UK Bat Call Classifier.

---

## Table of Contents

1. [Installation](#installation)
2. [Quick Start](#quick-start)
3. [Command-Line Reference](#command-line-reference)
4. [Usage Modes](#usage-modes)
5. [Examples](#examples)
6. [Output Formats](#output-formats)
7. [Models and Species](#models-and-species)
8. [Integration Workflows](#integration-workflows)
9. [Troubleshooting](#troubleshooting)
10. [FAQ](#faq)

---

## Installation

The executable is located at:
```bash
./BatClassify.app/Contents/MacOS/BatClassify
```

For convenience, you can create an alias or symlink:
```bash
# Create alias (add to ~/.zshrc or ~/.bash_profile)
alias batclassify="$HOME/workspace/batclassify-mac/batclassify.sh"

# Or create symlink
sudo ln -s "$(pwd)/BatClassify.app/Contents/MacOS/BatClassify" /usr/local/bin/batclassify
```

## Models Directory

Classification models must be in one of these locations:
- `./models/` (relative to executable)
- `models/` beside `BatClassify.app` - the checkout's, so `batclassify.sh`
  finds them from any directory
- `./models/` (current working directory)
- `~/models/` (user home directory)
- `/home/pi/models/` (original RPi path)

The included models classify 12 UK bat species/groups:
- Bbar (Barbastella barbastellus)
- Malc (Myotis alcathoe)
- Mbec (Myotis bechsteinii)
- MbraMmys (Myotis brandtii/Myotis mystacinus)
- Mdau (Myotis daubentonii)
- Mnat (Myotis nattereri)
- NSL (Nyctalus/Eptesicus group)
- Paur (Plecotus auritus)
- Ppip (Pipistrellus pipistrellus)
- Ppyg (Pipistrellus pygmaeus)
- Rfer (Rhinolophus ferrumequinum)
- Rhip (Rhinolophus hipposideros)

## Usage Modes

### 1. GUI Mode

Launch the graphical user interface:
```bash
./BatClassify.app/Contents/MacOS/BatClassify --gui
```

Or simply double-click `BatClassify.app` in Finder.

### 2. Interactive Mode

Enter file paths one at a time with JSON output:
```bash
./BatClassify.app/Contents/MacOS/BatClassify -i
```

Or just run without arguments:
```bash
./BatClassify.app/Contents/MacOS/BatClassify
```

**Example:**
```
BatClassify Interactive Mode
Enter WAV file paths (or 'quit' to exit)

inputfile: recording001.wav
{"Bbar":0.95,"Ppip":0.12,"Mdau":0.03,...}
inputfile: quit
```

### 3. Single File Analysis

Analyze a single WAV file:

**CSV output:**
```bash
./BatClassify.app/Contents/MacOS/BatClassify recording001.wav
# Creates Results.csv in current directory
```

**JSON output:**
```bash
./BatClassify.app/Contents/MacOS/BatClassify -f json recording001.wav
```

**With spectrograms:**
```bash
./BatClassify.app/Contents/MacOS/BatClassify -s recording001.wav
```

**Custom output directory:**
```bash
./BatClassify.app/Contents/MacOS/BatClassify -o /path/to/output recording001.wav
```

### 4. Batch Directory Processing

Analyze all WAV files in a directory:

**Basic usage:**
```bash
./BatClassify.app/Contents/MacOS/BatClassify /path/to/wav/directory/
# Creates Results.csv with all files
```

**Recursive processing:**
```bash
./BatClassify.app/Contents/MacOS/BatClassify -r /path/to/recordings/
# Processes all subdirectories
```

**With spectrograms:**
```bash
./BatClassify.app/Contents/MacOS/BatClassify -s -r /path/to/recordings/
```

**JSON output:**
```bash
./BatClassify.app/Contents/MacOS/BatClassify -f json /path/to/recordings/ > results.json
```

**Full example:**
```bash
./BatClassify.app/Contents/MacOS/BatClassify \
  -r \
  -s \
  -o ./analysis_results \
  -f csv \
  /Volumes/BATS/Recordings/Wales/
```

This will:
- Process all WAV files recursively (`-r`)
- Save spectrogram images (`-s`)
- Output to `./analysis_results/` directory (`-o`)
- Create CSV format results (`-f csv`)

## Command-Line Options

| Option | Short | Description |
|--------|-------|-------------|
| `--help` | `-h` | Display help message |
| `--version` | `-v` | Display version information |
| `--interactive` | `-i` | Interactive mode (enter files one by one) |
| `--stdin` | | For programs: one WAV path per line (UTF-8, spaces allowed) on standard input, one JSON line per file back, flushed. The models load once. |
| `--gui` | | Launch GUI mode |
| `--output <dir>` | `-o` | Output directory (default: current directory) |
| `--spectrograms` | `-s` | Save spectrogram images of calls |
| `--recursive` | `-r` | Process subdirectories recursively |
| `--format <fmt>` | `-f` | Output format: `csv` or `json` (default: csv) |

## Output Formats

### CSV Format

`Results.csv` contains one row per recording:
```csv
Filename,Filepath,Date,Time,Bbar,Malc,Mbec,MbraMmys,Mdau,Mnat,NSL,Paur,Ppip,Ppyg,Rfer,Rhip
recording001.wav,/path/to/file,15/07/2024,22:35:12,0.95,0.0,0.0,0.05,0.12,0.0,0.0,0.0,0.34,0.02,0.0,0.0
```

Values are confidence scores (0.0 to 1.0) for each species/group.

### JSON Format

Single file output:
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

Directory output (array):
```json
[
  {"filename": "recording001.wav", ...},
  {"filename": "recording002.wav", ...}
]
```

## Supported File Formats

- Time-expansion recordings (10x slowed down)
- Direct-sampling recordings (real-time)
- WAV format (tested with Pettersson D240X and D500X)
- Sample rate: Internally resampled to 500 kHz

## Performance

Processing speed depends on:
- File length (typically ~0.5-2 seconds per recording)
- Number of calls detected
- Spectrogram generation (if enabled)

**Example:** Processing 1000 recordings takes approximately 10-30 minutes.

## Troubleshooting

### "Could not find models directory"

Ensure the `models/` directory containing the `.forest` files is in one of these locations:
- Same directory as executable
- Beside `BatClassify.app` (the checkout's `models/`)
- Current working directory
- Home directory (`~/models/`)

Check with:
```bash
ls -l models/
```

Should show:
```
Bbar.forest
Myotis.forest
NSL.forest
Paur.forest
Pipistrellus.forest
Rhinolophus.forest
```

### "File not supported"

BatClassify requires WAV files. Ensure your recordings are:
- In WAV format (not MP3, FLAC, etc.)
- Valid audio files (check with `soxi filename.wav`)
- Accessible (check file permissions)

### No species detected

Low or zero confidence scores may indicate:
- Recording contains no bat calls
- Calls are from non-UK species
- Poor quality recording (noise, clipping)
- Time-expansion factor not recognized

## Integration Workflows

### Workflow 1: BatClassify Only

Simple analysis pipeline for UK bat surveys:

```bash
# Process survey directory
./batclassify.sh -r -s -o ./results /Volumes/BATS/Survey_2026/

# Review Results.csv
open ./results/Results.csv

# Filter high-confidence detections (>0.8)
awk -F',' '$5>0.8 || $6>0.8 || $13>0.8' ./results/Results.csv > high_confidence.csv
```

### Workflow 2: BatClassify + BatDetect2 Comparison

For comparison with deep learning methods, you can use BatDetect2 alongside BatClassify:

```bash
# Process with BatClassify
batclassify -o ./batclassify_results /path/to/recordings/

# Process with BatDetect2
python -m batdetect2 /path/to/recordings/ --out_dir ./batdetect2_results

# Compare results
python compare_classifiers.py \
  ./batclassify_results/Results.csv \
  ./batdetect2_results/results.json
```

## References

- Original BatClassify: https://bitbucket.org/chrisscott/batclassify
- Chris Scott (Leeds University)
- Methods paper: Connected component labelling + tree-based ensemble classification

## License

GNU General Public License v3.0

See LICENSE file for details.

## Version

**BatClassify 1.0.0-mac** - macOS ARM64 port (August 2026)
