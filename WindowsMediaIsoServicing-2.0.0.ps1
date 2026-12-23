<#
.SUMMARY
  Microsoft Windows 11 Installation Media ISO Servicing - For Hyper-V VM Creation

.DESCRIPTION
  Microsoft Windows 11 (26H2) Installation Media Servicing. Uses the Microsoft Media Creation to to build iso
  Media, then adds utilties, scripts and drivers to support Dell and HP Models.

  Supports Windows 11 26H2 for feature update and/or Autopilot testing.
#>

Write-Host "MICROSOFT WINDOWS 11 INSTALLATION MEDIA SERVICING" -ForegroundColor Cyan
Write-Host "------- ISO Media For Hyper-V VM Creation -------" -ForegroundColor Cyan
Write-Host ""
Write-Host "***IMPORTANT - RECOMMENDED PRIOR TO SERVICING***" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Install the latest version of the Windows Automated Installation Kit (ADK)"
Write-Host "Reference Url: https://go.microsoft.com/fwlink/?linkid=2289980"
Write-Host ""
Write-Host "2. Download Windows 11 Installation Media ISO"
Write-Host "Reference Url: https://www.microsoft.com/en-us/software-download/windows11"
Write-Host ""
Write-Host "Its recommended to download media from your visual studio subscription (MSDN)"
Write-Host "Microsoft updates media including patches twice per quarter."
Write-Host "Place ISO in C:\Temp, rename to: Win11_26H2_English_x64-12.2026.iso or similar."
Write-Host ""
Write-Host "3. Download autopilot scripts (AutopilotInfo.ps1 & )"
Write-Host "Reference Url: https://github.com/Metropolis-Pt3/Autopilot"
Write-Host "Please in C:\Temp\Virtual\Scripts"
Write-Host ""
Write-Host "4. Download any drivers (storage, network and wireless). If using Hyper-V for testing,"
Write-Host "include network drivers for the host machine. Use the -External Switch- option in"
Write-Host "Hyper-V. This option sometimes requires the network driver in the ISO."
Write-Host ""
Read-Host "Press Enter to continue"

<#
.NOTES/REFERENCES
  Version: 2.0.0
  Date: 12.22.2026
  Author: Steve Molzahn

  Changelog:
  12.22.2026 - Initial script created. v2.0.0

#>


#==================VARIABLES AND LOGGING====================#
#===========================================================#
# VARIABLES (RUN)
$ErrorActionPreference = "SilentlyContinue"
$timestamp = (Get-Date).ToString("MM-dd-yyyy-HH:mm:ss")

# START LOGGING
#Get-timestamp for logging
function Get-TimeStamp {  
    return "[{0:MM/dd/yy} {0:HH:mm:ss}]" -f (Get-Date)  
}

#Log path/name/location
$LogPath = "C:\ProgramData\Developer\Logs\WindowsIsoMediaServicing-$timestamp.log"
$LogDir = Split-Path $LogPath

if (-not (Test-Path $LogDir)) {
    New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
}
Start-Transcript -Path $logPath -Append

# PREPARE FOLDER STRUCTURE
$Temp = "C:\Temp"
$Virtual = "C:\Temp\Virtual"
$Media = "C:\Temp\Virtual\Media"

# PREPARE WINDOWS MEDIA
$MediaRoot            = "C:\Temp\Virtual\Media\Source"
$ImagePath            = "C:\Temp\Virtual\Media\Image"
$ScriptsPath          = "C:\Temp\Virtual\Scripts"
$ToolsPath            = "C:\Temp\Virtual\Tools"
$MountPath            = "C:\Temp\Virtual\Tools"
$DriverPath           = "C:\Temp\Drivers"
$BootDriverPath       = "C:\Temp\Drivers\Boot"
$InstallDriverPath    = "C:\Temp\Drivers\Install"


#=================CREATE FOLDER STRUCTURE===================#
#===========================================================#
# FOLDER STRUCTURE
$FolderOptions = @{
    "1" = "Create"
    "2" = "Preserve"
}

