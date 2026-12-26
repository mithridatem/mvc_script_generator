$ErrorActionPreference = 'Stop'
$root = (Split-Path -Parent $PSScriptRoot).Replace('\', '/')
$work = Join-Path ([System.IO.Path]::GetTempPath()) ("mvc test " + [guid]::NewGuid())
$oldMirror = $env:COMPOSER_MIRROR_PATH_REPOS
$oldHome = $env:COMPOSER_HOME
$oldPath = $env:PATH
$oldBash = $env:MVC_GIT_BASH
New-Item -ItemType Directory -Path $work | Out-Null
Push-Location $work
try {
    $env:COMPOSER_MIRROR_PATH_REPOS = '1'
    $env:COMPOSER_HOME = Join-Path $work 'composer home'
    $env:MVC_GIT_BASH = $null
    composer global config repositories.mvc path "$root" --no-interaction
    if ($LASTEXITCODE -ne 0) { throw 'Composer path repository failed' }
    composer global require 'mithridatem/mvc-script-generator:@dev' --no-interaction --no-progress
    if ($LASTEXITCODE -ne 0) { throw 'Composer global installation failed' }
    $bin = composer global config bin-dir --absolute
    if ($LASTEXITCODE -ne 0) { throw 'Composer bin-dir missing' }
    # Reproduce Windows resolving System32\bash.exe ahead of Git Bash.
    $env:PATH = "$bin;$env:SystemRoot\System32;$oldPath"
    if ((Get-Command mvc).Name -ne 'mvc.bat') { throw 'Expected Composer mvc.bat' }
    $help = mvc --help
    if ($LASTEXITCODE -ne 0 -or !($help -match 'Usage: mvc')) { throw 'mvc --help failed' }

    $target = Join-Path $work 'Mes projets'
    New-Item -ItemType Directory -Path $target | Out-Null
    foreach ($profile in 'basic', 'advanced', 'api-jwt', 'doctrine') {
        $name = 'demo_' + $profile.Replace('-', '_')
        mvc --profile $profile --name $name --target "$target" --db-driver mysql --no-install
        if ($LASTEXITCODE -ne 0) { throw "Failed to generate $profile" }
        $project = Join-Path $target $name
        if (!(Test-Path "$project\public\index.php")) { throw "Missing $profile entry point" }
        if (!(Select-String -Quiet -Path "$project\.env" -Pattern '^DATABASE_DRIVER=mysql$')) {
            throw "Wrong driver for $profile"
        }
        if ($profile -ne 'basic' -and !(Select-String -Quiet -Path "$project\.env" -Pattern '^DATABASE_USERNAME=root
    }
    if (!(Test-Path "$target\demo_doctrine\bin\doctrine")) { throw 'Doctrine console missing' }

    $env:MVC_GIT_BASH = Join-Path $env:ProgramFiles 'Git\bin\bash.exe'
    mvc --name local_demo --profile basic --no-install
    if ($LASTEXITCODE -ne 0 -or !(Test-Path '.\local_demo\composer.json')) { throw 'Default destination failed' }
    mvc --name local_demo --profile basic --no-install
    if ($LASTEXITCODE -ne 2) { throw 'Expected exit code 2 for an existing destination' }
    $env:MVC_GIT_BASH = Join-Path $work 'missing\bash.exe'
    mvc --help
    if ($LASTEXITCODE -ne 1) { throw 'Invalid Git Bash override accepted' }
    $env:MVC_GIT_BASH = $null
    mvc --help
    if ($LASTEXITCODE -ne 0) { throw 'Automatic discovery failed' }
    Write-Output 'PowerShell MVC CLI OK'
} finally {
    Pop-Location
    $env:PATH = $oldPath
    $env:COMPOSER_MIRROR_PATH_REPOS = $oldMirror
    $env:COMPOSER_HOME = $oldHome
    $env:MVC_GIT_BASH = $oldBash
    Remove-Item -LiteralPath $work -Recurse -Force
}
)) {
            throw "Wrong local MySQL user for $profile"
        }
    }
    if (!(Test-Path "$target\demo_doctrine\bin\doctrine")) { throw 'Doctrine console missing' }

    $env:MVC_GIT_BASH = Join-Path $env:ProgramFiles 'Git\bin\bash.exe'
    mvc --name local_demo --profile basic --no-install
    if ($LASTEXITCODE -ne 0 -or !(Test-Path '.\local_demo\composer.json')) { throw 'Default destination failed' }
    mvc --name local_demo --profile basic --no-install
    if ($LASTEXITCODE -ne 2) { throw 'Expected exit code 2 for an existing destination' }
    $env:MVC_GIT_BASH = Join-Path $work 'missing\bash.exe'
    mvc --help
    if ($LASTEXITCODE -ne 1) { throw 'Invalid Git Bash override accepted' }
    $env:MVC_GIT_BASH = $null
    mvc --help
    if ($LASTEXITCODE -ne 0) { throw 'Automatic discovery failed' }
    Write-Output 'PowerShell MVC CLI OK'
} finally {
    Pop-Location
    $env:PATH = $oldPath
    $env:COMPOSER_MIRROR_PATH_REPOS = $oldMirror
    $env:COMPOSER_HOME = $oldHome
    $env:MVC_GIT_BASH = $oldBash
    Remove-Item -LiteralPath $work -Recurse -Force
}
