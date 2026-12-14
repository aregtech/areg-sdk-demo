# dummy

A Visual Studio helper project. Its pre-build step runs [demo_generate.bat](../demo_generate.bat), which calls the Areg SDK code generator (`codegen.jar`) for every `.siml` and `.fsml` document of the demos:

```text
demo_generate.bat "$(AregGenerateDir)." "$(AregSdkRoot)."
```

- The first argument is the folder for the generated code, `$(AregGenerateDir)` of the build configuration.
- The second argument is the Areg SDK root that holds `tools\codegen.jar`, the clone in `thirdparty\areg-sdk` by default.

`dummy` depends on the `areg-sdk` project, which clones Areg SDK before the generator runs. Each `NN_generated` project depends on `dummy` and compiles the generated files.

The CMake build does not need this project: `addServiceInterface` and `addStateMachine` generate the code while CMake configures.
