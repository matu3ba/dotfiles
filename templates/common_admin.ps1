#! Common PowerShell administration operations

#==process_list
#==iis
#==iis_debug
#==iis_usage
#==hyper-v
#==vm_usage
#==wsl
#==drivers
#==snapshots_and_restore
#==sql
#==search

#==process_list
get-process
taskkill
tasklist
wmic process list

#==iis
# RawUrl: Raw URL received by IIS, before any manipulation, for example sending
# it around IIS or your file system with URL rewriting.
# Trace in otlp httpcontext tracer collects URL after IIS processing.

# get all website paths from config file
# ([xml](Get-Content "C:\Windows\System32\inetsrv\config\applicationHost.config")).configuration.'system.applicationHost'.sites.site | ForEach-Object { $s=$_.name; $_.application | Select-Object @{N="Site";E={$s}}, path, @{N="PhysicalPath";E={$_.virtualDirectory.physicalPath}} }

# obtain opentelemetry diagnostics
# 1. D:\logfiles\OTEL_DIAGNOSTICS\OTEL_DIAGNOSTICS.json
# 1.1. add to C:\Windows\System32\inetsrv for logs of all websites apps #[1]
# 1.2. add into Web.config dirs for logs of specific website apps
# 2. ca 10-15s waiting für logs
# 3. remove OTEL_DIAGNOSTICS.json
# refernce
# [1] https://github.com/open-telemetry/opentelemetry-dotnet/issues/1714
# > cat OTEL_DIAGNOSTICS.json
# {
#   "LogDirectory": "D:\\logfiles\\OTEL_DIAGNOSTICS",
#   "FileSize": 32768,
#   "LogLevel": "Informational",
#   "FormatMessage": "true"
# }
# * creates 32MB Datei initialized with NULL, so use special program like zig
# * use flow, notepad++ is known to hang

#dump IIS services
# %SYSTEMROOT%\System32\inetsrv\config
# C:\Windows\System32\inetsrv\config
# administration.config
# applicationHost.config
# redirection.config
# schema/
# Export/
#
# C:\Windows\System32\inetsrv\config\applicationHost.config:
# For schema documentation, see
#     %windir%\system32\inetsrv\config\schema\IIS_schema.xml.
# <configuration>
#   <configSections>
#     <system.applicationHost>
#       <applicationPools>
#         <add name=".NET v4.5 Classic" managedRuntimeVersion="v4.0" managedPipelineMode="Classic" />
#         <add name="FancyDancy" autoStart="true" managedRuntimeVersion="v4.0">
#           <processModel identityType="ApplicationPoolIdentity" loadUserProfile="true" idleTimeout="00:00:00" />
#           <recycling>
#             <periodicRestart time="00:00:00">
#               <schedule>
#                 <clear />
#                 <add value="04:01:00" />
#               </schedule>
#             </periodicRestart>
#           </recycling>
#         </add>
#       </applicationPools>
#
#       <customMetadata />
#
#       <listenerAdapters>
#         <add name="http" />
#       </listenerAdapters>
#
#       <log>
#         <centralBinaryLogFile enabled="true" directory="%SystemDrive%\inetpub\logs\LogFiles" />
#         <centralW3CLogFile enabled="true" directory="%SystemDrive%\inetpub\logs\LogFiles" />
#       </log>
#
#       <sites>
#       </sites>
#
#       <webLimits />
#
#     </system.applicationHost>
#   </configSections>
# <configuration>

# get IIS version
reg.exe query HKLM\SOFTWARE\Microsoft\InetStp /v VersionString
[System.Diagnostics.FileVersionInfo]::GetVersionInfo("$env:SystemRoot\system32\inetsrv\InetMgr.exe").ProductVersion
powershell "get-itemproperty HKLM:\SOFTWARE\Microsoft\InetStp\  | select setupstring,versionstring"
$w3wpPath = $Env:WinDir + "\System32\inetsrv\w3wp.exe"
$productProperty = Get-ItemProperty -Path $w3wpPath
Write-Host $productProperty.VersionInfo.ProductVersion
# get IIS configs
Import-Module Webadministration
Get-Website
Get-WebBinding
(Get-WebBinding).bindingInformation

