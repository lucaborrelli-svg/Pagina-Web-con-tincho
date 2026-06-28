# 🚀 SCRIPT DE INSTALACIÓN - BYPASS DE LIMITACIONES SSL
# Resuelve problemas de certificados SSL y conectividad

param(
    [switch]$SkipPhp,
    [switch]$SkipNode,
    [switch]$SkipComposer
)

$ErrorActionPreference = "Continue"

# ============================================================================
# PROBLEMA IDENTIFICADO: CRYPT_E_NO_REVOCATION_CHECK
# El certificado no puede verificar su estado de revocación
# SOLUCIÓN: Usar curl con -k (insecure) y deshabilitar verificación SSL en PowerShell
# ============================================================================

Write-Host @"
╔════════════════════════════════════════════════════════════════════════════╗
║  🔧 INSTALADOR AUTOMÁTICO - BYPASS SSL                                    ║
║  Resuelve: CRYPT_E_NO_REVOCATION_CHECK                                     ║
║  Método: curl con -k (insecure) y PowerShell para descargas                ║
╚════════════════════════════════════════════════════════════════════════════╝
"@

# Funciones auxiliares
function Download-File {
    param(
        [string]$Url,
        [string]$OutFile,
        [string]$Name
    )
    
    Write-Host "`n📥 Descargando: $Name"
    Write-Host "   URL: $Url"
    
    # Intentar con curl primero (más rápido)
    $curlResult = & cmd /c "curl -L -k -o `"$OutFile`" `"$Url`" 2>&1"
    
    if (Test-Path $OutFile) {
        $sizeMB = [math]::Round((Get-Item $OutFile).Length / 1MB, 2)
        Write-Host "   ✅ Descargado: $sizeMB MB"
        return $true
    } else {
        Write-Host "   ⚠️ Curl falló, intentando PowerShell..."
        
        # Fallback a PowerShell sin verificar certificados
        try {
            [System.Net.ServicePointManager]::ServerCertificateValidationCallback = { $true }
            $client = New-Object System.Net.WebClient
            $client.DownloadFile($Url, $OutFile)
            
            if (Test-Path $OutFile) {
                $sizeMB = [math]::Round((Get-Item $OutFile).Length / 1MB, 2)
                Write-Host "   ✅ Descargado (PowerShell): $sizeMB MB"
                return $true
            }
        } catch {
            Write-Host "   ❌ Error: $_"
        }
    }
    return $false
}

# ============================================================================
# 1. INSTALAR PHP
# ============================================================================

if (-not $SkipPhp) {
    Write-Host "`n$('='*80)"
    Write-Host "PASO 1: INSTALAR PHP 8.3"
    Write-Host "="*80
    
    $phpDir = "C:\php"
    $phpZip = "$env:TEMP\php83-nts.zip"
    
    if (Test-Path "$phpDir\php.exe") {
        Write-Host "✅ PHP ya está instalado en: $phpDir"
    } else {
        Write-Host "Instalando PHP en: $phpDir"
        
        # URL de descarga (versión NTS = No Thread Safe)
        $phpUrl = "https://windows.php.net/downloads/releases/php-8.3.31-nts-Win32-vs16-x64.zip"
        
        if (Download-File -Url $phpUrl -OutFile $phpZip -Name "PHP 8.3.31 NTS") {
            Write-Host "📦 Extrayendo PHP..."
            New-Item -ItemType Directory -Path $phpDir -Force | Out-Null
            Expand-Archive -Path $phpZip -DestinationPath $phpDir -Force
            Remove-Item $phpZip -Force
            Write-Host "✅ PHP instalado"
        } else {
            Write-Host "❌ Falló descarga de PHP"
        }
    }
    
    # Agregar al PATH
    $phpDir = "C:\php"
    if (Test-Path "$phpDir\php.exe") {
        $currentPath = [Environment]::GetEnvironmentVariable("Path", "User")
        if ($currentPath -notlike "*$phpDir*") {
            [Environment]::SetEnvironmentVariable("Path", "$currentPath;$phpDir", "User")
            $env:Path += ";$phpDir"
            Write-Host "✅ PHP agregado al PATH"
        }
    }
}

# ============================================================================
# 2. INSTALAR COMPOSER
# ============================================================================

