# Areg SDK Demo Project

[![CMake](https://github.com/aregtech/areg-sdk-demo/actions/workflows/cmake.yml/badge.svg?branch=main)](https://github.com/aregtech/areg-sdk-demo/actions/workflows/cmake.yml)
[![MSBuild](https://github.com/aregtech/areg-sdk-demo/actions/workflows/msbuild.yml/badge.svg?branch=main)](https://github.com/aregtech/areg-sdk-demo/actions/workflows/msbuild.yml)
[![Cross-Compile](https://github.com/aregtech/areg-sdk-demo/actions/workflows/cmake-linux-cc.yml/badge.svg?branch=main)](https://github.com/aregtech/areg-sdk-demo/actions/workflows/cmake-linux-cc.yml)
[![CodeQL](https://github.com/aregtech/areg-sdk-demo/actions/workflows/codeql.yml/badge.svg)](https://github.com/aregtech/areg-sdk-demo/actions/workflows/codeql.yml)

A ready-to-copy template that shows how an **independent project** uses [Areg SDK](https://github.com/aregtech/areg-sdk) **v2.0.0**, with **CMake** or with a **Microsoft Visual Studio** solution. Neither way needs Areg SDK to be installed beforehand or added as a Git submodule: the build fetches it.

---

## Table of Contents

- [What Is Inside](#what-is-inside)
- [Requirements](#requirements)
- [Build with CMake](#build-with-cmake)
- [Build with Visual Studio or MSBuild](#build-with-visual-studio-or-msbuild)
- [Run the Demos](#run-the-demos)
- [Use It in Your Own Project](#use-it-in-your-own-project)
- [Cross-Compilation](#cross-compilation)
- [Demo Applications](#demo-applications)
- [Contributing](#contributing)
- [License](#license)

---

## What Is Inside

```text
areg-sdk-demo/
├── CMakeLists.txt          ← CMake: fetches Areg SDK, then adds the demos
├── areg-sdk-demo.sln       ← Visual Studio solution
├── msvc_setup.props        ← Visual Studio: where Areg SDK is, where it comes from, output folders
├── conf/msvc/              ← Visual Studio: project settings (a copy of Areg SDK's conf/msvc)
├── thirdparty/
│   ├── areg-sdk.vcxproj    ← Visual Studio: clones and builds Areg SDK
│   └── areg-sdk/           ← the clone (created by the build, ignored by Git)
├── demo/                   ← the demo applications, adapted from the Areg SDK examples
│   ├── CMakeLists.txt
│   ├── demo_generate.bat   ← Visual Studio: generates the code of the .siml / .fsml documents
│   └── dummy/              ← Visual Studio: runs demo_generate.bat before the demos build
└── toolchains/             ← CMake toolchain files for cross-compilation
```

---

## Requirements

| Tool | Version | Used for |
|---|---|---|
| Git | any recent | fetching Areg SDK |
| Java | 17 or newer | the code generator (`codegen.jar`) |
| C++ compiler | C++17 | GCC, Clang, MSVC, clang-cl, MinGW or Cygwin GCC |
| CMake | 3.25 or newer | the CMake build |
| Visual Studio | 2019 or newer, C++ desktop workload | the solution build; **MFC** component for `20_winchat` |

Supported platforms: Linux, Windows and macOS.

---

## Build with CMake

```bash
git clone https://github.com/aregtech/areg-sdk-demo.git
cd areg-sdk-demo
cmake -B ./build
cmake --build ./build -j
```

The top-level [CMakeLists.txt](./CMakeLists.txt) takes Areg SDK from the first source that applies:

| # | Source | How to select it |
|---|---|---|
| 1 | A local Areg SDK source tree | `-DFETCHCONTENT_SOURCE_DIR_AREG=<path to areg-sdk>` |
| 2 | An installed Areg SDK package (vcpkg, `cmake --install`) | found automatically; add `-DCMAKE_PREFIX_PATH=<prefix>` for a custom prefix |
| 3 | The Git repository | default: `AREG_SDK_GIT_REPO` at `AREG_SDK_GIT_TAG` (`master`) |

The integration itself is only this:

```cmake
include(FetchContent)
FetchContent_Declare(areg
    GIT_REPOSITORY  "${AREG_SDK_GIT_REPO}"
    GIT_TAG         "${AREG_SDK_GIT_TAG}"
    GIT_SHALLOW     TRUE
    FIND_PACKAGE_ARGS CONFIG)       # an installed Areg SDK is used first
FetchContent_MakeAvailable(areg)
```

After it, the project has the targets `areg::areg`, `areg::aregextend`, `areg::areglogger`, the tools `mtrouter` and `logcollector`, and the functions `addExecutable`, `addStaticLib`, `addServiceInterface`, `addStateMachine` used by the demos.

**Useful options**

| Option | Default | Meaning |
|---|---|---|
| `AREG_SDK_GIT_TAG` | `master` | Branch or tag to fetch, for example `v2.0.0` |
| `AREG_SDK_GIT_REPO` | GitHub `areg-sdk` | Repository to fetch from |
| `FETCHCONTENT_SOURCE_DIR_AREG` | — | Use a local Areg SDK tree, no download |
| `AREG_LIB_TYPE` | `shared` | `shared` or `static` `areg` library |
| `AREG_LOGGING` | `ON` | Compile with logging |

Examples:

```bash
# Static areg library, fixed Areg SDK release
cmake -B ./build -DAREG_LIB_TYPE=static -DAREG_SDK_GIT_TAG=v2.0.0

# Areg SDK sources already on disk, for example while developing Areg SDK itself
cmake -B ./build -DFETCHCONTENT_SOURCE_DIR_AREG=C:/projects/areg-sdk

# Areg SDK installed with vcpkg
cmake -B ./build -DCMAKE_TOOLCHAIN_FILE=<vcpkg-root>/scripts/buildsystems/vcpkg.cmake
```

The executables, the Areg shared libraries and `mtrouter` are written to `build/bin` (`build/bin/<Config>` with a multi-configuration generator such as Visual Studio).

All `AREG_*` options are described in the Areg SDK [CMake Configuration](https://github.com/aregtech/areg-sdk/blob/master/docs/wiki/02d-cmake-config.md) page, and the functions in [CMake Functions](https://github.com/aregtech/areg-sdk/blob/master/docs/wiki/02e-cmake-functions.md).

---

## Build with Visual Studio or MSBuild

Open `areg-sdk-demo.sln` and build, or from a *Developer Command Prompt*:

```powershell
msbuild /m /p:Configuration=Release /p:Platform=x64 areg-sdk-demo.sln
```

No submodule, no environment variable and no extra step is needed.

### How it works

The solution contains a small project, **`areg-sdk`** ([thirdparty/areg-sdk.vcxproj](./thirdparty/areg-sdk.vcxproj)), that every demo depends on. When it builds, it:

1. clones Areg SDK into `thirdparty\areg-sdk` if it is not there yet (`git clone --depth 1`);
2. builds the Areg SDK framework projects from that clone, with the configuration and platform of the solution: `areg`, `aregextend`, `areglogger`, `aregsqlite3`, `mtrouter`, `logcollector` and `logobserver`. The examples, unit tests and benchmarks of Areg SDK are not built.

```text
areg-sdk  ──►  dummy (code generation)  ──►  NN_generated  ──►  demo executables
   │
   └─ clones and builds the Areg SDK framework in thirdparty\areg-sdk
```

The demo projects take their settings from [conf/msvc](./conf/msvc/), a copy of the Areg SDK `conf/msvc` files kept in this repository, so that Visual Studio can load every project before Areg SDK is cloned. The framework itself is built with the `conf/msvc` files of the clone. When you move to a newer Areg SDK, refresh the copy from `thirdparty/areg-sdk/conf/msvc`.

The framework sources are not listed in the Solution Explorer, but their headers are on the include path, so IntelliSense, *Go To Definition* and debugging work as usual.

> [!NOTE]
> Until the first build has cloned Areg SDK, IntelliSense underlines the Areg headers because they do not exist yet. After that build, use *Project → Rescan Solution* if the marks stay.

### Settings in `msvc_setup.props`

| Property | Default | Meaning |
|---|---|---|
| `AregSdkRoot` | `$(SolutionDir)thirdparty\areg-sdk\` | Where the Areg SDK clone is |
| `AregSdkGitUrl` | `https://github.com/aregtech/areg-sdk.git` | Repository to clone; a local path such as `C:\projects\areg-sdk` works too |
| `AregSdkGitTag` | `master` | Branch or tag to clone, for example `v2.0.0` |
| `AregSdkUpdate` | `0` | `1` pulls the latest commits of `AregSdkGitTag` into the existing clone |
| `AregOutputRoot` | `$(SolutionDir)product\` | Root of the build outputs and generated code |
| `AregLogs` | `1` | `0` compiles without logging |

Every property can also be passed on the command line, for example:

```powershell
# Update the existing clone, then build
msbuild /m /p:AregSdkUpdate=1 areg-sdk-demo.sln

# Build without logs
msbuild /m /p:Configuration=Release /p:Platform=Win32 /p:AregLogs=0 areg-sdk-demo.sln

# Use an Areg SDK tree that is already on disk instead of the clone
msbuild /m /p:AregSdkRoot=C:\projects\areg-sdk\ /p:AregConfigDir=%CD%\conf\msvc\ areg-sdk-demo.sln
```

> [!IMPORTANT]
> When `AregSdkRoot` is passed on the command line, the projects do not read `msvc_setup.props`, so pass `AregConfigDir` (the demo `conf\msvc` folder) with it, as above. To use a local tree in Visual Studio, set `AregSdkRoot` in `msvc_setup.props` instead.

To switch to another branch or tag, change `AregSdkGitTag` and delete `thirdparty\areg-sdk`: the next build clones it again.

The binaries are written to `product\build\windows-<toolset>-<arch>-<config>\bin`, for example `product\build\windows-vc143-x86-64-release\bin`.

> [!NOTE]
> `20_winchat` is an MFC application. Install the **C++ MFC** component of Visual Studio to build it; the CMake build skips it automatically when MFC is missing.

---

## Run the Demos

The demos marked 🧵 run in one process. The demos marked 🚀 are made of several processes and need the **Multi-Target Router** `mtrouter`, which is built together with them:

```powershell
cd product\build\windows-vc143-x86-64-release\bin      # CMake: build/bin, or build/bin/Release with Visual Studio
start mtrouter.exe
start 15_pubservice.exe
start 15_pubclient.exe
```

Each demo has a `ReadMe.md` that explains what it shows and how to run it.

---

## Use It in Your Own Project

**CMake:** copy the `FetchContent` block of [CMakeLists.txt](./CMakeLists.txt) after your `project()` call, then declare targets with the Areg functions:

```cmake
addServiceInterface(my_generated src/services/MyService.siml)
addExecutable(my_app my_generated src/main.cpp)
```

**Visual Studio:**

1. Copy `msvc_setup.props` and the `conf\msvc` folder into your solution directory, and `thirdparty\areg-sdk.vcxproj` into a `thirdparty` folder beside them.
2. Add `thirdparty\areg-sdk.vcxproj` to the solution, and add `thirdparty/areg-sdk/` to `.gitignore`.
3. In each of your projects, import `$(SolutionDir)msvc_setup.props` and `$(AregConfigDir)compile.props` / `project.props` the way the demo projects do, and make the project depend on `areg-sdk` (*Build Dependencies → Project Dependencies*).
4. For service interfaces, call the code generator from a pre-build step the way [demo/demo_generate.bat](./demo/demo_generate.bat) does.

More details: [Integrating with CMake](https://github.com/aregtech/areg-sdk/blob/master/docs/wiki/02b-cmake-integrate.md) and [Integrating with Visual Studio](https://github.com/aregtech/areg-sdk/blob/master/docs/wiki/02c-msvc-integrate.md).

---

## Cross-Compilation

The [toolchains](./toolchains/) folder has toolchain files for GCC and Clang on Linux (x86, x64, ARM, AArch64), Clang on macOS, and MSVC and clang-cl on Windows:

```bash
cmake -B ./build -DCMAKE_TOOLCHAIN_FILE=./toolchains/gnu-linux-arm64.cmake
cmake --build ./build -j
```

---

## Demo Applications

The demos are in [demo](./demo/), adapted from the [Areg SDK examples](https://github.com/aregtech/areg-sdk/tree/master/examples) as if they were written as an independent project.

| Demo | Type | Shows |
|---|---|---|
| [01_minimalrpc](./demo/01_minimalrpc/) | 🧵 Multithreading | Minimal thread-to-thread RPC with auto-discovery |
| [02_minimalipc](./demo/02_minimalipc/) | 🚀 Multiprocessing | Minimal inter-process communication via `mtrouter` |
| [03_helloservice](./demo/03_helloservice/) | 🚀 Multiprocessing | One service in one thread, two threads or two processes |
| [07_logging](./demo/07_logging/) | 🧵 Multithreading | Method call tracing and message logging |
| [08_timer](./demo/08_timer/) | 🧵 Multithreading | One-shot, periodic and continuous timers |
| [13_locsvc](./demo/13_locsvc/) | 🧵 Multithreading | A local service provider and consumer in one process |
| [15_pubsvc](./demo/15_pubsvc/) | 🚀 Multiprocessing | A public service provider and consumer in separate processes |
| [19_pubfsm](./demo/19_pubfsm/) | 🚀 Multiprocessing | A generated finite state machine controlling a public service |
| [20_winchat](./demo/20_winchat/) | 🚀 Multiprocessing | A Windows MFC chat with fault-tolerant public services |
| [22_pubwatchdog](./demo/22_pubwatchdog/) | 🚀 Multiprocessing | The watchdog restarting a stuck service thread |
| [24_pubunblock](./demo/24_pubunblock/) | 🚀 Multiprocessing | Manually unblocking requests to answer them later |
| [26_pubsubmix](./demo/26_pubsubmix/) | 🚀 Multiprocessing | Publish / subscribe mixed across threads and processes |
| [28_stlsync](./demo/28_stlsync/) | 🧵 Multithreading | Areg synchronization events with STL threads |

---

## Contributing

Contributions are welcome: new demos, build configurations or CI workflows. Fork the repository, make the change, check that it builds with CMake and with Visual Studio, and open a pull request.

---

## License

[MIT License](./LICENSE). Bugs and feature requests: [Issues](https://github.com/aregtech/areg-sdk-demo/issues).