do {
    Write-Host ""
    Write-Host "1. Create Folder Structure"
    Write-Host "2. Preserve Folder Structure"

    $Choice1 = Read-Host "Select an option"
}
until ($FolderOptions.ContainsKey($Choice1))

$Folder = $FolderOptions[$Choice1]

Write-Host "Folder Options selected: $Folder" -ForegroundColor Cyan
Write-Host ""

# ENVIRONMENT1 VARIABLES
if($Folder -eq "Create") {

    Write-Host "Creating Folder Structure"

    $TempDir = Split-Path $Temp
    if (-not (Test-Path $TempDir)) {
        New-Item -ItemType Directory -Path $TempDir -Force | Out-Null
    }

    $VirtualDir = Split-Path $Virtual
    if (-not (Test-Path $VirtualDir)) {
        New-Item -ItemType Directory -Path $VirtualDir -Force | Out-Null
    }

    $MediaDir = Split-Path $Media
    if (-not (Test-Path $MediaDir)) {
    New-Item -ItemType Directory -Path $MediaDir -Force | Out-Null
    }

    $MediaRootDir = Split-Path $MediaRoot
    if (-not (Test-Path $MediaRootDir)) {
        New-Item -ItemType Directory -Path $MediaRootDir -Force | Out-Null
    }

    $ImageRootDir = Split-Path $ImagePath
    if (-not (Test-Path $ImageRootDir)) {
        New-Item -ItemType Directory -Path $ImageRootDir -Force | Out-Null
    }

    $ScriptsDir = Split-Path $ScriptsPath
    if (-not (Test-Path $ScriptsDir)) {
        New-Item -ItemType Directory -Path $ScriptsDir -Force | Out-Null
    }

    $ToolsDir = Split-Path $ToolsPath
    if (-not (Test-Path $ToolsDir)) {
        New-Item -ItemType Directory -Path $ToolsDir -Force | Out-Null
    }

    $MountDir = Split-Path $MountPath
    if (-not (Test-Path $MountDir)) {
        New-Item -ItemType Directory -Path $MountDir -Force | Out-Null
    }

    $DriverDir = Split-Path $DriverPath
    if (-not (Test-Path $DriverDir)) {
        New-Item -ItemType Directory -Path $DriverDir -Force | Out-Null
    }

    $BootDriverDir = $BootDriverPath
    if (-not (Test-Path $BootDriverDir)) {
        New-Item -ItemType Directory -Path $BootDriverDir -Force | Out-Null
    }

    $InstallDriverDir = $InstallDriverPath
    if (-not (Test-Path $InstallDriverDir)) {
        New-Item -ItemType Directory -Path $InstallDriverDir -Force | Out-Null
    }

}

if($Folder -eq "Preserve") {

    Write-Host "Folder Structure: Preserved" -ForegroundColor Cyan
} 


#=======CHECK FOR WINDOWS ADK, DOWNLOAD IF NOT EXIST========#
#===========================================================#
# MICROSOFT WINDOWS ADK
$ADKOptions = @{
    "1" = "Check"
    "2" = "NoCheck"
}

do {
    Write-Host ""
    Write-Host "1. Check for Microsoft ADK"
    Write-Host "2. No Check for Microsoft ADK"

    $Choice2 = Read-Host "Select an option"
}
until ($ADKOptions.ContainsKey($Choice2))

$Wadk = $ADKOptions[$Choice2]

Write-Host "Microsoft Windows ADK Option selected: $Wadk" -ForegroundColor Cyan
Write-Host ""

# Windows ADK location
$ADK = "C:\Program Files (x86)\Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\amd64\Oscdimg"
$AdkPattern = "oscdimg.exe"

# Microsoft Windows ADK download page
$AdkDownloadUrl = "https://go.microsoft.com/fwlink/?linkid=2289980"

