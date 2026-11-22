# Spectranext SDK

SDK for developing applications for the [Spectranext cartridge](https://spectranext.net) (and for original Spectranet).

The prebuilt libraries in `clibs/` and their headers in `include/` are generated from `libraries/`. Run `make build-libraries` to regenerate them with the Alpine SDK image.

## Example Programs

See example programs on [spectranext-examples](https://github.com/spectranext/spectranext-examples) repository.

## Installation

### Docker

Pre-built images include the full SDK (z88dk, Python venv, SPX tools) at `/sdk`. Use one as the base image in your project `Dockerfile` instead of running `install.sh` yourself.

https://hub.docker.com/u/spectranext

| Image                           | Base OS | Architecture |
|---------------------------------|---------|--------------|
| `spectranext/sdk-alpine:latest` | Alpine Linux | amd64 + arm64 |
| `spectranext/sdk-ubuntu:latest` | Ubuntu 24.04 | amd64 + arm64 |

Example `Dockerfile` of your project

```dockerfile
FROM spectranext/sdk-alpine:latest

WORKDIR /build
COPY . .

RUN . /sdk/source.sh && \
    cmake -B build -DCMAKE_BUILD_TYPE=Release -DZCCTARGET=zx -DCMAKE_TOOLCHAIN_FILE=/sdk/z88dk/share/z88dk/cmake/Toolchain-zcc.cmake . && \
    cmake --build build
```

For Ubuntu-based projects, use `FROM spectranext/sdk-ubuntu:latest` instead. Source `/sdk/source.sh` (or set `SPECTRANEXT_SDK_PATH=/sdk`) before building—the same as on the host.

**Need another base image, extra packages, or a smaller runtime?** Use a multi-stage build: build in the SDK image (or copy the SDK into your own stage), then keep only what you need in the final image:

```dockerfile
FROM spectranext/sdk-alpine:latest AS sdk

FROM alpine:3.23.4
COPY --from=sdk /sdk /sdk
ENV SPECTRANEXT_SDK_PATH=/sdk
ENV PATH="/sdk/bin:/sdk/z88dk/bin:${PATH}"

# Your project deps and sources
RUN apk add --no-cache cmake git build-base
WORKDIR /build
COPY . .
RUN . /sdk/source.sh && cmake -B build -DCMAKE_BUILD_TYPE=Release -DZCCTARGET=zx -DCMAKE_TOOLCHAIN_FILE=/sdk/z88dk/share/z88dk/cmake/Toolchain-zcc.cmake . && cmake --build build
```

The first stage can be any `spectranext/sdk-*` image; the second stage is your distro and tooling. Copy `/sdk` and set `SPECTRANEXT_SDK_PATH` wherever you compile.

### macOS

Install from the Spectranext Homebrew tap:

```bash
brew tap spectranext/homebrew-spectranext
brew install spectranext-sdk
```

Load the SDK environment in your shell:

```bash
source "$(brew --prefix spectranext-sdk)/libexec/source.sh"
```

Or add it to your shell configuration:

```bash
echo 'source "$(brew --prefix spectranext-sdk)/libexec/source.sh"' >> ~/.zshrc
```

The Homebrew package installs z88dk, the Spectranext SDK headers and libraries, CMake integration, and the SPX tools.

### Linux

Run the installation script to set up z88dk and Python dependencies:

```bash
git clone https://github.com/spectranext/spectranext-sdk
cd spectranext-sdk
./install.sh
```

### Windows

**Option 1: Double-click installation (easiest)**

Simply double-click `install.bat` after cloning the repository:

```batch
git clone https://github.com/spectranext/spectranext-sdk
cd spectranext-sdk
# Double-click install.bat or run it from command prompt
install.bat
```

**Option 2: PowerShell script**

Run the PowerShell installation script directly:

```powershell
git clone https://github.com/spectranext/spectranext-sdk
cd spectranext-sdk
.\install.ps1
```

It would prompt you to add SDK to PATH, so you can use the tools from anywhere.

**Prerequisites for Windows:**
- Python 3.7 or later (download from https://www.python.org/downloads/)
  - Make sure to check "Add Python to PATH" during installation
- Git for Windows (download from https://git-scm.com/download/win)
- PowerShell 5.1 or later (included with Windows 10/11)

The installation script will:
- Download and install z88dk toolchain
- Create a Python virtual environment
- Install required Python dependencies

## Setup

### macOS / Linux

**Option 1: Source in your shell**

Source the SDK environment in your shell:

```bash
source spectranext-sdk/source.sh
```

Or add it to your shell configuration file (`~/.zshrc` or `~/.bashrc`):

```bash
source /path/to/spectranext-sdk/source.sh
```

**Option 2: Use as environment file in IDE**

You can also use `source.sh` as an environment file in your IDE. For example, in CLion:

1. Go to **File** > **Settings** (or **CLion** > **Preferences** on macOS)
2. Navigate to **Build, Execution, Deployment** > **Toolchains**
3. Select your toolchain (e.g., "Default")
4. Click the **Environment** field
5. Click the folder icon and select `source.sh` from your SDK directory
6. CLion will automatically load the environment variables from `source.sh`

This ensures that CMake builds use the correct SDK environment without needing to source the file manually.

### Windows

**Use as environment file in IDE**

You can also use `source.ps1` as an environment file in your IDE. For example, in CLion:

1. Go to **File** > **Settings**
2. Navigate to **Build, Execution, Deployment** > **Toolchains**
3. Select your toolchain (e.g., "Default")
4. Click the **Environment** field
5. Click the folder icon and select `source.ps1` from your SDK directory
6. CLion will automatically load the environment variables from `source.ps1`

This ensures that CMake builds use the correct SDK environment without needing to source the file manually.

## Setting Up a CMake Project

Create a `CMakeLists.txt` file in your project directory:

```cmake
cmake_minimum_required(VERSION 3.16)

# Import Spectranext SDK - MUST be before project()
include($ENV{SPECTRANEXT_SDK_PATH}/cmake/spectranext_sdk_import.cmake)
spectranext_sdk_init()

project(idetest C)

add_executable(idetest main.c)

target_compile_options(idetest PUBLIC -debug)

target_link_libraries(idetest PUBLIC -lndos -llibspectranet -llibsocket)

target_link_options(idetest PUBLIC -debug -create-app)

# Set boot basic program (optional)
# This creates a boot.zx file that will be uploaded before your program
spectranext_set_boot("
10 %tapein \"idetest.tap\"
20 LOAD \"\"
")

# Add convenience targets (upload_bin, upload_tap, etc.)
spectranext_add_extra_outputs(idetest)
```

If `source.sh` is not sourced then `SPECTRANEXT_SDK_PATH` must be explicitly provided.

### Important Notes

- **`spectranext_sdk_init()` must be called before `project()`** - This is required because the SDK sets up the CMake toolchain, which must be configured before the project is defined.

### Boot BASIC Program

The `spectranext_set_boot()` function allows you to create a boot BASIC program that will be automatically uploaded before your main program. This is useful for creating loader programs or initialization code.

**Usage:**
```cmake
spectranext_set_boot("
10 PRINT \"Booting...\"
20 CLEAR 32767
30 %aload \"myprogram.bin\" CODE 32768
40 RANDOMIZE USR 32768
")
```

The function:
- Creates `boot.bas` in the CMake binary directory
- Compiles it to `boot.zx` using `zmakebas` (starting at line 10)
- Creates an `upload_boot` target that builds and uploads `boot.zx`
- When `spectranext_add_extra_outputs()` is called, `upload_bin` and `upload_tap` targets will automatically depend on `upload_boot` if it exists

**Example boot program:**
```cmake
spectranext_set_boot("
10 REM Boot loader
20 %tapein \"myprogram.tap\"
30 LOAD \"\"
40 REM Program will auto-run after loading
")
```

The boot program is compiled with `zmakebas -o boot.zx -a 10 boot.bas`, which means it starts at line 10. Make sure your BASIC code includes line numbers or uses labels if you're using zmakebas label mode.

### Available Targets

If `spectranext_set_boot()` was called, the following additional target is available:

- `upload_boot` - Build and upload `boot.zx` file for your BASIC loader program.

After calling `spectranext_add_extra_outputs(project_name)`, the following targets are available:

- `project_name_upload_bin` - Build and upload `.bin` file
- `project_name_upload_tap` - Build and upload `.tap` file
- `project_name_bin_autoboot` - Build, upload `.bin`, and configure autoboot
- `project_name_tap_autoboot` - Build, upload `.tap`, and configure autoboot

### Building and Uploading

```bash
# Configure CMake (if not already done)
cmake -B build

# Build and upload .bin file
cmake --build build --target idetest_upload_bin

# Build and upload .tap file
cmake --build build --target idetest_upload_tap

# Build, upload, and configure autoboot
cmake --build build --target idetest_bin_autoboot
```

## SDK Components

- **z88dk** - Z80 cross-compiler toolchain
- **SPX Tools** - Command-line tools for interacting with Spectranext (`spx ls`, `spx get`, `spx put`, etc.)
- **CMake Integration** - Automatic toolchain setup and convenience targets
- **Headers** - Spectranext API headers in `include/`
- **Libraries** - Pre-built libraries in `clibs/`

## Environment Variables

The SDK sets the following environment variables:

- `SPECTRANEXT_SDK_PATH` - Path to the SDK root directory
- `SPECTRANEXT_INCLUDE_DIR` - Path to SDK include directory
- `ZCCTARGET` - z88dk target (default: `zx`)
- `ZCCCFG` - z88dk configuration path
- `PATH` - Includes `z88dk/bin`

## SPX Tools

The SDK provides command-line tools for interacting with Spectranext:

### Spectranext filesystem tools

You can read on xfs tools a little bit more here: https://docs.spectranext.net/development/syncing-with-computer

SPX auto-detects USB by default. When the USB-C port is in host mode, connect through
the Wi-Fi module instead (the debugger service uses TCP port 1337):

```bash
spx --ip 192.168.50.82 ls /
spx --ip 192.168.50.82 exec "wifi status"
```

Use `--ip HOST:PORT` to override the port. The existing `--port` option still accepts
both a serial-device path and an explicit `HOST:PORT` TCP endpoint.

## Build checks

The **Build all examples** workflow tests every SDK branch push and pull request against all
standalone programs in `spectranext/spectranext-examples`, including its
submodules. Three independent checks build the candidate SDK through Homebrew,
Docker Ubuntu and Docker Alpine. They use the PR's SDK sources and package, not
the published SDK images. No publishing credentials are required.

Each check keeps its logs, a JSON result list, TAPs and boot files as Actions
artifacts. New top-level example projects are discovered automatically. See
[.github/workflows/examples.yml](.github/workflows/examples.yml).

To use the same build runner locally, source your SDK environment, install the
examples repository's `requirements.txt` in an active Python environment, then:

```sh
python3 .github/scripts/build_examples.py --examples /path/to/spectranext-examples --output /tmp/example-builds
```

Use a fresh output directory for each run. This compiles all applications and
generates their boot files; it does not upload or test device behavior.

## Controller library layout

The controller wrappers in `libraries/libspectranet/spectranext_*.asm` are
separate archive objects by service: status/identity, Wi-Fi, DNS, synchronous
engine calls, asynchronous engine calls, XFS reads, and protected settings.
Keep submission and polling together because they share async channel state.
The linker pulls whole objects, so adding unrelated services to one object
also grows every ROM module using it. Both `.lst` files must list each service's
generated paged/no-page variant; edit the source `.asm`, not generated variants.

## Publishing SDK releases

GitHub releases can build the Homebrew archive, update the Homebrew tap, and
publish the Alpine/Ubuntu multi-platform Docker images automatically. See
[RELEASING.md](RELEASING.md) for the three-job workflow, credentials and reruns.

### Remote Spectrum keyboard and screen capture

With matching RP2350 firmware, `spx keyboard press ENTER` sends a device-timed
key press; `spx keyboard press CAPS_SHIFT+5` sends a chord. Both accept
`--hold-ms` and `--gap-ms` (100 ms defaults). `spx keyboard type 'hello'` queues
physical text chords. Unsupported text characters fail rather than being
silently skipped; BASIC editor modes still determine keyword/token behavior.

`spx keyboard status` reports JSON, and `spx keyboard release` releases all keys
and cancels queued input. `spx screen result.png` captures the screen; use `.scr`
for raw screen bytes. `spx keyboard run scenario.json` executes a JSON list of
objects with one action each: `press`, `text`, `wait_ms`, or `screen`. Press/text
steps may specify `hold_ms` and `gap_ms`. For example:

```json
[{"press":"ENTER"},{"text":"hello"},{"wait_ms":500},{"screen":"result.png"}]
```

Python users can keep an `SPXConnection` open and call `keyboard_set_key`,
`keyboard_set_state`, `keyboard_press`, `keyboard_feed`, `keyboard_wait`,
`keyboard_release`, `keyboard_status`, `screen_capture`, or `screenshot`.
Held state uses a renewable lease (2000 ms by default); timed presses and text
are scheduled by the device at 10 ms resolution. Disconnect cancels input.
Use remote keyboard mode without concurrent physical typing; synthetic reads
use a fixed EAR bit, so tape input is not preserved while driving.
