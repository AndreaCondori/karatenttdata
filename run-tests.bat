@echo off
REM Script para ejecutar tests de Clockify de forma fácil

echo ========================================
echo   CLOCKIFY AUTOMATION TEST RUNNER
echo ========================================
echo.

if "%1"=="" (
    echo Uso: run-tests.bat [opcion]
    echo.
    echo Opciones disponibles:
    echo.
    echo   setup          - Validar configuracion (EJECUTAR PRIMERO)
    echo   smoke          - Tests criticos
    echo   all            - Todos los tests
    echo   create         - Solo crear time entries
    echo   read           - Solo leer time entries
    echo   update         - Solo actualizar time entries
    echo   delete         - Solo eliminar time entries
    echo   data-driven    - Tests parametrizados
    echo   error          - Tests de manejo de errores
    echo.
    goto end
)

setlocal enabledelayedexpansion

if "%1"=="setup" (
    echo Ejecutando: Validacion de configuracion...
    mvn clean test -Dtest=ClockifyRunner -Dkarate.tags=@setup
    goto end
)

if "%1"=="smoke" (
    echo Ejecutando: Tests smoke (criticos)...
    mvn test -Dtest=ClockifyRunner -Dkarate.tags=@smoke
    goto end
)

if "%1"=="all" (
    echo Ejecutando: Todos los tests...
    mvn clean test -Dtest=ClockifyRunner
    goto end
)

if "%1"=="create" (
    echo Ejecutando: Tests de creacion (CREATE)...
    mvn test -Dtest=ClockifyRunner -Dkarate.tags=@create
    goto end
)

if "%1"=="read" (
    echo Ejecutando: Tests de lectura (READ)...
    mvn test -Dtest=ClockifyRunner -Dkarate.tags=@read
    goto end
)

if "%1"=="update" (
    echo Ejecutando: Tests de actualizacion (UPDATE)...
    mvn test -Dtest=ClockifyRunner -Dkarate.tags=@update
    goto end
)

if "%1"=="delete" (
    echo Ejecutando: Tests de eliminacion (DELETE)...
    mvn test -Dtest=ClockifyRunner -Dkarate.tags=@delete
    goto end
)

if "%1"=="data-driven" (
    echo Ejecutando: Tests data-driven...
    mvn test -Dtest=ClockifyRunner -Dkarate.tags=@data-driven
    goto end
)

if "%1"=="error" (
    echo Ejecutando: Tests de manejo de errores...
    mvn test -Dtest=ClockifyRunner -Dkarate.tags=@error-handling
    goto end
)

echo Opcion desconocida: %1
echo Para ver opciones disponibles, ejecuta: run-tests.bat

:end
echo.
echo Los reportes están en: target\karate-reports\karate-summary.html
pause