# ENVIRONMENT2 VARIABLES
if($Wadk -eq "Check") {
    
    Write-Host "Checking for Microsoft Windows ADK..." -ForegroundColor Cyan
    Write-Host ""

    function CheckADK {
        return Get-ChildItem -Path $ADK -Filter $AdkPattern -File -ErrorAction SilentlyContinue
    }

    # Windows ADK Detection
    while ($true) {

        $AdkExists = CheckADK

        if ($AdkExists) {
            Write-Host "Windows 11 ADK installed:" -ForegroundColor Green
            $AdkExists | ForEach-Object {
                Write-Host " - $($_.FullName)"
            }
            break  # Exit loop and continue script
        }

        # ADK not found
        Write-Host "Windows 11 ADK not installed." -ForegroundColor Yellow
        Write-Host "Opening Microsoft ADK download page..." -ForegroundColor Cyan
        Start-Process $AdkDownloadUrl

        Write-Host ""
        Write-Host "Please install the Windows ADK, then return here to continue." -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Press Enter to continue or type X to exit" -ForegroundColor Cyan

        $choice2 = Read-Host

        if ($choice2 -match '^[Xx]$') {
            Write-Host "Exiting script..." -ForegroundColor Red
            exit
        }

        Write-Host "Rechecking for Windows ADK..." -ForegroundColor Cyan

        }
}
 

if($Wadk -eq "NoCheck") {

    Write-Host "Microsoft Windows ADK: Skipping Check" -ForegroundColor Cyan
} 


#===CHECK FOR WINDOWS INSTALL ISO, DOWNLOAD IF NOT EXIST====#
#===========================================================#
# MICROSOFT WINDOWS 11 ISO
$ISOOptions = @{
    "1" = "Check"
    "2" = "NoCheck"
}

do {
    Write-Host ""
    Write-Host "1. Check for Microsoft Windows 11 ISO"
    Write-Host "2. No Check for Microsoft Windows 11 ISO"

    $Choice3 = Read-Host "Select an option"
}
until ($ISOOptions.ContainsKey($Choice3))

$Environment3 = $ISOOptions[$Choice3]

Write-Host "Environment selected: $Environment3" -ForegroundColor Cyan
Write-Host ""

# Get Windows 11 ISO Name
$MediaISO = Get-ChildItem -Path $Temp -Filter "*.iso" -File |
    Select-Object -First 1 -ExpandProperty Name

# Windows 11 ISO location
$ISO = $Temp
$ISOPattern = $MediaISO

# Microsoft Windows 11 download page
$ISODownloadUrl = "https://www.microsoft.com/en-us/software-download/windows11"

# ENVIRONMENT3 VARIABLES
if($Environment3 -eq "Check") {

    Write-Host "Checking for Windows 11 installation media (ISO)..." -ForegroundColor Cyan
    Write-Host ""

    function CheckISO {
        return Get-ChildItem -Path $ISO -Filter $ISOPattern -File -ErrorAction SilentlyContinue
    }

    # Windows 11 ISO Detection
    while ($true) {

        $ISOExists = CheckISO

        if ($ISOExists) {
            Write-Host "Windows 11 ADK installed:" -ForegroundColor Green
            $ISOExists | ForEach-Object {
                Write-Host " - $($_.FullName)"
            }
            break  # Exit loop and continue script
        }

        # ISO not found
        Write-Host "Windows 11 ISO not found." -ForegroundColor Yellow
        Write-Host "Opening Microsoft Windows 11 download page..." -ForegroundColor Cyan
        Start-Process $ISODownloadUrl

        Write-Host ""
        Write-Host "Please download the Windows 11 ISO and place it in: $Temp" -ForegroundColor Cyan
        Write-Host ""
        Write=Host "Press ENTER to continue or type X to exit" -ForegroundColor Cyan

        $choice4 = Read-Host

        if ($choice4 -match '^[Xx]$') {
            Write-Host "Exiting script..." -ForegroundColor Red
            exit
        }

        Write-Host "Rechecking for Windows 11 ISO..." -ForegroundColor Cyan

        }

    # Windows 11 Development Media
    Write-Host "Checking for Windows 11 installation Development media (ISO)..." -ForegroundColor Cyan
    Write-Host ""

    $MediaPattern = "Win11_26H2_English_x64-New.iso"

    # Check if Microsoft Windows 11 Developemnt ISO exists in the media directory
    $MediaISO2 = Get-ChildItem -Path $Media -Filter $MediaPattern -File -ErrorAction SilentlyContinue

    if ($MediaISO2 -ne $MediaPattern) {
        Write-Host "Windows 11 ISO not found. Copy iso media..." -ForegroundColor Yellow
    
        Copy-Item "$Temp\$MediaISO" "$Media\$MediaPattern"
    }
}

