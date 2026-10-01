# BatClassify Mac - Quick Reference Card

One-page quick reference for BatClassify macOS.

## Installation

```bash
# Set up alias (add to ~/.zshrc)
alias batclassify="./BatClassify.app/Contents/MacOS/BatClassify"

# Or use wrapper script
./batclassify.sh --help
```

## Command Syntax

```
batclassify [OPTIONS] <input>
```

## Common Options

| Option | Short | Description |
|--------|-------|-------------|
| `--help` | `-h` | Show help |
| `--version` | `-v` | Show version |
| `--interactive` | `-i` | Interactive mode |
| `--gui` | | Launch GUI |
| `--output <dir>` | `-o` | Output directory |
| `--spectrograms` | `-s` | Save spectrogram PNGs |
| `--recursive` | `-r` | Process subdirectories |
| `--format <fmt>` | `-f` | Output format (csv/json) |

## Quick Examples

### Single File
```bash
batclassify recording.wav
```

### Directory (CSV)
```bash
batclassify -o ./results /path/to/recordings/
```

### Recursive + Spectrograms
```bash
batclassify -r -s -o ./results /Volumes/BATS/
```

### JSON Output
```bash
batclassify -f json recording.wav
```

### Interactive
```bash
batclassify -i
# Enter filenames, type 'quit' to exit
```

## Output Files

| File | Description |
|------|-------------|
| `Results.csv` | Species confidence scores (0.0-1.0) |
| `*.png` | Call spectrograms (if `-s` used) |

## CSV Columns

```
Filename, Filepath, Date, Time,
Bbar, Malc, Mbec, MbraMmys, Mdau, Mnat,
NSL, Paur, Ppip, Ppyg, Rfer, Rhip
```

## Species Codes

| Code | Species |
|------|---------|
| **Bbar** | Barbastelle |
| **Malc** | Alcathoe bat |
| **Mbec** | Bechstein's bat |
| **MbraMmys** | Brandt's/Whiskered |
| **Mdau** | Daubenton's bat |
| **Mnat** | Natterer's bat |
| **NSL** | Noctule/Leisler's/Serotine |
| **Paur** | Brown long-eared |
| **Ppip** | Common pipistrelle |
| **Ppyg** | Soprano pipistrelle |
| **Rfer** | Greater horseshoe |
| **Rhip** | Lesser horseshoe |

## Typical Workflows

### Survey Analysis
```bash
# Process survey, create CSV report
batclassify -r -o ./survey_results /Volumes/BATS/Survey_2026/

# Open results in Excel/Numbers
open ./survey_results/Results.csv
```

### Quality Control
```bash
# Save spectrograms for manual review
batclassify -r -s -o ./qc_results /path/to/recordings/
```

### Batch JSON
```bash
# Export to JSON for custom processing
batclassify -r -f json /path/to/recordings/ > results.json
```

## Troubleshooting

### Models not found
```bash
# Check models directory exists
ls -l models/

# Copy to home directory if needed
cp -r models/ ~/
```

### GUI won't launch
```bash
# Use explicit --gui flag
batclassify --gui
```

### Slow processing
```bash
# Disable spectrograms
batclassify -r /path/to/recordings/  # Without -s
```

## Performance

- **Single file:** ~0.5-2 sec
- **100 files:** ~1-3 min
- **1000 files:** ~10-30 min

## File Support

- ✅ WAV format
- ✅ Time-expansion (10x)
- ✅ Direct-sampling
- ✅ Any sample rate (resampled to 500 kHz)

## Documentation

- **README.md** - Overview and features
- **USAGE.md** - Detailed usage guide
- **BUILD.md** - Compilation instructions
- **CHANGELOG.md** - Version history

## Support

**Version:** 1.0.0-mac
**Platform:** macOS 14.0+ (ARM64/Intel)

---

*Print this page for quick reference during fieldwork*