# get IIS files with version
Get-WebApplication | ForEach-Object {
    $path = [System.Environment]::ExpandEnvironmentVariables($_.PhysicalPath)
    $webConfig = Join-Path $path "web.config"
    $fw = if (Test-Path $webConfig) { ([xml](Get-Content $webConfig)).configuration.'system.web'.compilation.targetFramework }
    $dll = Get-ChildItem "$path\bin\*.dll" -Exclude "System.*","Microsoft.*","Newtonsoft.*" -ErrorAction SilentlyContinue | Select-Object -First 1

    [PSCustomObject]@{
        Site      = $_.ItemXPath -replace ".*@name='([^']+)'.*", '$1'
        AppPath   = $_.Path
        AppPool   = $_.ApplicationPool
        Framework = if ($fw) { ".NET $fw" } else { "Check AppPool" }
        AppVer    = $dll.VersionInfo.ProductVersion
    }
} | Format-Table -AutoSize

# get IIS website physical paths
Get-WebApplication | ForEach-Object {
    $path = [System.Environment]::ExpandEnvironmentVariables($_.PhysicalPath)
    Write-Output $path
}

# list autostart
# https://learn.microsoft.com/en-us/windows/win32/setupapi/run-and-runonce-registry-keys
# https://learn.microsoft.com/en-us/iis/manage/provisioning-and-managing-iis/features-of-the-windows-process-activation-service-was
Get-ChildItem "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\Startup" > startup_dir
Get-Service | Where-Object {$_.StartType -eq "Automatic"} | Select-Object Name, DisplayName, StartType > service_autostart
Get-ScheduledTask | Where-Object {$_.Triggers.Enabled -eq $true} | Select-Object TaskName, TaskPath, State > scheduled_tasks
# * ref https://learn.microsoft.com/en-us/windows/win32/taskschd/task-scheduler-start-page
#tool: https://learn.microsoft.com/en-us/sysinternals/downloads/autoruns

# stop default website
C:\Windows\System32\inetsrv\appcmd.exe stop site /site.name:"Default Web Site"
C:\Windows\System32\inetsrv\appcmd.exe set site "Default Web Site" /autoStart:false
C:\Windows\System32\inetsrv\appcmd.exe list apppool "DefaultAppPool" /text:*
C:\Windows\System32\inetsrv\appcmd.exe /? apppool
PS C:\WINDOWS\system32> C:\Windows\System32\inetsrv\appcmd.exe delete apppool "DefaultAppPool"
Das APPPOOL-Objekt "DefaultAppPool" wurde gelöscht.
PS C:\WINDOWS\system32> C:\Windows\System32\inetsrv\appcmd.exe delete apppool ".NET v4.5 Classic"
Das APPPOOL-Objekt ".NET v4.5 Classic" wurde gelöscht.
PS C:\WINDOWS\system32> C:\Windows\System32\inetsrv\appcmd.exe delete apppool ".NET v4.5"
Das APPPOOL-Objekt ".NET v4.5" wurde gelöscht.

# Always Logout on Windows server via Start > User Tray > Logout
# Secure monitoring agent https://nsclient.org/

# force stop stuck IIS Express session (in admin shell)
net stop winnat
net start winnat
# more involved alternative:
netsh http delete urlacl url=http://*:$PORT/
netsh http add urlacl url=http://*:$PORT/ user=Everyone
# with port replaced by debug network output
netstat -ab

# https://www.c-sharpcorner.com/blogs/how-to-publish-and-deploy-net-core-website-on-iis
# idea
# https://www.leansentry.com/guide/reset-restart-recycle-iis
# idea
# https://learn.microsoft.com/de-de/iis/manage/provisioning-and-managing-iis/appcmdexe
# idea

import-module -Name IISAdministration -RequiredVersion 1.1.0.0
$mod = Get-Module -Name IISAdministration
$mod.Version
$mod.ExportedCmdlets | Format-Table
Get-IISConfigSection
#IIS
# C:\Windows\System32\inetsrv\
# usually without permissions:
# C:\Windows\System32\inetsrv\config\applicationHost.config
& "C:\Program Files\IIS Express\iisexpress.exe" /?
& "C:\Program Files\IIS\appcmd.exe" list site
# APPCMD (Command) (Object_type) <ID> </Param1:Wert1 ...>
# Command: list, add, delete, set
# Object_type: site, app, vdir, apppool, config, module, trace

