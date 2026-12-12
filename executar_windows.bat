@echo off
chcp 65001 >nul
cd /d "%~dp0"

echo ==================================================================
echo   CAMPEONATO DE XADREZ - ACH 2004 - EACH-USP - EXECUTOR WINDOWS
echo ==================================================================
echo.

where java >nul 2>&1
if errorlevel 1 goto :no_java

where javac >nul 2>&1
if errorlevel 1 goto :no_javac

where docker >nul 2>&1
if errorlevel 1 goto :no_docker

echo [1/3] Subindo PostgreSQL via Docker Compose...
docker compose up -d
if errorlevel 1 goto :docker_fail

echo       Aguardando PostgreSQL ficar pronto...
for /L %%i in (1,1,20) do (
    docker exec xadrez_ep3_pg pg_isready -U xadrez_user -d xadrez_db >nul 2>&1
    if not errorlevel 1 goto :pg_pronto
    timeout /t 1 /nobreak >nul
)
goto :pg_pronto

:no_docker
echo [1/3] Docker nao encontrado. Usando PostgreSQL local configurado em DB_URL.
goto :pg_pronto

:docker_fail
echo [AVISO] Nao foi possivel iniciar o Docker.
echo         Certifique-se de que o Docker Desktop esta aberto, ou use PostgreSQL local.
goto :pg_pronto

:pg_pronto
echo [2/3] Compilando codigo Java...
if not exist "out" mkdir out
javac -encoding UTF-8 -cp "lib\postgresql-42.7.4.jar" -d out src\main\java\br\usp\each\xadrez\DatabaseConfig.java src\main\java\br\usp\each\xadrez\XadrezDAO.java src\main\java\br\usp\each\xadrez\Main.java
if errorlevel 1 goto :javac_fail

echo [3/3] Iniciando programa interativo...
echo.
java -Dfile.encoding=UTF-8 -Dsun.stdout.encoding=UTF-8 -Dsun.stderr.encoding=UTF-8 -cp "out;lib\postgresql-42.7.4.jar" br.usp.each.xadrez.Main
goto :fim

:no_java
echo [ERRO] Java JDK nao encontrado no PATH.
echo Instale o JDK 17 ou superior, ou abra o projeto no IntelliJ IDEA.
goto :fim

:no_javac
echo [ERRO] Compilador javac nao encontrado no PATH.
goto :fim

:javac_fail
echo [ERRO] Falha na compilacao Java.
goto :fim

:fim
echo.
pause
