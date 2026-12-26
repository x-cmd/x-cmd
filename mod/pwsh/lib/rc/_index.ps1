function which {
    param(
        [Parameter(Mandatory=$true)]
        [string]$command
    )

    $cmd = Get-Command $command -ErrorAction SilentlyContinue
    if ($cmd) {
        Write-Output $cmd.Source
    } else {
        Write-Host "$command not found"
    }

    # Consider introducing alias
}

# introduce type command

# alias

# writing an equivent powershell function for touch
function touch(){
    param(
        [Parameter(Mandatory=$true)]
        [string]$file
    )
    if (Test-Path $file) {
        Set-ItemProperty -Path $file -Name LastAccessTime -Value (Get-Date)
        Set-ItemProperty -Path $file -Name LastWriteTime -Value (Get-Date)
    } else {
        New-Item $file -ItemType File
    }
}

function ___x_cmd____rcpwsh_find_msysbash(){
    $xcmdbash_path = "$HOME\.x-cmd.root\data\git-for-windows\bin\bash.exe"
    $msysbash_paths = @(
        $xcmdbash_path,
        "C:\Program Files\Git\bin\bash.exe",
        "C:\Program Files (x86)\Git\bin\bash.exe",
        "$HOME\AppData\Local\Programs\Git\bin\bash.exe",
        "$HOME\scoop\apps\git\current\bin\bash.exe",
        "C:\scoop\apps\git\current\bin\bash.exe"
    )

    # scoop may live on any drive, so ask scoop itself where it is
    if ($env:GIT_INSTALL_ROOT) {
        $msysbash_paths += "$env:GIT_INSTALL_ROOT\bin\bash.exe"
    }
    if ($env:SCOOP) {
        $msysbash_paths += "$env:SCOOP\apps\git\current\bin\bash.exe"
        $msysbash_paths += "$env:SCOOP\apps\portablegit\current\bin\bash.exe"
    }
    if ($env:SCOOP_GLOBAL) {
        $msysbash_paths += "$env:SCOOP_GLOBAL\apps\git\current\bin\bash.exe"
        $msysbash_paths += "$env:SCOOP_GLOBAL\apps\portablegit\current\bin\bash.exe"
    }

    foreach ($msysbash_path in $msysbash_paths) {
        if (Test-Path $msysbash_path -PathType Leaf) {
            return $msysbash_path
        }
    }

    return ""
}

function ___x_cmd____rcpwsh_get_msysbash(){
    param(
        [Parameter(Mandatory=$false)]
        [switch]$ProbeOnly
    )

    if ($env:___X_CMD_RCPWSH_MSYSBASH_PATH) {
        return $env:___X_CMD_RCPWSH_MSYSBASH_PATH
    }

    $msysbash_path = ___x_cmd____rcpwsh_find_msysbash
    if ($msysbash_path) {
        $env:___X_CMD_RCPWSH_MSYSBASH_PATH = $msysbash_path
        return $msysbash_path
    }

    if ($ProbeOnly) { return "" }

    $xbatfile = "$HOME\x-cmd.bat"
    if (-not (Test-Path $xbatfile -PathType Leaf)) {
        $xbaturl = "https://get.x-cmd.com/x-cmd.bat"
        Write-Host "- I|x: Download the x-cmd.bat script file from '$xbaturl' to '$xbatfile'"
        Invoke-WebRequest -Uri "$xbaturl" -OutFile "$xbatfile"
    }
    & $xbatfile "$HOME\.x-cmd.root\bin\x" pwsh --setup *>&1 | ForEach-Object { Write-Host $_ }

    # Probe again: x-cmd.bat may have found an existing shell (e.g. the one
    # scoop installed) and skipped installing its own git-for-windows, so
    # ~/.x-cmd.root/data/git-for-windows/bin/bash.exe may not exist at all.
    $msysbash_path = ___x_cmd____rcpwsh_find_msysbash

    $env:___X_CMD_RCPWSH_MSYSBASH_PATH = $msysbash_path
    return $msysbash_path
}

function msysbash(){
    param(
        [Parameter(Mandatory=$true)]
        [string]$command,
        [Parameter(Mandatory=$false)]
        [string[]]$args
    )

    $msysbash_path = ___x_cmd____rcpwsh_get_msysbash
    if ([string]::IsNullOrEmpty($msysbash_path) -or -not (Test-Path $msysbash_path)) {
        Write-Error "Fail to locate msysbash -> $msysbash_path"
    } else {
        & $msysbash_path "$command" @args
    }
}