if($Environment3 -eq "NoCheck") {

    Write-Host "Microsoft Windows 11 ISO: Skipping Check" -ForegroundColor Cyan
} 


#=======================SET ENVIRONMENT=====================#
#===========================================================#

Write-Host "Setting Environment Variables" -ForegroundColor Cyan

#WINDOWS 11 26H2 ENVIRONMENT VARIABLES
$IsoPath = "C:\Temp\Virtual\Media\Win11_26H2_English_x64-New.iso"
$IsoCheck = $MediaISO
$IsoPattern = $MediaISO

Write-Host "Setting Environment Variables Completed" -ForegroundColor Cyan
Write-Host ""


#==================MEDIA ENVIRONMENT RESET==================#
#===========================================================#
# ENVIRONMENT
$ResetOptions = @{
    "1" = "Reset"
    "2" = "Preserve"
}

do {
    Write-Host ""
    Write-Host "1. Reset Servicing Environment"
    Write-Host "2. Perserve Servicing Environment"

    $Choice5 = Read-Host "Select an option"
}
until ($ResetOptions.ContainsKey($Choice5))

$Reset = $ResetOptions[$Choice5]

Write-Host "Servicing Environment selected: $Reset"
Write-Host ""

if ($Reset -eq "Reset") {

    Write-Host "Resetting Servicing Environment" -ForegroundColor Cyan

    Remove-Item -Path "$MediaRoot\*" -Recurse -Force
    Remove-Item -Path "$ImagePath\*" -Recurse -Force

    Write-Host "Creating Windows 11 Installation Development Source..." -ForegroundColor Cyan
    Write-Host ""

    # Mount ISO
    $DiskImage = Mount-DiskImage -ImagePath $ISO\$ISOPattern -PassThru
    $DriveLetter = ($DiskImage | Get-Volume).DriveLetter
    $DrivePath = "$($DriveLetter):\"

    Write-Host "Copying Windows 11 Installation Development Source..." -ForegroundColor Cyan
    Write-Host ""

    # Copy contents
    Copy-Item -Path "$DrivePath*" -Destination $MediaRoot -Recurse -Force

    Write-Host "Removing ReadOnly attribute from files under: $MediaRoot" -ForegroundColor Cyan
    Write-Host ""

    Get-ChildItem -Path $MediaRoot -File -Recurse -ErrorAction SilentlyContinue | ForEach-Object {
        try {
            if ($_.IsReadOnly) {
                $_.IsReadOnly = $false
                Write-Host "Updated: $($_.FullName)"
            }
        }
        catch {
            Write-Warning "Failed: $($_.FullName) - $($_.Exception.Message)"
        }
    }

    Write-Host "ACL's and Permissions Adjusted on $MediaRoot Successfully." -ForegroundColor Cyan
    Write-Host ""

    # Unmount ISO
    Dismount-DiskImage -ImagePath $IsoCheck
} 

if ($Reset -eq "Preserve") {
    Write-Host "Perserving Servicing Environment" -ForegroundColor Cyan
}

# SET WIM, MOUNT and DRIVER PATHS
$InstWimPath = "$MediaRoot\sources\install.wim"
$BootWimPath = "$MediaRoot\sources\boot.wim"
$MountPath = "C:\Temp\Virtual\Media\Mount"
$DriverPath = "C:\Temp\Drivers"
$BootDriverPath = "C:\Temp\Drivers\Boot"
$InstallDriverPath = "C:\Temp\Drivers\Install"

# VARIABLE VERIFICATION
$MediaRoot
$InstWimPath
$BootWimPath
$MountPath
$DriverPath
$BootDriverPath
$InstallDriverPath
$ImagePath


#=====================WIM MEDIA SERVICING===================#
#===========================================================#
# WIM ENVIRONMENT
$WimOptions = @{
    "1" = "Service"
    "2" = "No Service"
}

