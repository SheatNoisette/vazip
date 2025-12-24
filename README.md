# vazip

vazip (V Atto Zip) is a barebones set of `zip` and `unzip` utilities written
in VLang.

> This program exists for the sole purpose of making a minimal OS distribution
> whose userland is composed exclusively of VLang programs. It is deliberately
> feature-incomplete: any missing convenience is intentional. See this as
> a friendly nudge toward a cleaner, better reimplementation. Bugs may be fixed
> and some basic features may (not) be added.

Please note that this solution is using `compress.szip` integrated in V Lang
stdlib and is not a from-scratch implementation of the zip format. It's just a
frontend.

## Building

Ensure you have [V installed](https://vlang.io/) on your system.

```bash
$ make all
```

This will build both `vazip` and `vaunzip` binaries.

Alternatively, build individually:
```bash
# builds vazip binary
$ make vazip
# builds vaunzip binary
$ make vaunzip
```

## Usage

### vazip - Create ZIP archives

```bash
$ vazip [options] archive.zip file1 [file2 ...]
```

Examples:
```bash
# Zip multiple files
$ vazip archive.zip file1.txt file2.txt

# Zip a directory recursively
$ vazip -r archive.zip myfolder/

# Zip with maximum compression
$ vazip -c 9 archive.zip file.txt
```

### vaunzip - Extract ZIP archives

```bash
$ vaunzip [options] archive.zip
```

**Examples:**
```bash
# Extract to current directory
$ vaunzip archive.zip

# Extract to specific directory
$ vaunzip -d /tmp/extracted archive.zip

# List archive contents without extracting
$ vaunzip -l archive.zip
```

### Options

#### vazip
- `-r, --recursive`: Recurse into directories
- `-c, --compression`: Compression level: 0 (no compression) to 9 (uber compression), or names: `no_compression`, `best_speed`, `best_compression`, `uber_compression`, `default_level`, `default_compression`

The names comes from the `compress.szip` library and are left as is.

#### vaunzip
- `-d, --directory`: Extract to specified directory (default: current directory)
- `-l, --list`: List archive contents instead of extracting

## License

MIT License, see `LICENSE` for more details.