function ___x_cmd___rcpwsh_time {
    param (
        [Parameter(Mandatory=$true)]
        [string]$command,
        [Parameter(Mandatory=$false)]
        [int]$num = 10
    )

    $times = @()
    Write-Host "- I|x: Executing command -> '$command'"
    for ($i = 1; $i -le $num; $i++) {
        $executionTime = Measure-Command {
            Invoke-Expression $command | Out-Null
        }
        Write-Host "- I|x: Run $i - $executionTime"
        $times += $executionTime.TotalMilliseconds
    }

    $averageTime = ($times | Measure-Object -Average).Average
    Write-Output "- I|x: Average execution time over $num runs - $averageTime ms"
}

function ___x_cmd___rcpwsh_path_win_to_linux(){
    param(
        [string]$ps_fp
    )

    if ($ps_fp -match '^[A-Za-z]:') {
        $ls_fp = $ps_fp -replace '\\', '/'
        $ls_fp = "/" + $ls_fp.Substring(0, 1).ToLower() + $ls_fp.Substring(2)
    } elseif ($ps_fp -match '(\\\\wsl\.localhost\\[^\\]*)(\\.*)') {
        $env:___X_CMD_RCPWSH_WSL_DISTRO_PATH = $matches[1]
        $ls_fp = $matches[2] -replace '\\', '/'
    } else {
        $ls_fp = $ps_fp -replace '\\', '/'
    }

    return $ls_fp
}

function ___x_cmd___rcpwsh_path_linux_to_win(){
    param(
        [string]$ls_fp
    )

    if ($env:___X_CMD_RCPWSH_WSL_DISTRO_PATH) {
        $ps_fp = $ls_fp -replace '/', '\'
        if (-not ($ps_fp -match '(\\\\wsl\.localhost\\[^\\]*)(\\.*)')) {
            $ps_fp = $env:___X_CMD_RCPWSH_WSL_DISTRO_PATH + $ps_fp
        }
    } elseif ($ls_fp -match '^/([A-Za-z])/(.*)$') {
        $ps_fp = $matches[2] -replace '/', '\'
        $ps_fp = $matches[1].ToLower() + ":\" + $ps_fp
    } else {
        $ps_fp = $ls_fp -replace '/', '\'
    }

    return $ps_fp
}

function ___x_cmd___rcpwsh_addp_prepend(){
    $env:Path = $args[0] + ";$env:Path"
}

function ___x_cmd___rcpwsh_addp_append(){
    $env:Path = "$env:Path;" + $args[0]
}

function ___x_cmd___rcpwsh_addpifd(){
    if (Test-Path $args[0] -PathType Container){
        ___x_cmd___rcpwsh_addp_prepend $args[0]
    }
}

function ___x_cmd___rcpwsh_addpifh(){
    if (Get-Command $args[0] -ErrorAction SilentlyContinue){
        ___x_cmd___rcpwsh_addp_prepend $args[1]
    }
}

function ___x_cmd___rcpwsh_addpython(){
    ___x_cmd___rcpwsh_addpifh  python   "$HOME\.local\bin"

    $singleton_fp = "$HOME\.x-cmd.root\local\data\pkg\sphere\X\.x-cmd\singleton\python"
    if (Test-Path $singleton_fp -PathType Leaf){
        $tgtdir = "$HOME\.x-cmd.root\local\data\pkg\sphere\X\$((Get-Content -Path $singleton_fp))"
        if ($env:OS -eq "Windows_NT") {
            $binpath = "$tgtdir\Scripts"
        } else {
            $binpath = "$tgtdir\bin"
        }
        ___x_cmd___rcpwsh_addpifd   $binpath
    }
}

if (Test-Path "$HOME\.x-cmd.root\boot\pixi" -PathType Leaf){
    ___x_cmd___rcpwsh_addp_append   "$HOME\.pixi\bin"
}

___x_cmd___rcpwsh_addp_prepend      "$HOME\.x-cmd.root\bin"
___x_cmd___rcpwsh_addp_prepend      "$HOME\.x-cmd.root\local\data\pkg\sphere\X\l\j\h\bin"

___x_cmd___rcpwsh_addpifd           "$HOME\.cargo\bin"
___x_cmd___rcpwsh_addpifh  go       "$HOME\go\bin"
___x_cmd___rcpwsh_addpifh  deno     "$HOME\.deno\bin"
___x_cmd___rcpwsh_addpifh  bun      "$HOME\.bun\bin"
___x_cmd___rcpwsh_addpifh  npm      "$HOME\.npm\bin"
___x_cmd___rcpwsh_addpython