do {
    Write-Host ""
    Write-Host "1. Service WIMs"
    Write-Host "2. No Service WIMs"

    $Choice6 = Read-Host "Select an option"
}
until ($WimOptions.ContainsKey($Choice6))

$Wims = $WimOptions[$Choice6]

if ($Wims -eq "Service") {

    #===========GATHER BOOT.WIM and INSTALL.WIM INFO========#

    # gathers boot image info and indexes
    dism /Get-WimInfo /WimFile:$BootWimPath

    # gathers install image info and indexes
    dism /Get-WimInfo /WimFile:$InstWimPath

    #===========DEVELOPMENT BOOT.WIM SERVICING CHECK========#

    Write-Host "Checking for development boot.wim..." -ForegroundColor Cyan
    Write-Host ""

    # Check if file exists
    if (Test-Path $ImagePath\boot.wim) {
        Write-Host "File exists. Continuing script..." -ForegroundColor Green
    }
    else {
        Write-Host "File does NOT exist. Copying file..." -ForegroundColor Yellow
        Write-Host ""

        Copy-Item -Path $BootWimPath -Destination $ImagePath -Force

        Write-Host "Boot WIM created" -ForegroundColor Cyan
        Write-Host ""
    }

    #========DEVELOPMENT INSTALL.WIM or INSTALL.SWM=========#

    # Check if file exists
    if (Test-Path $ImagePath\install.wim) {
        Write-Host "File exists. Continuing script..." -ForegroundColor Green
    }
    else {
        Write-Host "File does NOT exist. Creating file..." -ForegroundColor Yellow
        Write-Host ""

        # Windows 11 Pro (index 6) is recommended baseline. Export index, this will only need to be done once.
        dism /export-image /sourceimagefile:$InstWimPath /sourceindex:5 /destinationimagefile:$ImagePath\install.wim /Compress:max

        # gathers install image info and indexes
        dism /Get-WimInfo /WimFile:$ImagePath\Install.wim

        Write-Host "Install WIM created" -ForegroundColor Cyan
        Write-Host ""
    }
}


Write-Host "ATTN: DEVICE DRIVERS MAYBE NEEDED" -ForegroundColor Cyan
Write-Host "Now is a good time to download any drivers (storage, network, wireless or full model driver packs)."
Write-Host "If using Hyper-V for testing,include network drivers for the host machine. Use the -External Switch-"
Write-Host "option in Hyper-V. This option sometimes requires the network driver in the Boot.wim and Install.wim"
Write-Host "inside the ISO."
Write-Host ""
Read-Host "Press Enter to continue"


#===================BOOT WIM MEDIA SERVICING================#
#===========================================================#
# BOOT WIM ENVIRONMENT
$BootWimOptions = @{
    "1" = "Service"
    "2" = "No Service"
}

do {
    Write-Host ""
    Write-Host "1. Service Boot WIM"
    Write-Host "2. No Service Boot WIM"

    $Choice7 = Read-Host "Select an option"
}
until ($BootWimOptions.ContainsKey($Choice7))

$Service = $BootWimOptions[$Choice7]

if ($Service -eq "Service") {
    Write-Host "Servicing Boot WIM Environment" -ForegroundColor Cyan
    Write-Host ""

    # mount boot.wim image (boot.wim indexes, typically Index #1 = WinPE, Index #2 = Windows Setup (recommend Index 2 for driver injection)
    dism /Mount-Wim /WimFile:$ImagePath\boot.wim /Index:2 /MountDir:$MountPath

    # mount image for driver servicing
    dism /Image:$MountPath /Add-Driver /Driver:$BootDriverPath /Recurse

    # unmount image and commit changes
    dism /Unmount-Wim /MountDir:$MountPath /Commit

    #Unmount without commit, if mount does not complete properly
    #dism /Unmount-Wim /MountDir:C:\Temp\Virtual\Media\Mount /Discard

    Write-Host "Servicing Boot WIM Complete" -ForegroundColor Cyan
    Write-Host ""
}

if ($Service -eq "Preserve") {
    Write-Host "Perserving Boot WIM Servicing Environment" -ForegroundColor Cyan
}