# appcmd delete site WebSite1
# Trouble clearing the ASP.NET Temporary Files cache:
# Potential temp file paths:
#     "%TMP%\Temporary ASP.NET Files"
#     "%WINDIR%\Microsoft.NET\Framework\v4.0.30319\Temporary ASP.NET Files"
#     "%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\Temporary ASP.NET Files"

#IIS Express
# default config: $HOME\Documents\IISExpress\config\applicationhost.config
# VS config files
# .vs\*.*\applicationhost.config
# .vs\config\applicationhost.config
# .vs\Service\config\applicationhost.config
# compat layer (without functionality in IIS Express)
& "C:\Program Files\IIS Express\appcmd.exe" list site
& "C:\Program Files\IIS Express\appcmd.exe" /? site

# 3 usable executables
# 1 iisexpress server
& "C:\Program Files\IIS Express\iisexpress.exe" /?
# & "C:\Program Files\IIS Express\iisexpress.exe"
# /config:config-file
# /site:site-name
# /siteid:site-id
# /path:app-path
# /port:port-number
# /clr:clr-version
# /userhome:user-home-directory  (default is %userprofile%\documents\iisexpress).
# /trace:trace-level  'none', 'n', 'info', 'i', 'warning', 'w', 'error', and 'e' (default none)

#==iis_debug
# & "C:\Program Files\IIS Express\iisexpress.exe" /path:cwAPI\ServiceImplementation\cwLoginREST /port:60010 /trace:error
# error (solution from https://gunnarpeipman.com/)
# Failed to register URL "http://localhost:60010/" for site "Development Web Site" application "/". Error description: Der Prozess kann nicht auf die Datei zugreifen, da sie von einem anderen Prozess verwendet wird. (0x80070020)
# Registration completed
# Failed to initialize site bindings
# Error initializing ULATQ.  hr = 80070020
# Terminating W3_SERVER object
# InitComplete event signalled
# Process Model Shutdown called
# Unable to start iisexpress.
# Der Prozess kann nicht auf die Datei zugreifen, da sie von einem anderen Prozess verwendet wird.
# For more information about the error, run iisexpress.exe with the tracing switch enabled (/trace:error).
#steps
netsh interface ipv4 show excludedportrange protocol=tcp
# example


# 2 iisexpress admin cmds
& "C:\Program Files\IIS Express\IisExpressAdminCmd.exe" /?
# & "C:\Program Files\IIS Express\IisExpressAdminCmd.exe"
# setupFriendlyHostnameUrl -url:<url>
# deleteFriendlyHostnameUrl -url:<url>
# setupUrl -url:<url>
# deleteUrl -url:<url>
# setupSslUrl -url:<url> -CertHash:<value>
# setupSslUrl -url:<url> -UseSelfSigned
# deleteSslUrl -url:<url>
# 3 iisexpress (system) tray: appears to have no arguments or help page
& "C:\Program Files\IIS Express\iisexpresstray.exe"
# example not available, i have no idea why this command exists besides for starting systray

#==iis_usage
# 1. autoregistering
& "C:\Program Files\IIS Express\iisexpress.exe" /path:cwAPI\ServiceImplementation\cwLoginREST /port:40000 /trace:error

# 2. manually reserving url for user and service, can also do listen
netsh http add urlacl url=http://localhost:60010/ user=$env:USERNAME
& "C:\Program Files\IIS Express\iisexpress.exe" ` /path:"cwAPI\ServiceImplementation\cwLoginREST" ` /port:60010
netsh http delete urlacl url=http://localhost:60010/

# 3. IisExpressAdminCmd
& "C:\Program Files\IIS Express\IisExpressAdminCmd.exe" setupUrl -url:"http://localhost:60010/"
& "C:\Program Files\IIS Express\IisExpressAdminCmd.exe" deleteUrl -url:"http://localhost:60010/"
# no idea why usage is good