try {
    $___x_cmd_pwsh_bash_fp = ___x_cmd____rcpwsh_get_msysbash -ProbeOnly
    $Global:___X_CMD_RCPWSH_MSYSBASH = $___x_cmd_pwsh_bash_fp
    if (-not [string]::IsNullOrEmpty($___x_cmd_pwsh_bash_fp) -and (Test-Path $___x_cmd_pwsh_bash_fp -PathType Leaf)) {
        ___x_cmd___rcpwsh_addp_append (Split-Path -Parent $___x_cmd_pwsh_bash_fp)
    }
} catch {}


$env:___X_CMD_CD_RELM_0 = ___x_cmd___rcpwsh_path_win_to_linux $(Get-Location).Path
$env:OLDPWD = $env:___X_CMD_CD_RELM_0
# Using gitbash
# We cannot use WSL here.
function ___x_cmd(){
    $env:___X_CMD_REAL_CALLER_SHELL = $Global:___X_CMD_REAL_CALLER_SHELL
    $env:___X_CMD_XBINEXP_FP = "$HOME\.x-cmd.root\local\data\xbinexp\pwsh\$($PID)_$((Get-Random ))"

    if ($env:OLDPWD) {
        $env:___X_CMD_XBINEXP_INITENV_OLDPWD = ___x_cmd___rcpwsh_path_win_to_linux $env:OLDPWD
    } else {
        $env:___X_CMD_XBINEXP_INITENV_OLDPWD = ___x_cmd___rcpwsh_path_win_to_linux $(Get-Location).Path
    }

    $Global:___X_CMD_XBINEXP_EVAL = ""
    msysbash -command "$HOME\.x-cmd.root\bin\___x_cmdexe_exp" $args


    if (Test-Path $env:___X_CMD_XBINEXP_FP -PathType Container) {
        Get-ChildItem -Path $env:___X_CMD_XBINEXP_FP -File | ForEach-Object {
            $varname = $_.Name -replace '^[^_]+_', ''
            $varval = Get-Content -Path $_.FullName
            if ($varname -eq "PWD") {
                $varval = ___x_cmd___rcpwsh_path_linux_to_win $varval
                $env:OLDPWD = $(Get-Location).Path
                Set-Location $varval
            } else {
                Write-Debug "Set variable -> `$Global:$varname"
                Set-Variable -Name $varname -Value $varval -Scope Global
            }
        }
        Remove-Item -Path $env:___X_CMD_XBINEXP_FP -Recurse -Force
    }

    if ($Global:___X_CMD_XBINEXP_EVAL) {
        $data = $Global:___X_CMD_XBINEXP_EVAL
        $Global:___X_CMD_XBINEXP_EVAL = ""
        Write-Host "===================
>>>  $data

-------------------"
        Invoke-Expression $data
        Write-Host "==================="
    }
    Remove-Item env:___X_CMD_XBINEXP_FP
    $tmpval = $env:___X_CMD_REAL_CALLER_SHELL
    Remove-Item env:___X_CMD_REAL_CALLER_SHELL
    $Global:___X_CMD_REAL_CALLER_SHELL = $tmpval
}

function ___x_cmd_cd {
    $original_oldpwd = $env:OLDPWD
    $original_dir = $(Get-Location).Path
    if ($args.Count -le 1) {
        if ( $args[0] -eq "-" ){
            ___x_cmd cd $( ___x_cmd___rcpwsh_path_win_to_linux $env:OLDPWD )
        } elseif (-not [string]::IsNullOrWhiteSpace($args[0]) -and (Test-Path $args[0] -PathType Container)){
            $env:OLDPWD = $original_dir
            Set-Location $args[0]
            ___x_cmd cd --history top $( ___x_cmd___rcpwsh_path_win_to_linux $original_dir )
            ___x_cmd cd --history top $( ___x_cmd___rcpwsh_path_win_to_linux $(Get-Location).Path )
        } else {
            ___x_cmd cd @args
        }
        return
    }
    if ( $args[0] -eq "-" ){
        ___x_cmd cd $( ___x_cmd___rcpwsh_path_win_to_linux $env:OLDPWD )
        $args = $args[1..($args.Count - 1)]
    } else {
        switch -Regex ($args[0]) {
            "^-b$|^-f$" {
                ___x_cmd cd $args[0] $args[1]
                if (-not $?) { return $LASTEXITCODE }
                if ($args.Count -gt 2) { $args = $args[2..($args.Count - 1)] } else { $args = @() }
            }
            "^-.*" {
                ___x_cmd cd @args
                return $LASTEXITCODE
            }
            default {
                ___x_cmd cd $args[0]
                if (-not $?) { return $LASTEXITCODE }
                $args = $args[1..($args.Count - 1)]
            }
        }
    }

    if ($args.Count -gt 0) {
        if ($args[0] -eq "-" -or $args[0] -eq "--") {
            $args = $args[1..($args.Count - 1)]
        }
        if ($args.Count -eq 0) { return 0 }

        Write-Host "- I|cd: Change the directory [$(Get-Location).Path] to execute -> '" ($args -join ' ') "'"
        Invoke-Expression ($args -join ' ')
        Set-Location -Path $original_dir
        $env:OLDPWD = $original_oldpwd
    }
}