#==================INSTALL WIM MEDIA SERVICING==============#
#===========================================================#
# INSTALL WIM ENVIRONMENT
$InstallWimOptions = @{
    "1" = "Service"
    "2" = "No Service"
}

do {
    Write-Host ""
    Write-Host "1. Service Install WIM"
    Write-Host "2. No Service Install WIM"

    $Choice8 = Read-Host "Select an option"
}
until ($InstallWimOptions.ContainsKey($Choice8))

$Service2 = $InstallWimOptions[$Choice8]

if ($Service2 -eq "Service") {

    Write-Host "Servicing Install WIM Environment" -ForegroundColor Cyan
    Write-Host ""

    # gathers images info and indexes from temp location
    dism /Get-WimInfo /WimFile:$ImagePath\install.wim

    # mount install.wim image
    dism /Mount-Wim /WimFile:$ImagePath\Install.wim /Index:1 /MountDir:$MountPath

    # mount image for driver servicing
    dism /Image:$MountPath /Add-Driver /Driver:$InstallDriverPath /Recurse

    # unmount image and commit changes
    dism /Unmount-Wim /MountDir:$MountPath /Commit

    #Unmount without commit, if mount does not complete properly
    #dism /Unmount-Wim /MountDir:C:\Temp\Virtual\Media\Mount /Discard

    Write-Host "Servicing Install WIM Complete" -ForegroundColor Cyan
    Write-Host ""
}

if ($Service2 -eq "No Service") {
    Write-Host "Perserving Install WIM Servicing Environment" -ForegroundColor Cyan
}


#================ADDITIONAL TOOLS SERVICING=================#
#===========================================================#
# TOOLS ENVIRONMENT
$ToolOptions = @{
    "1" = "Add Tools"
    "2" = "No Tools"
}

do {
    Write-Host ""
    Write-Host "1. Add Tools to Install WIM"
    Write-Host "2. No Tools to Install WIM"

    $Choice9 = Read-Host "Select an option"
}
until ($ToolOptions.ContainsKey($Choice9))

$Service3 = $ToolOptions[$Choice9]

if ($Service3 -eq "Add Tools") {

    Write-Host "Adding Tools to Install WIM Environment" -ForegroundColor Cyan
    Write-Host ""

    # mount install.wim image
    dism /Mount-Wim /WimFile:$ImagePath\Install.wim /Index:1 /MountDir:$MountPath

    # Copy scripts and tools .wim to Sources folder
    Copy-Item -Path "$ScriptsPath\AutopilotInfo.ps1" -Destination "$MountPath\Windows\System32" -Recurse
    Copy-Item -Path "$ScriptsPath\Get-WindowsAutopilotImportGUICommunity.ps1" -Destination "$MountPath\Windows\System32" -Recurse

    Copy-Item -Path "$ToolsPath\CMTrace.exe" -Destination "$MountPath\Windows\System32" -Recurse

    # unmount image and commit changes
    dism /Unmount-Wim /MountDir:$MountPath /Commit

    #Unmount without commit, if mount does not complete properly
    #dism /Unmount-Wim /MountDir:C:\Temp\Virtual\Media\Mount /Discard

    Write-Host "Additional Tools Install Complete" -ForegroundColor Cyan
    Write-Host ""

}

if ($Service3 -eq "No Tools") {
    Write-Host "Perserving Install WIM Servicing Environment" -ForegroundColor Cyan
}


#====WINDOWS INSTALLATION MEDIA SERVICING CONFIRMATION======#
#===========================================================#
# INFORMATION ENVIRONMENT
$InfoOptions = @{
    "1" = "Info"
    "2" = "No Info"
}

do {
    Write-Host ""
    Write-Host "1. Wim Information"
    Write-Host "2. No Wim Information"

    $Choice10 = Read-Host "Select an option"
}
until ($InfoOptions.ContainsKey($Choice10))

$Service4 = $InfoOptions[$Choice10]

if ($Service4 -eq "Info") {

    Write-Host "Gathering WIM Information" -ForegroundColor Cyan
    Write-Host ""

    # gathers image info and indexes from servicing location
    dism /Get-WimInfo /WimFile:$ImagePath\boot.wim
    dism /Get-WimInfo /WimFile:$ImagePath\install.wim
    }