# slop
#& "C:\Program Files\IIS Express\IisExpressAdminCmd.exe" setupSite /siteId:1 /physicalPath:"cwAPI\ServiceImplementation\cwLoginREST" /binding:http://localhost:60010/
#& "C:\Program Files\IIS Express\IisExpressAdminCmd.exe" stopSite /siteId:1
#& "C:\Program Files\IIS Express\IisExpressAdminCmd.exe" deleteSite /siteId:1

# debug
netsh http show iplisten
netsh http show sslcert
netsh http show urlacl
netsh http delete urlacl url=http://*:$PORT/
netsh http add urlacl url=http://*:$PORT/ user=Everyone

# #IIS Express & .NET core bat file
# SET MSBuildPath="%ProgramFiles(x86)%\Microsoft Visual Studio\2017\Professional\MSBuild\15.0\Bin\MSBuild.exe"
# SET IISExpressPath="%ProgramFiles(x86)%\IIS Express\IISExpress.exe"
# SET ACPath=%HOMEPATH%\Workspace\MyProject
# SET ConfigFile=%ACPath%\.vs\config\applicationhost.config
#
# :: Build the 3 API projects
# %MSBuildPath% "%ACPath%\Project1Api\Project1Api.csproj" /verbosity:quiet
# %MSBuildPath% "%ACPath%\Project2Api\Project2Api.csproj" /verbosity:quiet
# %MSBuildPath% "%ACPath%\Project3Api\Project3Api.csproj" /verbosity:quiet
#
# :: Start up an minimized IIS Express instance for each API
# start /min cmd /c "%IISExpressPath%" /config:%ConfigFile% /site:Project1Api
# start /min cmd /c "%IISExpressPath%" /config:%ConfigFile% /site:Project2Api
# start /min cmd /c "%IISExpressPath%" /config:%ConfigFile% /site:Project3Api
#
# :: Build the 2 .NET Core projects, and then launch the UI project in a browser
# start /min cmd /c dotnet run -p "%ACPath%\SubFolder\Project4Api\Project4Api.csproj"
# start /min cmd /c dotnet run -p "%ACPath%\SubFolder\ProjectInterface\ProjectInterface.csproj" & start "" http://localhost:54225

# http://danderson.io/posts/multiple-asp-net-apps-under-the-same-host-and-port-during-development-in-visual-studio-with-iis-express-and-webpack-dev-server-as-a-proxy/
# incomplete instructions and unnecessary tooling for reverse proxy setup

# registry:
# HKLM\Software\Microsoft\InetStp\Components
# HKLM\Software\Microsoft\WebManagement\Server

# https://learn.microsoft.com/en-us/iis/publish/using-web-deploy/synchronize-iis
# C:\Windows\System32\inetsrv\appcmd backup /?
#appcmd add backup srviis1-backup-2019
#appcmd list backup
#appcmd restore backup srviis1-backup-2019
# Windows Server 2019, Powershell > 7.0.x IIS backup: Export-IISConfiguration

# https://andrewlock.net/setting-environment-variables-in-iis-and-avoiding-app-pool-restarts/
# TLDR;

#==hyper-v
##setup as admin
# Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All
##fixup permissions
# get-LocalGroup | ft Name, SID
# $loggedInUser =  (get-wmiobject  win32_computersystem).username
# Add-LocalGroupMember -group "Hyper-V-Administrators" -member $loggedInUser
# Add-LocalGroupMember -group "Hyper-V-Administratoren" -member $loggedInUser
# log out and in to validate explicit+implicit groups membership: whoami /groups
# for explicit network groups: net user /domain username

