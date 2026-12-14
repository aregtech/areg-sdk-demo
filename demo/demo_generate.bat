@echo off

:: Generates the code of the demo service interface and state machine documents.
:: The first argument is the generate root, '<demo>\product\generate' when not given.
:: The second argument is the Areg SDK root, '<demo>\thirdparty\areg-sdk' when not given.

set DEMO_SOURCES=%~dp0

for %%i in ("%DEMO_SOURCES%..") do set DEMO_ROOT=%%~fi
set AREG_SDK_ROOT=%DEMO_ROOT%\thirdparty\areg-sdk
if not "%~2"=="" set "AREG_SDK_ROOT=%~f2"
set DEMO_PRODUCT=%DEMO_ROOT%\product\generate
if not "%~1"=="" set "DEMO_PRODUCT=%~f1"
set AREG_CODEGEN=%AREG_SDK_ROOT%\tools\codegen.jar
set DEMO_DOCLIST=%DEMO_PRODUCT%\demo_documents.lst

:: '--root'   the project root, imports are resolved against it.
:: '--target' the generate root, each document gets the folder its own path names under it.
:: '--docs'   a file listing the documents, one path per line, all generated in one run.

if not exist "%AREG_CODEGEN%" (
    @echo The code generator '%AREG_CODEGEN%' is missing. Build the 'areg-sdk' project first to fetch areg-sdk.
    exit /b 1
)

@echo Generating service interface files of the Areg SDK demo projects

if not exist "%DEMO_PRODUCT%" mkdir "%DEMO_PRODUCT%"
if exist "%DEMO_DOCLIST%" del /q "%DEMO_DOCLIST%"

:: The documents to generate. Add a demo document here to include it.
for %%d in (
    01_minimalrpc\services\HelloService.siml
    02_minimalipc\services\HelloService.siml
    03_helloservice\services\HelloService.siml
    13_locsvc\services\HelloWorld.siml
    15_pubsvc\services\HelloWorld.siml
    19_pubfsm\services\PowerManager.siml
    19_pubfsm\services\TrafficController.siml
    19_pubfsm\services\TrafficLight.fsml
    20_winchat\services\CentralMessager.siml
    20_winchat\services\ConnectionManager.siml
    20_winchat\services\DirectConnection.siml
    20_winchat\services\DirectMessager.siml
    22_pubwatchdog\services\HelloWatchdog.siml
    24_pubunblock\services\HelloUnblock.siml
    26_pubsubmix\services\PubSubMix.siml
) do >>"%DEMO_DOCLIST%" echo %DEMO_SOURCES%%%d

call java -jar "%AREG_CODEGEN%" --root="%DEMO_ROOT%" --docs="%DEMO_DOCLIST%" --target="%DEMO_PRODUCT%"

:: A refused document reaches the compiler as a missing header. Stop here instead.
if errorlevel 1 (
    @echo Failed to generate the service interface files, the build cannot continue.
    exit /b 1
)

@echo Completed to generate files...
