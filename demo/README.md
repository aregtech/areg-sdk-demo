# Demos

The demo applications of this repository, adapted from the [Areg SDK examples](https://github.com/aregtech/areg-sdk/tree/master/examples) as if they were written as an independent project that uses [Areg SDK](https://github.com/aregtech/areg-sdk) v2.0.0.

## Build

From the repository root, with CMake:

```bash
cmake -B ./build
cmake --build ./build -j
```

or with MSBuild (or open `areg-sdk-demo.sln` in Visual Studio):

```powershell
msbuild /m /p:Configuration=Release /p:Platform=x64 areg-sdk-demo.sln
```

Both fetch Areg SDK by themselves; see the [root README](../README.md) for the options.

## Adding a Demo

| Build | What to add |
|---|---|
| CMake | A `CMakeLists.txt` in the demo folder that calls `addServiceInterface` / `addStateMachine` with the document path relative to the repository root (`demo/<NN_name>/services/<Doc>.siml`) and `addExecutable` with the sources; then an `include()` line in [CMakeLists.txt](./CMakeLists.txt). |
| Visual Studio | The `.vcxproj` files of the demo in the solution, depending on `areg-sdk` (and on `NN_generated` for a demo with services); the `.siml` / `.fsml` documents in the list of [demo_generate.bat](./demo_generate.bat), and the generated files in the `NN_generated.vcxproj` project. |

Generated headers are included by the document path: `#include "demo/13_locsvc/services/HelloWorldProviderBase.hpp"`.

## List of Demos

🧵 runs in one process. 🚀 needs the Multi-Target Router `mtrouter`, which is built together with the demos.

| Demo | Type | Shows |
|---|---|---|
| [01_minimalrpc](./01_minimalrpc/) | 🧵 Multithreading | Minimal thread-to-thread RPC with auto-discovery |
| [02_minimalipc](./02_minimalipc/) | 🚀 Multiprocessing | Minimal inter-process communication via `mtrouter` |
| [03_helloservice](./03_helloservice/) | 🚀 Multiprocessing | One service in one thread, two threads or two processes |
| [07_logging](./07_logging/) | 🧵 Multithreading | Method call tracing and message logging |
| [08_timer](./08_timer/) | 🧵 Multithreading | One-shot, periodic and continuous timers |
| [13_locsvc](./13_locsvc/) | 🧵 Multithreading | A local service provider and consumer in one process |
| [15_pubsvc](./15_pubsvc/) | 🚀 Multiprocessing | A public service provider and consumer in separate processes |
| [19_pubfsm](./19_pubfsm/) | 🚀 Multiprocessing | A generated finite state machine controlling a public service |
| [20_winchat](./20_winchat/) | 🚀 Multiprocessing | A Windows MFC chat with fault-tolerant public services |
| [22_pubwatchdog](./22_pubwatchdog/) | 🚀 Multiprocessing | The watchdog restarting a stuck service thread |
| [24_pubunblock](./24_pubunblock/) | 🚀 Multiprocessing | Manually unblocking requests to answer them later |
| [26_pubsubmix](./26_pubsubmix/) | 🚀 Multiprocessing | Publish / subscribe mixed across threads and processes |
| [28_stlsync](./28_stlsync/) | 🧵 Multithreading | Areg synchronization events with STL threads |

Each demo has its own `ReadMe.md`.