#==vm_usage
# https://www.faq-o-matic.net/2017/01/30/hyper-v-die-konfigurationsdatei-einer-vm-finden/
# https://learn.microsoft.com/en-us/powershell/module/hyper-v/import-vm
# https://learn.microsoft.com/en-us/powershell/module/hyper-v/remove-vm
# https://learn.microsoft.com/en-us/archive/technet-wiki/1350.hyper-v-export-vm-config-only-using-powershell
#SHENANIGAN hyper-v has no option to remove machine with keeping the vm config metadata (name etc)
# must 1 make a backup of the config xor 2 create new vm labels
#VM1
#  - Virtual Hard Disks
#  - Snapshots
#  - Virtual Machines   (this is the folder to backup)
Import-VM -ComputerName "PCName"
Import-VM -ComputerName "PCName" -Path 'Virtual Machines\9B9C9999-999D-99D9-A9C9-99E9999C9999.vmcx'
Rename-VM PCName -NewName W10-Dev-VM
Export-VM -Name W10-Dev-VM -Path $HOME\VMBackups\
# delete snapshots after merging
# https://learn.microsoft.com/en-us/troubleshoot/windows-server/virtualization/hyper-v-snapshots-checkpoints-differencing-disks
$VMData = Get-VM $VMName -ErrorAction SilentlyContinue
$VMData.ConfigurationLocation
Get-VM | Get-VMSnapshot | Remove-VMSnapshot
Get-VMSnapshot -VMName W10-Test-VM | Remove-VMSnapshot
$hvnodes = get-clusternode | select name -expandproperty name
  foreach ($hvnode in $hvnodes) {
  Get-VM -computername $hvnode | Get-VMSnapshot | Remove-VMSnapshot
}
Start-VM -Name W10-Dev-VM
Start-VM -Name W10-Test-VM
Stop-VM -Name W10-Dev-VM
Stop-VM -Name W10-Test-VM
# To copy files from host into VM: Copy-VMFile
# Get file out of running VM: idea

##port forwarding
#WSL
# ifconfig
# ip addr show
# hostname -I
#powershell
# netsh interface portproxy add v4tov4 listenport=[PORT] listenaddress=0.0.0.0 connectport=[PORT] connectaddress=[WSL_IP]
netsh interface portproxy show v4tov4
#admin powershell for inbound firewall rule
New-NetFirewallRule -DisplayName "WSL2 Port Bridge" -Direction Inbound -Action Allow -Protocol TCP -LocalPort 80,443,10000,3000,5000
#But: WSL changes ip on every boot, automation

#==wsl

# for automatic task execution to be put into BridgeWslPorts.ps1
function brige_WslPorts {
  # for logs: Start-Transcript -Path "C:\Logs\Bridge-WslPorts.log" -Append
  $ports = @(80, 443, 10000, 3000, 5000);
  $wslAddress = bash.exe -c "ifconfig eth0 | grep -oP '(?<=inet\s)\d+(\.\d+){3}'"
  if ($wslAddress -match '^(\d{1,3}\.){3}\d{1,3}$') {
    Write-Host "WSL IP address: $wslAddress" -ForegroundColor Green
    Write-Host "Ports: $ports" -ForegroundColor Green
  }
  else {
    Write-Host "Error: Could not find WSL IP address." -ForegroundColor Red
    exit
  }

  $listenAddress = '0.0.0.0';
  foreach ($port in $ports) {
    Invoke-Expression "netsh interface portproxy delete v4tov4 listenport=$port listenaddress=$listenAddress";
    Invoke-Expression "netsh interface portproxy add v4tov4 listenport=$port listenaddress=$listenAddress connectport=$port connectaddress=$wslAddress";
  }
  $fireWallDisplayName = 'WSL Port Forwarding';
  $portsStr = $ports -join ",";
  Invoke-Expression "Remove-NetFireWallRule -DisplayName $fireWallDisplayName";
  Invoke-Expression "New-NetFireWallRule -DisplayName $fireWallDisplayName -Direction Outbound -LocalPort $portsStr -Action Allow -Protocol TCP";
  Invoke-Expression "New-NetFireWallRule -DisplayName $fireWallDisplayName -Direction Inbound -LocalPort $portsStr -Action Allow -Protocol TCP";
}
#without ifconfig, set $wslAddress with another command like ip, addr or hostname
#list distros: wslconfig /l

function setupWindowsTask {
  # requires admin powershell
  $a = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-File `"[PATH_TO_SCRIPT]\brige_WslPorts.ps1`" -WindowStyle Hidden -ExecutionPolicy Bypass"
  $t = New-ScheduledTaskTrigger -AtLogon
  $s = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
  $p = New-ScheduledTaskPrincipal -GroupId "BUILTIN\Administrators" -RunLevel Highest
  Register-ScheduledTask -TaskName "WSL2PortsBridge" -Action $a -Trigger $t -Settings $s -Principal $p
}

