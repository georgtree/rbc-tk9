# RBC - Refactored BLT Components for Tcl/Tk 9

![RBC preview](docs/images/preview.png)

[![Tests: Linux, Windows UCRT64 and MSVC](https://img.shields.io/github/actions/workflow/status/georgtree/rbc-tk9/tests.yml?branch=main&label=Tests%3A%20Linux%2C%20Windows%20UCRT64%20and%20MSVC)](https://github.com/georgtree/rbc-tk9/actions/workflows/tests.yml)

RBC extends Tcl/Tk 9 with scientific plots, interactive graph controls, real and complex vectors, spline interpolation,
and window and image utilities. Graphs update automatically when their attached vectors change. All types of plots and
graphical elements support SVG, PostScript and PDF export. All three exporters work without Cairo.

This repository maintains and extends RBC for Tcl/Tk 9.0. The current package version is **0.8.5**.

- [Source code](https://github.com/georgtree/rbc-tk9)
- [Documentation](https://georgtree.github.io/rbc-tk9/)
- [C developer manual](https://georgtree.github.io/rbc-tk9/developer/html/index.html)
- [Changes and modernization](https://georgtree.github.io/rbc-tk9/rbc-tk9-TclTk9Upgrade.html)
- [Issue tracker](https://github.com/georgtree/rbc-tk9/issues)

## Components

- **graph** - Cartesian plots with line elements, symbols, multiple axes, error bars, markers, legends, and PostScript
  output.
- **trackgraph** - Multi-track plots with shared horizontal axes and independent vertical axes, supporting line, strip,
  and bar elements, resizable tracks, local legends and grids, and independent track and data scrolling.
- **barchart** - Bar plots with normal, aligned, stacked, and overlapping presentations.
- **stripchart** - Plots using independent line segments, suitable for waveform and continuously updated data displays.
- **polar** - Complex-plane plots with polar or Smith-chart grids. Data coordinates remain Cartesian; elements can use
  real X/Y vectors or complex vectors directly.
- **graphtoolbar** - A TclOO megawidget providing graph interaction, including zooming, panning, crosshairs,
  closest-point information, legend interaction, and context controls.
- **vector** - Real and complex double-precision vectors, with numerical operations and automatic notification of
  attached graph elements.
- **spline** - Natural cubic and shape-preserving quadratic interpolation, including parametric interpolation of complex
  vectors.
- **winop** - Window operations and image-processing utilities.

Eligible dense line and strip elements support `-decimate auto`. The reduction preserves waveform extrema and reuses
cached summaries across axis changes, ranged value updates, and monotonic tail appends.

An optional Cairo backend adds antialiased plotting. Cairo-enabled builds select it by default; applications can choose
`-renderer native` for workloads where native drawing is faster. Text continues to use Tk in either mode.

RBC contains selected components derived from BLT. It is not a complete replacement for the BLT toolkit.

## Interactive examples

In this section you can see the usage of the package in a few examples from `demo` folder. There is shown dynamic
interaction between native Tk widgets and RBC `graphtoolbar` megawidget, as well as live graph update following vectors
changes:

<details>
<summary><strong>Fast Fourier Transform (fft1.tcl)</strong></summary>

![fft1_live_demo](docs/images/fft1_live_demo.gif)

</details>

<details>
<summary><strong>Douglas-Peucker simplification (simplify1.tcl)</strong></summary>

![simplify1_live_demo](docs/images/simplify1_live_demo.gif)

</details>

<details>
<summary><strong>Combined scatter and disribution plots (combined1.tcl)</strong></summary>

![combined1_live_demo](docs/images/combined1_live_demo.gif)

</details>

Detailed description and demonstration of `graphtoolbar` megawidget could be found in related
[documentation section](https://georgtree.github.io/rbc-tk9/rbc-tk9-rbc-graphtoolbar.html)

## Requirements

### Running RBC

- Tcl and Tk 9.0/9.1
- The optional toolbar prefers an installed [argparse package](https://github.com/georgtree/argparse). If none is
  available, it uses the bundled Tcl-only argparse 0.70; no separate installation is required for the graph demos.
- A graphical environment supported by the Tk installation.

The build environments described here are Linux with X11 Tk and Windows with MSYS2/UCRT64 or MSVC. Tcl/Tk 8.x
compatibility is not a target of this fork.

`package require rbc` loads Tk, the native RBC widgets and commands, and the legacy `graph.tcl` helpers,
without requiring argparse. 

The global `Rbc_ActiveLegend`, `Rbc_Crosshairs`, `Rbc_ResetCrosshairs`, `Rbc_ZoomStack`, `Rbc_ClosestPoint`,
`Rbc_PrintKey`, and `Rbc_PostScriptDialog` commands are retained for **backward compatibility**.  They are not enabled
until called on a graph. For new applications, prefer the optional toolbar below. **Using these helpers together with
`rbc::graphtoolbar` on the same graph is not recommended**, because their bindings and interaction state can
interfere. Separate widgets may use separate interaction systems.  See [Legacy graph helpers] in the graph
documentation for usage and cleanup behavior.  Load the optional toolbar explicitly, before importing RBC commands:

```tcl
package require rbc::graphtoolbar
namespace import ::rbc::*
```

This also loads the matching `rbc` package and argparse (installed, or the bundled Tcl-only fallback when missing).
Applications using `graphtoolbar` must add this require;
the command name remains `::rbc::graphtoolbar`. Requiring the toolbar repeatedly preserves existing widgets.

The bundled argparse source and MIT licence are installed alongside `graphtoolbar.tcl`.
Its origin and version are recorded in `argparse-README.txt`. Errors from an installed argparse package are
reported rather than replaced by the fallback. Plain `package require rbc` and `rbc::vector` remain independent
of argparse; the bundled copy is not advertised as a separate installed package.

For vector-only use in `tclsh`, load the Tcl-only package instead:

```tcl
package require rbc::vector
::rbc::vector create samples
samples set {1 2 3}
```

This uses the same binary without initializing Tk, requiring a display, or loading argparse. Loading
`package require rbc` afterward adds the GUI while preserving existing vectors. The binary's linked dependencies
must still be installed; building still requires the usual Tcl/Tk development files.
Direct `load` now initializes only the vector core; use `package require rbc` for the full package.
External C extensions can use `Rbc_VectorInitStubs` from the updated stub library for this Tcl-only path.

The full tests and documentation generation need a working graphical display. The vector-only test target does not.

### Building RBC

- A C compiler and linker compatible with the selected Tcl/Tk build.
- GNU Make and a Unix-style shell.
- Tcl/Tk development files, including `tclConfig.sh` and `tkConfig.sh`.
- Matching Tk private headers.
- On Linux, the X11 and Fontconfig development headers and libraries (for example, `libx11-dev` and
  `libfontconfig1-dev` on Debian/Ubuntu). PDF/SVG font discovery uses Fontconfig, independently of Cairo. Configure uses
  `pkg-config`; custom installations can set `FONTCONFIG_CFLAGS` and `FONTCONFIG_LIBS`. Windows uses GDI without an
  additional font library.
- For `--enable-cairo`, Cairo 1.12 or newer with its platform backend and development headers. Configure uses
  `pkg-config` unless both `CAIRO_CFLAGS` and `CAIRO_LIBS` are supplied.

RBC still uses a small number of private Tk interfaces. Retain the matching Tk source tree unless the development
installation provides all required private headers. The configure script uses the source location recorded in
`tkConfig.sh` when locating these headers.

Keep the corresponding Tcl source tree available as well when using the provided development targets: the Makefile sets
`TCL_LIBRARY` from the source location recorded in `tclConfig.sh`.

The repository includes a generated `configure` script. Autoconf is needed only when regenerating it after changes to
the build configuration.

## Building from source

Obtain the sources:

```sh
git clone https://github.com/georgtree/rbc-tk9.git
cd rbc-tk9
```

The examples below build in the repository root. Replace the Tcl/Tk paths with paths for your installation or build
trees.

`--with-tcl` and `--with-tk` take the **directories containing** `tclConfig.sh` and `tkConfig.sh`, not the configuration
filenames themselves.

Install `argparse` for the same Tcl interpreter before running toolbar demos, toolbar tests, benchmarks, or
generating the complete documentation. Native RBC widgets and vector-only use do not need argparse.

### Linux

For example, using Tcl/Tk build trees and a user-local installation prefix:
```sh
./configure \
    --with-tcl=/path/to/tcl9.0/unix \
    --with-tk=/path/to/tk9.0/unix \
    --prefix="$HOME/.local" \
    --enable-cairo

make -j4
make test

make install
```

The Tcl/Tk directories can instead refer to installed configuration files, provided that the required headers and source
locations remain accessible.

The selected Tcl/Tk shared libraries must also be discoverable by the system dynamic loader. The Makefile supplies the
build-directory environment for its `test` and `shell` targets.

### Windows with MSVC

The Nmake build in `win` supports Tcl/Tk 9 and optional Cairo. It requires MSVC-built
Tcl/Tk source trees and matching libraries; use MSVC Cairo libraries rather than
MSYS2 import archives. See [the MSVC build instructions](win/README.md) for dependency
setup, `CAIRO=1`, testing, and installation. Autoconf flags below apply to the
Unix/MSYS2 build, not to Nmake.

### Windows with MSYS2/UCRT64

Run the following commands in an **MSYS2 UCRT64 shell**, using Tcl and Tk built with a compatible toolchain and
architecture:
```sh
./configure \
    --with-tcl=/path/to/tcl9.0/win \
    --with-tk=/path/to/tk9.0/win \
    --prefix=/ucrt64 \
    --enable-cairo

make -j4
make test

make install
```

Ensure that the selected Tcl/Tk DLLs, Cairo DLLs and their dependencies, and compiler runtime DLLs are available through
`PATH`. Use Cairo and `pkg-config` from the same UCRT64 toolchain as Tcl/Tk and RBC.

The UCRT64 shell does not automatically determine RBC's installation prefix. Specify `--prefix=/ucrt64` when that is
the intended destination.

### Configure options and renderer defaults

| Option                              | Default                                        | Effect                                                                                                                                                  |
| ----------------------------------- | ---------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `--enable-cairo`                    | Disabled                                       | Builds Cairo support and makes `cairo` the default renderer. Requires `cairo-xlib` on Linux or `cairo-win32` on Windows.                                |
| `--disable-cairo`                   | Enabled unless Cairo is enabled                | Builds without Cairo; `native` is the renderer default.                                                                                                 |
| `--enable-cairo-static`             | Disabled                                       | Enables Cairo and links its non-system dependencies from static archives into the RBC shared library. Requires GCC and GNU-compatible linker options.   |
| `--disable-cairo-static`            | Enabled                                        | Disables forced static linking of Cairo dependencies. Cairo support is controlled separately by `--enable-cairo`.                                       |
| `--enable-winpthreads-static`       | Disabled                                       | Embeds the MinGW-w64 winpthreads runtime in the DLL. Independent of Cairo. Requires genuine `libwinpthread.a` and target `objdump`.                     |
| `--enable-symbols`                  | Disabled                                       | Builds with debugging symbols for crash diagnosis.                                                                                                      |
| `--with-tcl=DIR`, `--with-tk=DIR`   | Auto-detected                                  | Select directories containing the matching Tcl/Tk configuration files.                                                                                  |
| `--prefix=DIR`                      | Tcl installation prefix; fallback `/usr/local` | Selects the installation prefix.                                                                                                                        |

The examples above enable Cairo. Omit `--enable-cairo`, or replace it with `--disable-cairo`, for a native-only build.
If Cairo is requested but its headers or platform backend cannot be linked, configure fails rather than silently
building without it.

For a nonstandard Cairo installation, set `PKG_CONFIG_PATH` to its pkg-config directory, or supply **both**
`CAIRO_CFLAGS` and `CAIRO_LIBS` to configure. Inspect `config.log` if the backend link check fails.
After changing build features in an existing build directory, run `make clean` and rebuild.

Choose a renderer for one graph, or set an application-wide default before creating widgets:

```tcl
::rbc::graph .g -renderer native
.g configure -renderer cairo -antialias default

foreach class {Graph Barchart Stripchart Polar} {
    option add *${class}.renderer native
}
```

Explicit widget options take precedence over the option database. `-renderer cairo` is unavailable in native-only
builds. Cairo is not uniformly faster: dense traces, symbols and error bars may favour native rendering; image-heavy
workloads may favour Cairo. Use the benchmark suite to compare the workloads relevant to your application.

### Linking Cairo statically

The Autoconf build supports linking Cairo and its non-system dependencies into the RBC DLL on MSYS2/UCRT64 or shared
library on Linux:

```sh
./configure \
    --with-tcl=/path/to/tcl/config-directory \
    --with-tk=/path/to/tk/config-directory \
    --enable-cairo-static

make
make test
```

`--enable-cairo-static` also enables Cairo support and makes it the default renderer. It cannot be combined with
`--disable-cairo`. RBC itself remains a shared library; do not use `--disable-shared` for this purpose.

Configure obtains the dependency list using `pkg-config --static` and selects exact static archive names for non-system
libraries. Operating-system libraries remain dynamically linked. The link check verifies that the selected archives can
be incorporated into a shared library.

This option does not download or build dependencies. Missing archives or unresolved dependencies cause configuration to
fail; inspect `config.log` for the linker diagnostics.

#### MSYS2/UCRT64

To also eliminate the RBC DLL's `libwinpthread-1.dll` import, add the separate option:

```sh
./configure --enable-cairo-static --enable-winpthreads-static
make clean
make
objdump -p tcl9rbc050.dll | rg 'DLL Name:'
```

Retain your usual `--with-tcl`, `--with-tk`, and other configure arguments. Winpthreads is not supplied by
Windows. This option forces inclusion of the genuine `libwinpthread.a` archive before other libraries,
including compiler-added thread references, and defines `WINPTHREAD_STATIC` for RBC compilation.
Configure links a test DLL and checks its imports using the target `objdump`; no test binary is executed.
A missing archive, failed link, remaining winpthreads import, or failed inspection stops configuration.
For cross-compilation, set `OBJDUMP` to the target tool (for example `x86_64-w64-mingw32-objdump`).
Custom archive locations can be supplied with `LDFLAGS=-L/path/to/lib`.

`--enable-winpthreads-static` works independently of Cairo and is rejected on non-MinGW builds.
`--disable-winpthreads-static` retains the normal runtime linkage. It does not eliminate imports from
other DLLs: if Cairo itself is shared, Cairo may still require its own winpthreads DLL. Always inspect the
final RBC DLL and its remaining non-system dependencies. Windows system and UCRT imports remain normal.
This configure option does not apply to the MSVC `win/makefile.vc` build.

Use Cairo, its dependencies and GCC from the same UCRT64 environment as the RBC build. Static libraries must be genuine
`.a` archives; `.dll.a` import libraries still require external DLLs.

The build defines `CAIRO_WIN32_STATIC_BUILD`, links the C++ standard library and Iconv statically, and selects static
GCC runtime support. These are needed by the MSYS2 Cairo dependency chain, including its DirectWrite and font libraries.

The static-Cairo build has been compiled and tested on MSYS2/UCRT64. The resulting RBC DLL is larger because it contains
code previously supplied by dependency DLLs.

Inspect the DLL's direct imports after building:

```sh
objdump -p tcl9rbc050.dll | rg 'DLL Name:'
```

Cairo and the dependencies selected as static archives should no longer appear as DLL imports.  Windows system libraries
and any remaining dynamically linked runtime libraries are still required.  A larger file alone does not establish that
every dependency was linked statically.

#### Static Cairo on Linux

Cairo and the non-system dependency archives must support incorporation into a shared library, normally by being built
with `-fPIC`. Distribution-provided static archives are not necessarily suitable. The configure check attempts a
shared-library link to detect incompatible archives.

The static-Cairo build retains dynamic linking for standard system libraries, including X11/XCB and the C
runtime. Tcl/Tk remains a runtime requirement.

For a separately built Cairo dependency installation, select its pkg-config metadata:

```sh
PKG_CONFIG_PATH=/path/to/static-prefix/lib/pkgconfig \
    ./configure \
    --with-tcl=/path/to/tcl/config-directory \
    --with-tk=/path/to/tk/config-directory \
    --enable-cairo-static
```

Inspect the resulting shared library's direct dependencies:

```sh
readelf -d ./librbc*.so | rg NEEDED
```

#### Rebuilding and deployment

Use a separate build directory, or run `make clean` after reconfiguring, when switching between shared and static Cairo
dependencies. The Windows compilation flags differ between these modes.

Updating a statically included dependency requires rebuilding RBC. Static linking changes packaging, not renderer
behavior: applications can still select `-renderer native` or `-renderer cairo`. Required Tcl scripts and packages must
still be installed.

### Installation locations

With the default directory layout, installation places:

- The package library, `pkgIndex.tcl`, runtime scripts, and supporting resources in `PREFIX/lib/rbc0.8.1`.
- Demos in `PREFIX/lib/rbc0.8.1/demos`.
- Manual pages in `PREFIX/share/man/mann`.

HTML documentation, image resources and the license are installed in `PREFIX/share/rbc0.8.1/doc`.
Override `DOC_INSTALL_DIR` to choose a different location.

If `--prefix` is omitted, the build system normally inherits the prefix from the selected Tcl configuration.

For other configure options, run:
```sh
./configure --help
```

### Uninstalling

From the configured build directory, run:

```sh
make uninstall
```

Use the same directory overrides and `DESTDIR` as for installation. For example:

```sh
make uninstall DESTDIR=/path/to/staging
```

Uninstall removes the RBC package directory (including its stub archive, scripts and demos), installed executables,
public headers (`rbc.h`, `rbcVector.h`, `rbcDecls.h`), `rbcStubLib.c`, manual pages and HTML documentation resources.
It preserves shared `include`, `bin` and manual-page directories and unrelated files in them. Documentation files
are removed individually; empty documentation directories are then removed. A custom `DOC_INSTALL_DIR` may
therefore contain unrelated files without those files being deleted. Use the same source version and configured
build used for installation so the file lists match; uninstall does not track files installed by other versions.

## Creating an installation archive

After configuring the desired build, run:

```sh
make dist
# Optional ZIP archive, convenient for Windows Explorer:
make dist-zip
```

These GNU make targets build RBC and stage the **same files as `make install`**, including the library,
`pkgIndex.tcl`, runtime resources, demos, public headers, stub library, manual pages and HTML documentation
with its images. They do not create a source archive or write into the configured installation prefix.
They use the generated documentation already present in `docs/`; run `make doc` first if it needs updating.

Output defaults to `dist/rbc0.8.1.tar.gz` (and `dist/rbc0.8.1.zip` for `dist-zip`) in the build directory.
The archive directly contains `lib/`, `include/`, `share/`, and any installed `bin/` files. Extract it into
the intended installation prefix, or merge these directories into that prefix. For example, for an MSYS2
UCRT64 installation, merge them into `C:/msys64/ucrt64`, not into its `lib` subdirectory.

Configured subdirectory choices such as `lib64` are preserved. All installation directories must be under
`--prefix`; an external directory produces an error because it cannot be represented in a single relocatable
archive. `DESTDIR` is not included in archive paths. The archive contains the current build's binaries and
requires matching platform, architecture, Tcl/Tk and any dynamically linked dependencies; it does not bundle them.

For separately named release builds:

```sh
make dist-zip DIST_NAME=rbc0.8.1-windows-x86_64 DIST_ROOT=/path/to/releases
```

`make dist-clean` removes that distribution's staging directory and archives. Source releases can be obtained
from the repository's GitHub source archives.

Packaging regression tests (no Tk or compiler needed):

```sh
tclsh tests/build/build.installDist.test
```

The tests use GNU make, a POSIX shell, `install` and `tar`; ZIP checks also require `zip` and `unzip`.

## Loading the package

Start the Tcl/Tk interpreter associated with your build and run:
```tcl
package require rbc
```

To check the versions in use:
```tcl
puts "Tcl: [info patchlevel]"
puts "Tk:  [package provide Tk]"
puts "RBC: [package provide rbc]"
```

If RBC is installed outside Tcl's normal package search locations, add its library directory before loading it:
```tcl
lappend auto_path /path/to/prefix/lib
package require rbc
```

When using the optional toolbar or benchmarks, the same applies to `argparse` if it is installed separately.

When installing a prebuilt package, preserve the complete package directory, including `pkgIndex.tcl`, the shared
library, `graph.tcl`, `graphtoolbar.tcl`, PostScript prologs, and bitmap resources. Copying only the DLL or shared library is not
sufficient.

### Using an uninstalled build

From the RBC build directory:
```sh
make shell
```

This starts the configured Tcl interpreter with the build directory in its package search path. Then load RBC normally:
```tcl
package require rbc
```

## Running tests

Run the automated test suite from the build directory:
```sh
make test
```

This target runs the widget suite, the headless vector suite, and the private vector notification, tile, image and
resource/PostScript harnesses. Each runs in a fresh Tcl process. Vector tests shared by the first two suites exercise
both Tk-loaded and Tcl-only configurations. Widget pixel tests use native rendering unless a test selects a renderer.
File and test-name filters apply across the suites. Header probes, build and documentation checks, benchmarks, and manual
tests remain separate.

Run the Tcl-only package-loading, public vector C API, literal-name, namespace, rename, and expression callback tests
without a display:
```sh
make test-vector
```

This runs `tests/all.tcl vector`. GUI upgrade/load-order tests run in the normal `make test` suite and are skipped
by the headless runner. Regenerate your Makefile with `./config.status` after updating `Makefile.in`.

Run the internal C notification callback tests separately, without a display:
```sh
make test-vector-notify
```

This relinks RBC objects into a test-only library and runs `vector.notify.test` in a fresh Tcl interpreter.  It covers
client removal/addition, nested updates, vector destruction/recreation and interpreter deletion from callbacks.  These
private APIs are not added to the public stubs table. The aggregate target runs this file only in its dedicated harness
process. The MSVC makefile provides the same target.

Runtime tests live in `tests/runtime/<group>/`, for example `tests/runtime/graph/` and `tests/runtime/vector/`.  Pass
`tcltest` selection options through `TESTFLAGS`. The `-file` and `-notfile` patterns match the filename without its
directory.

For example, run the line-decimation test file:
```sh
make test TESTFLAGS="-file graph.element.decimate.test"
```

Or select tests by name:
```sh
make test TESTFLAGS="-match graph.element.decimate.*"
```

Cairo-specific drawing and native comparison checks live in `graph.cairo.test` and `barchart.cairo.test`.  Shared
configuration, caching and drawing-state checks live in `graph.rendering.test` and `trackgraph.rendering.test`. Feature
tests cover native drawing regressions and feature behaviour across renderers.  Each suite loads its support files
directly and can run independently. Cairo-dependent cases are skipped when Cairo is unavailable, while independent
native cases run.

Run the Cairo suites or the shared rendering suites:

```sh
make test TESTFLAGS="-file *.cairo.test"
make test TESTFLAGS="-file *.rendering.test"
```

On a headless Linux system, an X11 virtual display can be used if Xvfb is installed:
```sh
xvfb-run -a make test
```

Review the test summary and any skipped-test constraints. The `manualtests` directory contains additional visual and
interactive checks that are separate from the automated suite. See [the manual test guide](manualtests/README.md)
for topic runners, individual interactive cases and the coverage checklist.

## Running demos

From an in-tree build, start the demo browser with:
```sh
make shell SCRIPT=demos/demos.tcl
```

The browser launches individual demos when their thumbnails are selected.

An individual demo can also be started directly:
```sh
make shell SCRIPT=demos/graph1.tcl
```

After installation, use the matching Tcl/Tk 9 interpreter:
```sh
wish9.0 /path/to/prefix/lib/rbc0.8.1/demos/demos.tcl
```

The executable may instead be named `wish`, depending on the Tcl/Tk installation. On Windows, use the corresponding
`wish.exe`.

The demos locate their supporting files relative to their own script directory. Keep the demo scripts, images, bitmaps,
stipples, and helper scripts together.

The current demos cover graphs, bar charts, stripcharts, symbols, spline interpolation, and window/image operations.

## Rendering benchmarks

Performance benchmarks are separate from the correctness tests. They can create large data sets and should be run
deliberately.

In addition to RBC and `argparse`, the benchmark scripts require the Tcllib packages `csv`, `report`, and
`struct::matrix`.

Run the small smoke profile from an in-tree build:
```sh
make shell SCRIPT="tests/benchmark/run.tcl -profile smoke"
```

Run the standard benchmark suite:
```sh
make shell SCRIPT="tests/benchmark/run.tcl -profile standard"
```

Run a focused line/strip comparison and save CSV results:
```sh
make shell SCRIPT="tests/benchmark/run.tcl -profile standard -benchmarks line,strip -renderer cairo -antialias default -csv-dir benchmark-results"
```

Benchmarks explicitly default to `-renderer native -antialias default`, independently of the build default. Select
`-renderer cairo` for the Cairo comparison and keep results from different builds and power conditions separate.

The suite includes line, strip, symbol, error-bar, bar, marker, and mixed workloads. For individual line-benchmark
measurements and options, see the [benchmark README](https://github.com/georgtree/rbc-tk9/blob/main/tests/benchmark/README.md).

## Documentation

The generated HTML documentation is available online:
- [Documentation home](https://georgtree.github.io/rbc-tk9/)
- [Package commands](https://georgtree.github.io/rbc-tk9/rbc-tk9-rbc.html)
- [Graph widget operations](https://georgtree.github.io/rbc-tk9/rbc-tk9-rbc-GRAPHINST.html)
- [graphtoolbar](https://georgtree.github.io/rbc-tk9/rbc-tk9-rbc-graphtoolbar.html)
- [Vector commands](https://georgtree.github.io/rbc-tk9/rbc-tk9-rbc-vector.html)
- [Vector instance operations](https://georgtree.github.io/rbc-tk9/rbc-tk9-rbc-VECINST.html)
- [Spline interpolation](https://georgtree.github.io/rbc-tk9/rbc-tk9-rbc-spline.html)
- [Tcl/Tk 9 modernization and additions](https://georgtree.github.io/rbc-tk9/rbc-tk9-TclTk9Upgrade.html)

The repository also includes generated HTML under `docs/` and manual pages as `docs/*.n`. Open `docs/index.html` to
browse the local HTML documentation.

### Regenerating documentation

Documentation generation requires:

- A working RBC build and its runtime dependencies.
- The Tcl `ruff` package with additions from this [fork](https://github.com/georgtree/ruff).
- Tcllib's `fileutil` and `textutil::adjust` packages.
- Python with Sphinx and the `sphinx-rtd-theme` package installed for that interpreter.
- `ditaa` and its Java runtime when rendering diagrams that use the
  configured diagram generator.

The published documentation uses a modified Ruff package that is not currently public. Other Ruff versions may produce
different output or lack the required output formats.

Both HTML manuals use the Read the Docs theme. In an updated MSYS2 UCRT64 environment, install it with:

```sh
pacman -S --needed mingw-w64-ucrt-x86_64-python-sphinx_rtd_theme
python -m sphinx --version
python -c "import sphinx_rtd_theme; print(sphinx_rtd_theme.__file__)"
```

Use `pacman -Syu` for a full MSYS2 update before installation when needed. Keep Python, Sphinx and the theme in the same
UCRT64 environment. The developer manual additionally requires Doxygen and Breathe; see [its build
instructions](https://georgtree.github.io/rbc-tk9/developer/html/building.html).

From an in-tree build, run:

```sh
make doc
```

The target builds the binaries and refreshes the build-directory Tcl runtime files before loading RBC, so changes
to `library/graphtoolbar.tcl` are reflected without running `make install` first.

The generator reads the `.ruff` sources and Tcl API documentation, writes Sphinx sources under `docs/sphinx`, builds
HTML under `docs`, and generates the `.n` manual pages.

Write documentation tables once, in Markdown. `docs/tableHelpers.tcl` expands the README and every selected
namespace's `_ruff_preamble` before Ruff runs. Each table keeps its Markdown form for Sphinx/HTML and receives a
wrapped, boxed literal form for nroff, selected with generated `#ruffopt` guards. Existing format restrictions and
fenced code examples are preserved. Preambles are restored after generation, including on errors.

Tables may have any column count that fits the default 120-character width (including borders, excluding source
indentation). Columns are sized automatically; long cells wrap. Alignment markers are accepted, while the nroff cells
are left-aligned. Escape literal pipes as `\|` or put them inside inline code. Table rows must have the same column
count as the header. This preprocessing covers namespace preambles and the README; it does not rewrite procedure bodies
or TclOO method documentation.

The helper regression tests require only Tcl, Tcllib and `tcltest`:

```sh
tclsh9.0 tests/docs.tables.test
```

Select another Python executable with `make doc DOC_PYTHON=python3`; the developer builder uses `DOC_DEV_PYTHON`. When
invoking `docs/doc_gen.tcl` directly, use the `RBC_DOC_PYTHON` environment variable.  Executable overrides name a single
executable, without extra command-line flags. Sphinx errors fail the user-documentation build; review warnings and the
rendered pages before publishing.

Shared styles are maintained in `docs/theme/rbc.css`, with table and field-list layout in
`docs/theme/rbc-layout.css`. Both manuals use RTD's default content width; cells wrap and field lists stack on narrow
screens. Both builders stage and verify the stylesheets in the HTML output, failing if a source is missing or an output
copy differs. Ruff's generated theme settings are maintained in `docs/doc_gen.tcl`; developer settings are in
`docs/developer/conf.py`. Keep `docs/.nojekyll` and publish the complete HTML output trees, including `_static` CSS,
JavaScript and fonts. GitHub Pages serves the theme directly; no Read the Docs account or hosting integration is
required. Existing user and developer page URLs remain the same.

`README.md` supplies the shared introduction and build instructions. `docs/startPage.ruff` reads that file as the
documentation preamble.

## GitHub Actions

The **Tests** workflow runs six jobs on pushes: Linux GCC (`ubuntu-24.04`), Windows UCRT64 and Windows MSVC
(`windows-2022`), each with `static-cairo` and `native` variants. Every job uses Tcl/Tk 9.1.0 and a pinned argparse
revision, and runs the runtime test suite and header checks. Cairo-specific tests use their existing availability
constraints in native-only builds. Linux GUI tests use Xvfb; Windows tests use the hosted runner's desktop.
The `static-cairo` variant builds Cairo 1.18.4 and Pixman 0.44.2 from checksum-verified sources. The `native` variant
neither builds nor restores Cairo/Pixman and explicitly disables Cairo support. The smoke test checks the selected
renderer and verifies that native-only builds reject requests for Cairo.

Successful runs cache the installed Tcl/Tk/argparse runtime and static Cairo/Pixman separately for each toolchain.  The
two renderer variants share the same runtime cache within each toolchain; only `static-cairo` uses the Cairo cache.
Subsequent push and manual distribution runs reuse exact cache matches; RBC is still built and tested every time.  Keys
include dependency revisions, build recipes, architecture, compiler/SDK versions, OS family and release, relevant system
packages and installation location. Jobs on different revisions of the same runner image can reuse these caches. A
changed key or an evicted cache automatically rebuilds the affected dependencies.  Source checkouts remain available for
private Tcl/Tk headers, and the Cairo cache includes distribution notices.  Caches are saved after successful jobs; a
failed job does not publish newly built dependencies.

RBC remains a loadable `.so` or `.dll`. In the Cairo variant, Cairo and Pixman are linked statically. Both UCRT64
variants link GCC/C++ and winpthreads support statically into RBC. Import checks reject shared Cairo, Pixman or MinGW
runtime dependencies.  Tcl/Tk and operating-system libraries remain external, including Linux X11/Fontconfig and the
Windows C runtime.  The minimal Cairo build supplies image and Xlib/Win32 surfaces. Its optional font, PNG, GLib and
document-export backends are disabled: RBC uses Tk for text and its own SVG/PostScript/PDF exporters. The Linux recipe
adds a missing Fontconfig constants header to Cairo's Xlib screen source; the modified source is included with its
notices.

For distributions, open **Actions → Build packages → Run workflow** and select the branch. This reruns the same builds
and tests, then uploads six installation archives, one per toolchain/renderer combination: `.tar.gz` for Linux and
`.zip` for Windows.  Push runs do not create distributions. Extract an archive into your matching Tcl/Tk 9.1
installation prefix; it includes RBC, the separately loadable argparse package, headers, demos, checked-in generated
user documentation, and Cairo/Pixman/argparse license notices as applicable. Archive names end in `-static-cairo` or
`-native`; native archives contain no Cairo/Pixman notices or libraries. Tcl/Tk itself and Tcllib are not bundled. MSVC
and UCRT64 artifacts must be used with their matching Tcl/Tk toolchain. The staged installation is smoke-tested before
it is archived.

After all six manual package jobs succeed, a publishing job updates the
[Latest stable release](https://github.com/georgtree/rbc-tk9/releases/tag/latest). It uploads the six archives and
`SHA256SUMS.txt`, removes assets from older builds, and moves the `latest` tag to the exact tested commit. Release
notes record that commit, the workflow run, publication time and dependency revisions. Version tags are unaffected.
Push-triggered tests do not publish releases. Manual package runs are serialized to prevent overlapping updates.

The publishing job alone receives `contents: write` through the automatic `GITHUB_TOKEN`; no personal token is needed.
The `latest` release must remain mutable, and tag rules must allow the workflow to update `latest`. The first release
is created as a draft and published after uploading; subsequent runs replace assets in the existing release.
Uploads and tag updates are separate GitHub operations, so replacement is not atomic. A failed publishing step can be
rerun; it does not require rebuilding successful matrix jobs. Dependency caching is unchanged.

Dependency versions and the argparse commit are maintained in `.github/actions/build-rbc/action.yml` and
`.github/scripts/build-cairo.py`. Build outputs and downloaded dependencies live under `_ci/`.

## Reporting problems

Please use the [issue tracker](https://github.com/georgtree/rbc-tk9/issues).

For build or runtime problems, include:

- The RBC version or commit.
- Operating system and architecture.
- Tcl/Tk versions and, on Windows, the compiler/MSYS2 environment.
- Configure options and the relevant error output.
- A small Tcl script reproducing the problem, when applicable.

For rendering problems, include a screenshot and the relevant graph, element, pen, or marker options.

## History and acknowledgments

RBC originated as a refactoring of selected components from version 2.4z of the BLT toolkit, developed by George Howlett
and other contributors.

Samuel Green, Nicholas Hudson, Stanton Sievers, and Jarrod Stormo carried out the original RBC project at Rose-Hulman
Institute of Technology during 2008–2009. The project adapted commonly used BLT components for Tcl/Tk 8.5 and was
associated with the
[GDAT graphical data-analysis project](https://sourceforge.net/projects/gdat/).

Subsequent work included additional maintenance, demo improvements, and C stubs support. The stubs implementation
includes work by Ashok P. Nadkarni.

Emiliano Gavilán adapted RBC for Tcl/Tk 9.0. This repository is based on his
[RBC Tcl/Tk 9 repository](https://chiselapp.com/user/egavilan/repository/rbc-tk9).

George Yashin maintains this fork and its further Tcl/Tk 9 modernization, new functionality, tests, performance
improvements, and documentation.

The project also acknowledges the Tcl/Tk developers, the maintainers of the Tcl Extension Architecture build system, and
the contributors whose code and resources remain part of RBC.

- [BLT project](https://sourceforge.net/projects/blt/)
- [Upstream Tcl/Tk 9 adaptation](https://chiselapp.com/user/egavilan/repository/rbc-tk9)
- [Current development history](https://github.com/georgtree/rbc-tk9/commits/main/)

## Copyright and licensing

RBC includes material from several authors and projects. The applicable copyright notices, permission conditions, and
warranty disclaimers are retained in the source distribution.

The main
[license.terms](https://github.com/georgtree/rbc-tk9/blob/main/license.terms)
contains:

- Copyright (c) 2009, Samuel Green, Nicholas Hudson, Stanton Sievers,
  and Jarrod Stormo. All rights reserved.
- Copyright 1998 Lucent Technologies, Inc.
- The associated redistribution conditions and warranty disclaimers.

Additional notices include:

- Copyright (c) 2018 Ashok P. Nadkarni in
  [generic/rbcStubLib.c](https://github.com/georgtree/rbc-tk9/blob/main/generic/rbcStubLib.c).
- Copyright 1989–1992 Regents of the University of California and
  copyright 1991–1997 Bell Labs Innovations for Lucent Technologies in
  [library/rbcGraph.pro](https://github.com/georgtree/rbc-tk9/blob/main/library/rbcGraph.pro).
- Copyright 1991–1997 Bell Labs Innovations for Lucent Technologies in
  [library/rbcCanvEps.pro](https://github.com/georgtree/rbc-tk9/blob/main/library/rbcCanvEps.pro).
- Notices for the Regents of the University of California, Sun Microsystems,
  Scriptics, ActiveState, and other contributors in the bundled
  [Tcl configuration support license](https://github.com/georgtree/rbc-tk9/blob/main/tclconfig/license.terms).
- Ajuba Solutions and ActiveState notices in
  [tclconfig/tcl.m4](https://github.com/georgtree/rbc-tk9/blob/main/tclconfig/tcl.m4),
  and Scriptics and ActiveState notices in
  [Makefile.in](https://github.com/georgtree/rbc-tk9/blob/main/Makefile.in).
- Copyright (C) 1994 X Consortium in the bundled
  [installation helper](https://github.com/georgtree/rbc-tk9/blob/main/tclconfig/install-sh).
- George Yashin's copyright attribution in the generated documentation.

This overview does not replace the full license texts or individual file notices. Preserve the applicable notices,
conditions, and disclaimers when redistributing source or binary packages.

External dependencies, including Tcl/Tk, Cairo, argparse and Tcllib, retain their own licenses.