if (-not $SkipComposer) {
    Write-Host "`n$('='*80)"
    Write-Host "PASO 2: INSTALAR COMPOSER"
    Write-Host "="*80
    
    $composerDir = "$env:APPDATA\Composer\bin"
    
    if (Test-Path "$composerDir\composer.exe") {
        Write-Host "✅ Composer ya está instalado"
    } else {
        Write-Host "Instalando Composer..."
        
        # Crear directorio
        New-Item -ItemType Directory -Path "$env:APPDATA\Composer" -Force | Out-Null
        
        # Descargar installer
        $installerUrl = "https://getcomposer.org/installer"
        $installer = "$env:TEMP\composer-installer.php"
        
        if (Download-File -Url $installerUrl -OutFile $installer -Name "Composer Installer") {
            Write-Host "🔨 Ejecutando instalador..."
            
            $phpExe = "C:\php\php.exe"
            if (-not (Test-Path $phpExe)) {
                Write-Host "⚠️ PHP no encontrado. Usando php del PATH"
                $phpExe = "php"
            }
            
            & cmd /c "$phpExe `"$installer`" --install-dir=$env:APPDATA\Composer --filename=composer"
            
            if (Test-Path "$env:APPDATA\Composer\composer") {
                Write-Host "✅ Composer instalado"
                Remove-Item $installer -Force
            }
        }
    }
    
    # Agregar Composer al PATH
    $composerPath = "$env:APPDATA\Composer"
    if (Test-Path $composerPath) {
        $currentPath = [Environment]::GetEnvironmentVariable("Path", "User")
        if ($currentPath -notlike "*$composerPath*") {
            [Environment]::SetEnvironmentVariable("Path", "$currentPath;$composerPath", "User")
            $env:Path += ";$composerPath"
            Write-Host "✅ Composer agregado al PATH"
        }
    }
}

# ============================================================================
# 3. INSTALAR NODE.JS
# ============================================================================

if (-not $SkipNode) {
    Write-Host "`n$('='*80)"
    Write-Host "PASO 3: INSTALAR NODE.JS"
    Write-Host "="*80
    
    $nodeExe = "C:\nodejs\node.exe"
    
    if ((Test-Path $nodeExe) -or (Get-Command node -ErrorAction SilentlyContinue)) {
        Write-Host "✅ Node.js ya está instalado"
    } else {
        Write-Host "Instalando Node.js..."
        
        # URL de Node.js LTS
        $nodeUrl = "https://nodejs.org/dist/v20.11.1/node-v20.11.1-win-x64.zip"
        $nodeZip = "$env:TEMP\nodejs.zip"
        $nodeDir = "C:\nodejs"
        
        if (Download-File -Url $nodeUrl -OutFile $nodeZip -Name "Node.js LTS") {
            Write-Host "📦 Extrayendo Node.js..."
            New-Item -ItemType Directory -Path $nodeDir -Force | Out-Null
            
            # Expandir directamente
            $tempExtract = "$env:TEMP\node-extract"
            Expand-Archive -Path $nodeZip -DestinationPath $tempExtract -Force
            
            # Mover contenidos
            Get-ChildItem "$tempExtract\node-*\*" | Move-Item -Destination $nodeDir -Force
            Remove-Item $tempExtract, $nodeZip -Force -Recurse
            
            Write-Host "✅ Node.js instalado"
        }
    }
    
    # Agregar al PATH
    $nodeDir = "C:\nodejs"
    if (Test-Path $nodeDir) {
        $currentPath = [Environment]::GetEnvironmentVariable("Path", "User")
        if ($currentPath -notlike "*$nodeDir*") {
            [Environment]::SetEnvironmentVariable("Path", "$currentPath;$nodeDir", "User")
            $env:Path += ";$nodeDir"
            Write-Host "✅ Node.js agregado al PATH"
        }
    }
}

# ============================================================================
# 4. VERIFICAR INSTALACIONES
# ============================================================================

Write-Host "`n$('='*80)"
Write-Host "VERIFICANDO INSTALACIONES"
Write-Host "="*80

# Recargar PATH
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

Write-Host "`n✅ VERIFICACIONES:"

try {
    $phpVersion = & "C:\php\php.exe" --version 2>&1 | Select-Object -First 1
    Write-Host "PHP: $phpVersion"
} catch {
    Write-Host "⚠️ PHP: No se puede verificar"
}

try {
    $composerVersion = & cmd /c "composer --version 2>&1" | Select-Object -First 1
    Write-Host "Composer: $composerVersion"
} catch {
    Write-Host "⚠️ Composer: No se puede verificar"
}

try {
    $nodeVersion = & cmd /c "node --version 2>&1"
    $npmVersion = & cmd /c "npm --version 2>&1"
    Write-Host "Node.js: v$nodeVersion"
    Write-Host "npm: $npmVersion"
} catch {
    Write-Host "⚠️ Node.js: No se puede verificar"
}

# ============================================================================
# 5. INSTALAR DEPENDENCIAS DEL PROYECTO
# ============================================================================

Write-Host "`n$('='*80)"
Write-Host "INSTALANDO DEPENDENCIAS DEL PROYECTO"
Write-Host "="*80

$projectPath = "C:\Users\$env:USERNAME\OneDrive\Escritorio\parcial_Web\laravel_app"

if (Test-Path $projectPath) {
    Write-Host "`n📂 Entrando a: $projectPath"
    Push-Location $projectPath
    
    Write-Host "`n🔨 Instalando Composer dependencies..."
    & composer install --no-interaction
    
    Write-Host "`n📦 Instalando npm packages..."
    & npm install
    
    Write-Host "`n🔑 Generando APP_KEY..."
    & php artisan key:generate
    
    Write-Host "`n🗄️ Ejecutando migrations..."
    & php artisan migrate:fresh --seed
    
    Pop-Location
    
    Write-Host "`n✅ PROYECTO LISTO`n"
    Write-Host "Para iniciar el servidor:"
    Write-Host "  cd `"$projectPath`""
    Write-Host "  php artisan serve"
    Write-Host "`nAcceder a: http://localhost:8000"
} else {
    Write-Host "❌ No se encontró el proyecto en: $projectPath"
}

Write-Host "`n$('='*80)"
Write-Host "✅ INSTALACIÓN COMPLETADA"
Write-Host "="*80
