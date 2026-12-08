@REM NOTICE: Keep synchronized with test_core.sh

setlocal enableextensions
if errorlevel 1 echo Unable to enable extensions

mcpl-config --help
if %errorlevel% neq 0 exit /b %errorlevel%

mcpl-config -s
if %errorlevel% neq 0 exit /b %errorlevel%

for /f "usebackq delims=" %%i in (`mcpl-config --show libpath`) do set "MCPL_LIBPATH=%%i"
if not exist "%MCPL_LIBPATH%" (echo Missing libpath: "%MCPL_LIBPATH%" & exit /b 1)

for /f "usebackq delims=" %%i in (`mcpl-config --show shlibpath`) do set "MCPL_SHLIBPATH=%%i"
if not exist "%MCPL_SHLIBPATH%" (echo Missing shlibpath: "%MCPL_SHLIBPATH%" & exit /b 1)

@REM The shared library must be found via PATH (Windows has no RPATH), and the
@REM first one found must be the one mcpl-config reports:
for %%f in ("%MCPL_SHLIBPATH%") do set "MCPL_SHLIBNAME=%%~nxf"
set "MCPL_SHLIB_INPATH="
for /f "usebackq delims=" %%i in (`where "$PATH:%MCPL_SHLIBNAME%"`) do if not defined MCPL_SHLIB_INPATH set "MCPL_SHLIB_INPATH=%%i"
if not defined MCPL_SHLIB_INPATH (echo %MCPL_SHLIBNAME% is not found via PATH & exit /b 1)
for %%a in ("%MCPL_SHLIB_INPATH%") do for %%b in ("%MCPL_SHLIBPATH%") do if /i not "%%~fa"=="%%~fb" (echo First %MCPL_SHLIBNAME% in PATH is "%%~fa", not "%%~fb" & exit /b 1)

for /f "usebackq delims=" %%i in (`mcpl-config --show includedir`) do set "MCPL_INCDIR=%%i"
if not exist "%MCPL_INCDIR%\mcpl.h" (echo Missing mcpl.h in "%MCPL_INCDIR%" & exit /b 1)

cmake --find-package -DNAME=MCPL -DCOMPILER_ID=GNU -DLANGUAGE=CXX -DMODE=EXIST
if %errorlevel% neq 0 exit /b %errorlevel%

if not exist "src\examples\downstream_cmake\CMakeLists.txt" (echo Missing downstream_cmake example & exit /b 1)

cmake ^
    -S src\examples\downstream_cmake ^
    -B build_ds ^
    %CMAKE_ARGS% ^
    -DCMAKE_BUILD_TYPE=Release ^
    -DCMAKE_INSTALL_PREFIX=%CD%\install_ds
if %errorlevel% neq 0 exit /b %errorlevel%

cmake --build build_ds --config Release
if %errorlevel% neq 0 exit /b %errorlevel%

cmake --install build_ds --config Release
if %errorlevel% neq 0 exit /b %errorlevel%

if not exist "install_ds\bin\testapp.exe" (echo Missing testapp.exe & exit /b 1)

install_ds\bin\testapp.exe src\examples\example.mcpl
if %errorlevel% neq 0 exit /b %errorlevel%

@REM Check the variables provided by find_package(MCPL):
if not exist "src\devel\misc\test_cmakevars\CMakeLists.txt" (echo Missing test_cmakevars & exit /b 1)
cmake -S src\devel\misc\test_cmakevars -B build_cmakevars %CMAKE_ARGS%
if %errorlevel% neq 0 exit /b %errorlevel%