function wsl_tools {
  wsl docker stats --no-stream
  wslc stats

  winget install --id cargo
  cargo install wsltop
  wsltop
  # wslkit is scripts over scripts and very sloppy
  # https://wslkit.github.io/wslkit/top/
}

#==drivers

function ads_driver_installation {
  # requires admin powershell
  Write-Host "[1/3] Create system recovery point.." -ForegroundColor Cyan
  Checkpoint-Computer -Description "BeforeBrotherDrivers" -RestorePointType MODIFY_SETTINGS
  Write-Host "[2/3] Export existing drivers to C:\DriverBackups .." -ForegroundColor Cyan
  if (!(Test-Path "C:\TreiberBackup")) { New-Item -ItemType Directory -Path "C:\DriverBackups" | Out-Null }
  pnputil /export-driver * "C:\DriverBackups" | Out-Null
  Write-Host "[3/3] Unpack brims17a.msi and install driver .." -ForegroundColor Cyan
  msiPath = "env:$USERPROFILE\Documents\installer\brother_bloat\setup\Install\Msi\brims17a.msi"
  targetDir = "env:$USERPROFILE\Desktop\BrotherDriverExtract"
  if (!(Test-Path "C:\Program Files\7-Zip\7z.exe")) {
    & "C:\Program Files\7-Zip\7z.exe" x "~\Documents\installer\brother_bloat\setup\Install\Msi\brims17a.msi" "~\Desktop\BrotherTreiberExtract"
  }
  if (Test-Path "$msiPath") {
      Start-Process msiexec.exe -ArgumentList "/a "$msiPath" /qb TARGETDIR="$targetDir"" -Wait
      pnputil /add-driver "$targetDir*.inf" /subdirs /install | Out-Null
      Write-Host "[OK] Treiber erfolgreich geladen. Sie können NAPS2 jetzt konfigurieren!" -ForegroundColor Green
  } else {
      Write-Host "[ERROR] Die Datei brims17a.msi wurde nicht gefunden unter: $msiPath" -ForegroundColor Red
  }

  Get-PnpDevice -PresentOnly  | nvim
  Get-PnpDevice -PresentOnly | Where-Object { $_.FriendlyName -like "*Brother*" -or $_.FriendlyName -like "*ADS*" } | Select-Object Status, Class, FriendlyName, InstanceId | Format-Table -AutoSize
}

#==snapshots_and_restore

# system rollback(pc restarts automatically)
# * Get-ComputerRestorePoint
# * Restore-Computer -SequenceNumber NUMBER

# restore driver backups
# pnputil /add-driver "C:\TreiberBackup\*.inf" /subdirs /install

# remove driver
# * pnputil /enum-drivers | Select-String "Brother" -Context 3
# * pnputil /delete-driver oemXX.inf /uninstall /force

#==sql

> Get-Service -Name "*SQL*"
Status   Name               DisplayName
------   ----               -----------
Running  MSSQL$SQLEXPRESS   SQL Server (SQLEXPRESS)
Stopped  SQLAgent$SQLEXP... SQL Server-Agent (SQLEXPRESS)
Stopped  SQLBrowser         SQL Server-Browser
Running  SQLTELEMETRY$SQ... SQL Server CEIP service (SQLEXPRESS)
Running  SQLWriter          SQL Server VSS Writer

sc.exe config MSSQLSERVER start= demand
Set-Service -Name "MSSQLSERVER" -StartupType Manual
Set-Service -Name "MSSQL`$SQLEXPRESS" -StartupType Manual
Set-Service -Name "SQLTELEMETRY`$SQLEXPRESS" -StartupType Disabled
Stop-Service -Name "MSSQL$SQLEXPRESS" -Force
Stop-Service -Name "SQLTELEMETRY`$SQLEXPRESS"
Set-Service -Name "SQLWriter" -StartupType Disabled
Stop-Service -Name "SQLWriter"

sql administration
https://dbatools.io/
* https://github.com/dataplat/dbatools
sc config MSSQLSERVER start= demand