function x(){
    if ($args[0] -eq "cd"){
        if ($args.Count -gt 1) {
            $args = $args[1..($args.Count - 1)]
        } else {
            $args = @()
        }
        ___x_cmd_cd @args
        return
    }
    ___x_cmd @args
}

function wslr(){
    wsl ___x_cmdexe command @args
}

function wslx(){
    wsl ___x_cmdexe @args
}

if (-not $IsInteractive) {
    $IsInteractive = $true

    try {
        $null = $Host.UI.RawUI
    } catch {
        $IsInteractive = $false
    }

    if ($PSVersionTable.ContainsKey("Interactive")) {
        $IsInteractive = $PSVersionTable["Interactive"]
    }
}

if (-not $IsInteractive) {
    $env:___X_CMD_RUNMODE = 0
    $env:___X_CMD_THEME_RELOAD_DISABLE = 1
} else {
    $env:___X_CMD_RUNMODE = 9
    $env:___X_CMD_THEME_RELOAD_DISABLE = ""
    $Global:___X_CMD_REAL_CALLER_SHELL = "powershell"

    if (-not (Test-Path "$HOME\.x-cmd.root\boot\alias\co.disable" -PathType Leaf)) {
        function co(){
            ___x_cmd co --exec @args
        }
    }
    if (-not (Test-Path "$HOME\.x-cmd.root\boot\alias\coco.disable" -PathType Leaf)) {
        function coco(){
            ___x_cmd coco --exec @args
        }
    }
    if (Test-Path "$HOME\.x-cmd.root\local\cache\shortcut\compile\shortcut.ps1" -PathType Leaf) {
        try {
            . "$HOME\.x-cmd.root\local\cache\shortcut\compile\shortcut.ps1"
        } catch {
            Write-Host "- E|x: Failed to load shortcut.ps1"
        }
    }

    if (Test-Path "$HOME\.x-cmd.root\local\cfg\theme\use\powershell\default.ps1" -PathType Leaf) {
        try {
            . "$HOME\.x-cmd.root\local\cfg\theme\use\powershell\default.ps1"
        } catch {
            Write-Host "- E|x: Failed to load the default theme configuration"
        }
    }

    if ($env:___X_CMD_ADVISE_ACTIVATION_ON_NON_POSIX_SHELL -ne "0") {
        $___x_cmd_advise_bootcode_fp = "$HOME\.x-cmd.root\local\cache\advise\bootcode\v0.0.0.ps1"
        $___x_cmd_advise_bootcode_loaded = $false
        if (Test-Path $___x_cmd_advise_bootcode_fp -PathType Leaf) {
            try {
                . $___x_cmd_advise_bootcode_fp
                $___x_cmd_advise_bootcode_loaded = $true
            } catch {
                Write-Host "- E|x: Failed to load the cached advise completion code, regenerating ..."
            }
        }

        if (-not $___x_cmd_advise_bootcode_loaded) {
            try {
                New-Item -ItemType Directory -Force (Split-Path -Parent $___x_cmd_advise_bootcode_fp) | Out-Null
                x advise complete pwsh code | Out-File -Encoding utf8 $___x_cmd_advise_bootcode_fp
                . $___x_cmd_advise_bootcode_fp
            } catch {
                Write-Host "- E|x: Failed to generate or load the advise completion code"
            }
        }

        if (Test-Path "$HOME\.x-cmd.root\local\cache\advise\addon\complete.ps1" -PathType Leaf) {
            try {
                . "$HOME\.x-cmd.root\local\cache\advise\addon\complete.ps1"
            } catch {
                Write-Host "- E|x: Failed to load the complete code"
            }
        }
    }
}