if ($Service4 -eq "No Info") {
    Write-Host "No Information Requested" -ForegroundColor Cyan
}


#====================UPDATE SOURCE MEDIA====================#
#===========================================================#
# UPDATE ENVIRONMENT
$UpdateOptions = @{
    "1" = "Update"
    "2" = "No Update"
}

do {
    Write-Host ""
    Write-Host "1. Update Source"
    Write-Host "2. No Source Update"

    $Choice11 = Read-Host "Select an option"
}
until ($UpdateOptions.ContainsKey($Choice11))

$Service5 = $UpdateOptions[$Choice11]

if ($Service5 -eq "Update") {
    Write-Host "Copying updated WIMs to source" -ForegroundColor Cyan
    Write-Host ""

    # Copy updated .wim to Sources folder
    Copy-Item -Path "$ImagePath\Install.wim" -Destination "$MediaRoot\sources" -Recurse

    # Copy updated .wim to Sources folder
    Copy-Item -Path "$ImagePath\boot.wim" -Destination "$MediaRoot\sources\" -Recurse

    Write-Host "Source Update Complete" -ForegroundColor Cyan
    Write-Host ""
}

if ($Service5 -eq "No Update") {
    Write-Host "No Update Requested" -ForegroundColor Cyan
}


#==========WINDOWS INSTALLATION MEDIA ISO CREATION==========#
#===========================================================#
# ISO UPDATE ENVIRONMENT
$ISOUpdateOptions = @{
    "1" = "Update"
    "2" = "No Update"
}

do {
    Write-Host ""
    Write-Host "1. Update ISO"
    Write-Host "2. No ISO Update"

    $Choice12 = Read-Host "Select an option"
}
until ($ISOUpdateOptions.ContainsKey($Choice12))

$Service6 = $ISOUpdateOptions[$Choice12]

if ($Service6 -eq "Update") {

    $Path = 'C:\Temp\Virtual\Media\Win11_26H2_English_x64-New.iso'

    Write-Host "Searching for ISOs" -ForegroundColor Cyan
    Write-Host ""

    if (Test-Path $Path) {
        Remove-Item $Path -Force
        Write-Host "Deleted: $Path" -ForegroundColor Green
    } else {
        Write-Host "File not found..." -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Creating new ISO with updated Wims"
    }

# Create new ISO with updated .wim's
# ADK Location = "C:\Program Files (x86)\Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\amd64\Oscdimg"
# OSCDIMG.CMD = oscdimg.exe  -m -o -pEF -u1 -udfver102 -bC:\Temp\Virtual\Media\Source\efi\microsoft\boot\efisys.bin C:\Temp\Virtual\Media\Source C:\Temp\Virtual\Media\Win11_25H2_English_x64-New.iso
    
    Start-Sleep -Seconds 5

    #Windows 11 26H2
    Start-Process $ScriptsPath\OSCDIMG.CMD -Wait

    Write-Host "Updated .Iso available. Located - $Media" -ForegroundColor Green
    Write-Host ""
}

# This is done earlier in the script. Leaving this here for t-shooting\development purposes
#Dismount-DiskImage -ImagePath "C:\Temp\Virtual\Media\Win11_25H2_English_x64.iso"

Write-Host "IMPORTANT:" -ForegroundColor Cyan
Write-Host "WITH THIS INSTALLATION MEDIA, USE HYPER-V VM FOR TESTING AUTOPILOT." -ForegroundColor Cyan
Write-Host "SCRIPT IS AVAILABLE TO AUTOMATE HYPER-V INSTALLATION AND AUTOMATED" -ForegroundColor Cyan
Write-Host "VIRTUAL MACHINE CREATION." -ForegroundColor Cyan
Write-Host ""
Write-Host "Scripts available at: https://github.com/Metropolis-Pt3/Hyper-V" -ForegroundColor Cyan
Write-Host ""
Write-Host "WINDOWS ISO SERVICING PROCESS COMPLETE" -ForegroundColor Green

Stop-Transcript