#==search
# findstr.exe, cmd.exe or robocopy.exe are never broken on Windows unless CVEs pop up

# System.Buffers.SearchValues

findstr -sl "search" "D:\logs\*.log"
Measure-Command { [IO.Directory]::EnumerateFiles("D:\logs\", "ServiceName.log.txt", "AllDirectories") | ForEach-Object { [IO.File]::ReadLines($_) | Select-String -SimpleMatch "39a983618fb2e8b97faf6c028c72a748" } }

#===findstr
# 1990 code in maintenance code based on qgrep (ascii)
# "modern" slower replacement: Select-String/program
# /s subdirs, /l literal byte-by-byte (instead of regex), /c explicit search string,
# "D:\logs\*.log" prevents 8,191-byte redirected-stdin line limit
# redirect instead of waiting for slow console hosts
findstr /s /n /l /c:"35282cca315bc380d0e8874caae470f5" "D:\logs\*.log" > matches.txt

#===grep
git bash> grep -rnF --include="*.log" "35282cca315bc380d0e8874caae470f5" /d/logs/
& "C:\Program Files\Git\usr\bin\grep.exe" -rnF --include="*.log" "35282cca315bc380d0e8874caae470f5" "D:\logs"

#===simple slowish utf16
Get-ChildItem "D:\logs" -Filter *.log -Recurse -File | Select-String -Pattern "35282cca315bc380d0e8874caae470f5" -SimpleMatch

[IO.Directory]::EnumerateFiles("D:\logs\", "ServiceName.log.txt", "AllDirectories") | ForEach-Object { [IO.File]::ReadLines($_) | Select-String -SimpleMatch "39a983618fb2e8b97faf6c028c72a748" }

foreach ($f in [IO.Directory]::EnumerateFiles("D:\logs", "*.log", "AllDirectories")) {
    $n = 0
    foreach ($line in [IO.File]::ReadLines($f)) {
        $n++
        if ($line.IndexOf("search", [StringComparison]::Ordinal) -ge 0) { "${f}:${n}:$line" }
    }
}

#===powershell (5.1)
target = "35282cca315bc380d0e8874caae470f5"
$bufferSize = 262144 # 256 KB

foreach ($f in [IO.Directory]::EnumerateFiles("D:\logs", "*.log", "AllDirectories")) {
    $fs = [IO.FileStream]::new($f, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite, 1, [IO.FileOptions]::SequentialScan)
    $sr = [IO.StreamReader]::new($fs, [Text.Encoding]::UTF8, $true, $bufferSize)
    try {
        $n = 0
        while ($null -ne ($line = $sr.ReadLine())) {
            $n++
            if ($line.IndexOf($target, [StringComparison]::Ordinal) -ge 0) {
                [string]::Concat($f, ":", $n, ":", $line)
            }
        }
    }
    finally {
        $sr.Dispose()
        $fs.Dispose()
    }
}

#===pwsh
$target = "35282cca315bc380d0e8874caae470f5"
$bufferSize = 262144 # 256 KB

$enumOpts = [IO.EnumerationOptions]::new()
$enumOpts.RecurseSubdirectories = $true
$enumOpts.IgnoreInaccessible = $true

$streamOpts = [IO.FileStreamOptions]::new()
$streamOpts.Mode = [IO.FileMode]::Open
$streamOpts.Access = [IO.FileAccess]::Read
$streamOpts.Share = [IO.FileShare]::ReadWrite
$streamOpts.BufferSize = 0
$streamOpts.Options = [IO.FileOptions]::SequentialScan

foreach ($f in [IO.Directory]::EnumerateFiles("D:\logs", "*.log", $enumOpts)) {
    $sr = [IO.StreamReader]::new($f, [Text.Encoding]::UTF8, $true, $bufferSize, $streamOpts)
    try {
        $n = 0
        while ($null -ne ($line = $sr.ReadLine())) {
            $n++
            if ($line.Contains($target, [StringComparison]::Ordinal)) {
                [string]::Concat($f, ":", $n, ":", $line)
            }
        }
    }
    finally {
        $sr.Dispose()
    }
}
