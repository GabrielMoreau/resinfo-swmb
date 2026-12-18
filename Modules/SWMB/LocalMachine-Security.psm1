##########
# Win 10 / Server 2016 / Server 2019 Initial Setup Script - Tweak library
# Author: Disassembler <disassembler@dasm.cz>
# Version: v3.10, 2020-07-15
# Source: https://github.com/Disassembler0/Win10-Initial-Setup-Script
##########

##########
#region Security Tweaks
##########

################################################################

# Lower UAC level (disabling it completely would break apps)
Function TweakSetUACLow {
	Write-Output "Setting Lowering UAC level..."
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "ConsentPromptBehaviorAdmin" -Type DWord -Value 0
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "PromptOnSecureDesktop" -Type DWord -Value 0
}

# Raise UAC level
Function TweakSetUACHigh {
	Write-Output "Setting Raising UAC level..."
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "ConsentPromptBehaviorAdmin" -Type DWord -Value 5
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "PromptOnSecureDesktop" -Type DWord -Value 1
}

################################################################

# Enable sharing mapped drives between users
Function TweakEnableSharingMappedDrives {
	Write-Output "Enabling sharing mapped drives between users..."
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "EnableLinkedConnections" -Type DWord -Value 1
}

# Disable sharing mapped drives between users
Function TweakDisableSharingMappedDrives {
	Write-Output "Disabling sharing mapped drives between users..."
	Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "EnableLinkedConnections" -ErrorAction SilentlyContinue
}

################################################################

# Disable implicit administrative shares
Function TweakDisableAdminShares {
	Write-Output "Disabling implicit administrative shares..."
	Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanManServer\Parameters" -Name "AutoShareServer" -Type DWord -Value 0
	Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanManServer\Parameters" -Name "AutoShareWks" -Type DWord -Value 0
}

# Enable implicit administrative shares
Function TweakEnableAdminShares {
	Write-Output "Enabling implicit administrative shares..."
	Remove-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanManServer\Parameters" -Name "AutoShareServer" -ErrorAction SilentlyContinue
	Remove-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanManServer\Parameters" -Name "AutoShareWks" -ErrorAction SilentlyContinue
}

################################################################

# Disable Firewall
Function TweakDisableFirewall {
	Write-Output "Disabling Firewall..."
	If (!(Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\StandardProfile")) {
		New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\StandardProfile" -Force | Out-Null
	}
	If (!(Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile")) {
		New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile" -Force | Out-Null
	}
	If (!(Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile")) {
		New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" -Force | Out-Null
	}
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\StandardProfile" -Name "EnableFirewall" -Type DWord -Value 0
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile" -Name "EnableFirewall" -Type DWord -Value 0
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" -Name "EnableFirewall" -Type DWord -Value 0
}

# Enable Firewall
Function TweakEnableFirewall {
	Write-Output "Enabling Firewall..."
	Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\StandardProfile" -Name "EnableFirewall" -ErrorAction SilentlyContinue
	Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile" -Name "EnableFirewall" -ErrorAction SilentlyContinue
	Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" -Name "EnableFirewall" -ErrorAction SilentlyContinue
}

################################################################

# Hide Windows Defender SysTray icon
Function TweakHideDefenderTrayIcon {
	Write-Output "Hiding Windows Defender SysTray icon..."
	If (!(Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\Systray")) {
		New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\Systray" -Force | Out-Null
	}
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\Systray" -Name "HideSystray" -Type DWord -Value 1
	If ([System.Environment]::OSVersion.Version.Build -eq 14393) {
		Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -Name "WindowsDefender" -ErrorAction SilentlyContinue
	} ElseIf ([System.Environment]::OSVersion.Version.Build -ge 15063) {
		Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -Name "SecurityHealth" -ErrorAction SilentlyContinue
	}
}

# Show Windows Defender SysTray icon
Function TweakShowDefenderTrayIcon {
	Write-Output "Showing Windows Defender SysTray icon..."
	Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\Systray" -Name "HideSystray" -ErrorAction SilentlyContinue
	If ([System.Environment]::OSVersion.Version.Build -eq 14393) {
		Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -Name "WindowsDefender" -Type ExpandString -Value "`"%ProgramFiles%\Windows Defender\MSASCuiL.exe`""
	} ElseIf ([System.Environment]::OSVersion.Version.Build -ge 15063 -And [System.Environment]::OSVersion.Version.Build -le 17134) {
		Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -Name "SecurityHealth" -Type ExpandString -Value "%ProgramFiles%\Windows Defender\MSASCuiL.exe"
	} ElseIf ([System.Environment]::OSVersion.Version.Build -ge 17763) {
		Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -Name "SecurityHealth" -Type ExpandString -Value "%windir%\system32\SecurityHealthSystray.exe"
	}
}

################################################################

# Disable Windows Defender
Function TweakDisableDefender {
	Write-Output "Disabling Windows Defender..."
	If (!(Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender")) {
		New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender" -Force | Out-Null
	}
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender" -Name "DisableAntiSpyware" -Type DWord -Value 1
	If ([System.Environment]::OSVersion.Version.Build -eq 14393) {
		Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -Name "WindowsDefender" -ErrorAction SilentlyContinue
	} ElseIf ([System.Environment]::OSVersion.Version.Build -ge 15063) {
		Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -Name "SecurityHealth" -ErrorAction SilentlyContinue
	}
}

# Enable Windows Defender
Function TweakEnableDefender {
	Write-Output "Enabling Windows Defender..."
	Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender" -Name "DisableAntiSpyware" -ErrorAction SilentlyContinue
	If ([System.Environment]::OSVersion.Version.Build -eq 14393) {
		Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -Name "WindowsDefender" -Type ExpandString -Value "`"%ProgramFiles%\Windows Defender\MSASCuiL.exe`""
	} ElseIf ([System.Environment]::OSVersion.Version.Build -ge 15063 -And [System.Environment]::OSVersion.Version.Build -le 17134) {
		Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -Name "SecurityHealth" -Type ExpandString -Value "%ProgramFiles%\Windows Defender\MSASCuiL.exe"
	} ElseIf ([System.Environment]::OSVersion.Version.Build -ge 17763) {
		Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -Name "SecurityHealth" -Type ExpandString -Value "%windir%\system32\SecurityHealthSystray.exe"
	}
}

################################################################

# Disable Windows Defender Cloud
Function TweakDisableDefenderCloud {
	Write-Output "Disabling Windows Defender Cloud..."
	If (!(Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet")) {
		New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" -Force | Out-Null
	}
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" -Name "SpynetReporting" -Type DWord -Value 0
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" -Name "SubmitSamplesConsent" -Type DWord -Value 2
}

# Enable Windows Defender Cloud
Function TweakEnableDefenderCloud {
	Write-Output "Enabling Windows Defender Cloud..."
	Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" -Name "SpynetReporting" -ErrorAction SilentlyContinue
	Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" -Name "SubmitSamplesConsent" -ErrorAction SilentlyContinue
}

################################################################

# Enable Controlled Folder Access (Defender Exploit Guard feature) - Applicable since 1709, requires Windows Defender to be enabled
Function TweakEnableCtrldFolderAccess {
	Write-Output "Enabling Controlled Folder Access..."
	Set-MpPreference -EnableControlledFolderAccess Enabled -ErrorAction SilentlyContinue
}

# Disable Controlled Folder Access (Defender Exploit Guard feature) - Applicable since 1709, requires Windows Defender to be enabled
Function TweakDisableCtrldFolderAccess {
	Write-Output "Disabling Controlled Folder Access..."
	Set-MpPreference -EnableControlledFolderAccess Disabled -ErrorAction SilentlyContinue
}

################################################################

# VBS (Virtualization-Based Security)
# RequirePlatformSecurityFeatures : 1 -> Need Secure Boot
# RequirePlatformSecurityFeatures : 3 -> Need Secure Boot and DMA

# Enable
Function TweakEnableVBS { # RESINFO
	Write-Output "Enabling VBS - Virtualization-Based Security..."
	$RegPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard'
	If (!(Test-Path $RegPath)) {
		New-Item -Path $RegPath -Force | Out-Null
	}
	Set-ItemProperty -Path $RegPath -Name 'EnableVirtualizationBasedSecurity' -Type DWord -Value 1
	Set-ItemProperty -Path $RegPath -Name 'RequirePlatformSecurityFeatures'   -Type DWord -Value 1
}

# Disable
Function TweakDisableVBS { # RESINFO
	Write-Output "Disabling VBS - Virtualization-Based Security..."
	$RegPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard'
	Remove-ItemProperty -Path $RegPath -Name "EnableVirtualizationBasedSecurity" -ErrorAction SilentlyContinue
	Remove-ItemProperty -Path $RegPath -Name "RequirePlatformSecurityFeatures"   -ErrorAction SilentlyContinue
}

# View
Function TweakViewVBS { # RESINFO
	Write-Output "Viewing VBS - Virtualization-Based Security (not exist: Disable (Default), 1: Enable (Recommended))..."
	$RegPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard'
	$RegFields = @{
		'EnableVirtualizationBasedSecurity' = @{
			OkValues = @(1)
			DisplayName = 'EnableVirtBasedSecurity'
			Description = 'VBS - Virtualization-Based Security'
			Remediation = 'EnableVBS and Reboot'
		}
		'RequirePlatformSecurityFeatures' = @{
			OkValues = @(1)
			Description = 'VBS - Virtualization-Based Security - Configuration'
			Remediation = 'EnableVBS'
		}
	}
	SWMB_GetRegistrySettings -Path $RegPath -Rules $RegFields | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')

	$DeviceGuard = Get-CimInstance -ClassName 'Win32_DeviceGuard' -Namespace 'root\Microsoft\Windows\DeviceGuard'
	$Hash = [ordered]@{}
	$Hash['VBSRunning'] = $DeviceGuard.VirtualizationBasedSecurityStatus
	# 0 { ‘Disabled’ }
	# 1 { ‘Enabled but not running’ }
	# 2 { ‘Running’ }
	$Rules = @{
		'VBSRunning' = @{
			OkValues = @(2)
			Description = 'VBS - Virtualization-Based Security - Running'
			Remediation = 'EnableVBS and Reboot'
		}
	}
	SWMB_GetHashSettings -Hash $Hash -Rules $Rules | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# HVCI (Hypervisor-Protected Code Integrity)
# Protects the Windows kernel against malicious or unauthorized code by enforcing code integrity in an isolated, hypervisor-protected environment
#
# Enable Core Isolation Memory Integrity - Part of Windows Defender System Guard virtualization-based security - Applicable since 1803
# Warning: This may cause old applications and drivers to crash or even cause BSOD
# Problems were confirmed with old video drivers (Intel HD Graphics for 2nd gen., Radeon HD 6850), and old antivirus software (Kaspersky Endpoint Security 10.2, 11.2)

# Enable
Function TweakEnableCIMemoryIntegrity { # OBSOLETE
	Write-Output "Enabling [Warning] obsolete tweak EnableCIMemoryIntegrity, now use EnableHVCI"
	TweakEnableHVCI
}

# Disable
Function TweakDisableCIMemoryIntegrity { # OBSOLETE
	Write-Output "Disabling  [Warning] obsolete tweak DisableCIMemoryIntegrity, now use DisableHVCI"
	TweakDisableHVCI
}

# Enable
Function TweakEnableHVCI { # RESINFO
	Write-Output "Enabling HVCI - Hypervisor-Protected Code Integrity..."
	$RegPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity'
	If (!(Test-Path $RegPath)) {
		New-Item -Path $RegPath -Force | Out-Null
	}
	Set-ItemProperty -Path $RegPath -Name "Enabled" -Type DWord -Value 1
}

# Disable
Function TweakDisableHVCI { # RESINFO
	Write-Output "Disabling HVCI - Hypervisor-Protected Code Integrity..."
	$RegPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity'
	Remove-ItemProperty -Path $RegPath -Name "Enabled" -ErrorAction SilentlyContinue
}

# View
Function TweakViewHVCI { # RESINFO
	Write-Output "Viewing HVCI - Hypervisor-Protected Code Integrity (not exist: Disable (Default), 1: Enable (Recommended))..."
	$RegPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity'
	$RegFields = @{
		'Enabled' = @{
			OkValues = @(1)
			Description = 'HVCI - Hypervisor-Protected Code Integrity - Configuration'
			Remediation = 'EnableHVCI and Reboot'
		}
	}
	SWMB_GetRegistrySettings -Path $RegPath -Rules $RegFields | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')

	$DeviceGuard = Get-CimInstance -ClassName 'Win32_DeviceGuard' -Namespace 'root\Microsoft\Windows\DeviceGuard'
	$Hash = [ordered]@{}
	$Hash['HVCIRunning'] = $DeviceGuard.SecurityServicesRunning -contains 2
	$Rules = @{
		'HVCIRunning' = @{
			OkValues = @($True)
			Description = 'HVCI - Hypervisor-Protected Code Integrity - Running'
			Remediation = 'EnableHVCI and Reboot'
		}
	}
	SWMB_GetHashSettings -Hash $Hash -Rules $Rules | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# Enable Windows Defender Application Guard - Applicable since 1709 Enterprise and 1803 Pro. Not applicable to Server
# Not supported on VMs and VDI environment. Check requirements on https://docs.microsoft.com/en-us/windows/security/threat-protection/windows-defender-application-guard/reqs-wd-app-guard
Function TweakEnableDefenderAppGuard {
	Write-Output "Enabling Windows Defender Application Guard..."
	Enable-WindowsOptionalFeature -online -FeatureName "Windows-Defender-ApplicationGuard" -NoRestart -WarningAction SilentlyContinue | Out-Null
}

# Disable Windows Defender Application Guard - Applicable since 1709 Enterprise and 1803 Pro. Not applicable to Server
Function TweakDisableDefenderAppGuard {
	Write-Output "Disabling Windows Defender Application Guard..."
	Disable-WindowsOptionalFeature -online -FeatureName "Windows-Defender-ApplicationGuard" -NoRestart -WarningAction SilentlyContinue | Out-Null
}

################################################################

# Windows Script Host (execution of *.vbs scripts and alike)
# BSI SiSyPHuS Win10 https://www.bsi.bund.de/SharedDocs/Downloads/EN/BSI/Cyber-Security/SiSyPHuS/AP11/Hardening_Guideline.pdf

# Disable
Function TweakDisableScriptHost {
	Write-Output "Disabling Windows Script Host..."
	$RegPath = 'HKLM:\SOFTWARE\Microsoft\Windows Script Host\Settings'
	Set-ItemProperty -Path $RegPath -Name "Enabled" -Type DWord -Value 0
}

# Enable
Function TweakEnableScriptHost {
	Write-Output "Enabling Windows Script Host..."
	$RegPath = 'HKLM:\SOFTWARE\Microsoft\Windows Script Host\Settings'
	Remove-ItemProperty -Path $RegPath -Name "Enabled" -ErrorAction SilentlyContinue
}

# View
Function TweakViewScriptHost { # RESINFO
	Write-Output "Viewing Windows Script Host (not exist: Enable, 0: Disable (Recommended))..."
	$RegPath = 'HKLM:\SOFTWARE\Microsoft\Windows Script Host\Settings'
	$RegFields = @{
		'Enabled' = @{
			OkValues = @(2)
			Description = "Location access for Windows UWP apps"
			Remediation = "DisableScriptHost"
		}
	}
	SWMB_GetRegistrySettings -Path $RegPath -Rules $RegFields | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# Enable strong cryptography for old versions of .NET Framework (4.6 and newer have strong crypto enabled by default)
# https://docs.microsoft.com/en-us/dotnet/framework/network-programming/tls#schusestrongcrypto
Function TweakEnableDotNetStrongCrypto {
	Write-Output "Enabling .NET strong cryptography..."
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\.NETFramework\v4.0.30319" -Name "SchUseStrongCrypto" -Type DWord -Value 1
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Wow6432Node\Microsoft\.NETFramework\v4.0.30319" -Name "SchUseStrongCrypto" -Type DWord -Value 1
}

# Disable strong cryptography for old versions of .NET Framework
Function TweakDisableDotNetStrongCrypto {
	Write-Output "Disabling .NET strong cryptography..."
	Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\.NETFramework\v4.0.30319" -Name "SchUseStrongCrypto" -ErrorAction SilentlyContinue
	Remove-ItemProperty -Path "HKLM:\SOFTWARE\Wow6432Node\Microsoft\.NETFramework\v4.0.30319" -Name "SchUseStrongCrypto" -ErrorAction SilentlyContinue
}

################################################################

# Enable Meltdown (CVE-2017-5754) compatibility flag - Required for January and February 2018 Windows updates
# This flag is normally automatically enabled by compatible antivirus software (such as Windows Defender).
# Use the tweak only if you have confirmed that your AV is compatible but unable to set the flag automatically or if you don't use any AV at all.
# As of March 2018, the compatibility check has been lifted for security updates.
# See https://support.microsoft.com/en-us/help/4072699/windows-security-updates-and-antivirus-software for details
Function TweakEnableMeltdownCompatFlag {
	Write-Output "Enabling Meltdown (CVE-2017-5754) compatibility flag..."
	If (!(Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\QualityCompat")) {
		New-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\QualityCompat" | Out-Null
	}
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\QualityCompat" -Name "cadca5fe-87d3-4b96-b7fb-a231484277cc" -Type DWord -Value 0
}

# Disable Meltdown (CVE-2017-5754) compatibility flag
Function TweakDisableMeltdownCompatFlag {
	Write-Output "Disabling Meltdown (CVE-2017-5754) compatibility flag..."
	Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\QualityCompat" -Name "cadca5fe-87d3-4b96-b7fb-a231484277cc" -ErrorAction SilentlyContinue
}

################################################################

# Enable F8 boot menu options
Function TweakEnableF8BootMenu {
	Write-Output "Enabling F8 boot menu options..."
	bcdedit /set `{current`} BootMenuPolicy Legacy | Out-Null
}

# Disable F8 boot menu options
Function TweakDisableF8BootMenu {
	Write-Output "Disabling F8 boot menu options..."
	bcdedit /set `{current`} BootMenuPolicy Standard | Out-Null
}

################################################################

# Disable automatic recovery mode during boot
# This causes boot process to always ignore startup errors and attempt to boot normally
# It is still possible to interrupt the boot and enter recovery mode manually. In order to disable even that, apply also DisableRecoveryAndReset tweak
Function TweakDisableBootRecovery {
	Write-Output "Disabling automatic recovery mode during boot..."
	bcdedit /set `{current`} BootStatusPolicy IgnoreAllFailures | Out-Null
}

# Enable automatic entering recovery mode during boot
# This allows the boot process to automatically enter recovery mode when it detects startup errors (default behavior)
Function TweakEnableBootRecovery {
	Write-Output "Enabling automatic recovery mode during boot..."
	bcdedit /deletevalue `{current`} BootStatusPolicy | Out-Null
}

################################################################

# Disable System Recovery and Factory reset
# Warning: This tweak completely removes the option to enter the system recovery during boot and the possibility to perform a factory reset
Function TweakDisableRecoveryAndReset {
	Write-Output "Disabling System Recovery and Factory reset..."
	reagentc /disable 2>&1 | Out-Null
}

# Enable System Recovery and Factory reset
Function TweakEnableRecoveryAndReset {
	Write-Output "Enabling System Recovery and Factory reset..."
	reagentc /enable 2>&1 | Out-Null
}

################################################################

# Data Execution Prevention (DEP) must be configured for at least OptOut
# W11 STIG V-253283 https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253283
# OptIn:     Only Windows
# OptOut:    Everything except exceptions
# AlwaysOn:  Everything
# AlwaysOff: Nothing

# Set Data Execution Prevention (DEP) policy to AlwaysOn
Function TweakSetDEPAlwaysOn { # RESINFO
	Write-Output "Setting Data Execution Prevention (DEP) policy to AlwaysOn..."
	If ((Get-CimInstance Win32_OperatingSystem).DataExecutionPrevention_Available) {
		bcdedit /set '{current}' nx AlwaysOn | Out-Null
	}
}

# Set Data Execution Prevention (DEP) policy to OptOut - Turn on DEP for all 32-bit applications except manually excluded. 64-bit applications have DEP always on.
Function TweakSetDEPOptOut { # RESINFO
	Write-Output "Setting Data Execution Prevention (DEP) policy to OptOut..."
	If ((Get-CimInstance Win32_OperatingSystem).DataExecutionPrevention_Available) {
		bcdedit /set '{current}' nx OptOut | Out-Null
	}
}

# Set Data Execution Prevention (DEP) policy to OptIn - Turn on DEP only for essential 32-bit Windows executables and manually included applications. 64-bit applications have DEP always on.
Function TweakSetDEPOptIn { # RESINFO
	Write-Output "Setting Data Execution Prevention (DEP) policy to OptIn..."
	If ((Get-CimInstance Win32_OperatingSystem).DataExecutionPrevention_Available) {
		bcdedit /set '{current}' nx OptIn | Out-Null
	}
}

# View
Function TweakViewDEP { # RESINFO
	Write-Output "Viewing DEP (Data Execution Prevention) (AlwaysOff, OptIn, OptOut: Recommended, AlwaysOn: Better)..."
	$Hash = [ordered]@{}
	$Hash['DEP'] = $Null
	If ((Get-CimInstance Win32_OperatingSystem).DataExecutionPrevention_Available) {
		$CurrentNx = (bcdedit /enum '{current}' 2> $Null | Select-String "^\s*nx\s+").Line -replace "^\s*nx\s+", ""
		$Hash['DEP'] = $CurrentNx
	}
	$Rules = @{
		'DEP' = @{
			OkValues = @('AlwaysOn', 'OptOut')
			Description = "Data Execution Prevention (DEP)"
			Remediation = "SetDEPOptOut or SetDEPAlwaysOn (W11 STIG V-253283)"
		}
	}
	SWMB_GetHashSettings -Hash $Hash -Rules $Rules | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################
# 2022/02/02 - Enable is better
# ASLR (Address Space Layout Randomisation)
# Randomize memory allocations (Bottom-Up ASLR), must be on - W10 STIG V-220874 https://www.stigqter.com/stigs/SV-220874r569187_rule.html
# Disable ASLR for Easier Malware Debugging
# Disable : HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\MoveImages and set its value to 0x00000000.
# https://oalabs.openanalysis.net/2019/06/12/disable-aslr-for-easier-malware-debugging/

# Enable
Function TweakEnableASLR { # RESINFO
	Write-Output "Enabling (Turn On) ASLR (Address Space Layout Randomisation)..."
	Remove-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "MoveImages" -ErrorAction SilentlyContinue
}

# Disable
Function TweakDisableASLR { # RESINFO
	Write-Output "Disabling (Turn Off) ASLR (Address Space Layout Randomisation)..."
	If (!(Test-Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management")) {
		New-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Force | Out-Null
	}
	Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "MoveImages" -Type DWord -Value 0
}

# View
Function TweakViewASLR { # RESINFO
	Write-Output "Viewing ASLR (Address Space Layout Randomisation) (not exist: Enable, 0: Disable)..."
	$RegPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"
	$RegFields = @{
		MoveImages = @{
			OkValues = @($Null)
			Description = "ASLR (Address Space Layout Randomisation)"
			Remediation = "DisableASLR (W10 STIG V-220874)"
		}
	}
	SWMB_GetRegistrySettings -Path $RegPath -Rules $RegFields | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# Disable SMB client to use insecure guest logons to an SMB server
# https://admx.help/?Category=Windows_10_2016&Policy=Microsoft.Policies.LanmanWorkstation::Pol_EnableInsecureGuestLogons
# https://docs.microsoft.com/en-us/windows-hardware/customize/desktop/unattend/microsoft-windows-workstationservice-allowinsecureguestauth
# W11 STIG V-253360 https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253360

# Disable
Function TweakDisableInsecureGuestLogons { # RESINFO
	Write-Output "Disabling (reject) SMB client to use insecure guest logons to an SMB server (default)..."
	$RegPath = 'HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters'
	Remove-ItemProperty -Path $RegPath -Name "AllowInsecureGuestAuth" -ErrorAction SilentlyContinue
}

# Enable
Function TweakEnableInsecureGuestLogons { # RESINFO
	Write-Output "Enabling (allow) SMB client to use insecure guest logons to an SMB server..."
	$RegPath = 'HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters'
	If (!(Test-Path $RegPath)) {
		New-Item -Path $RegPath -Force | Out-Null
	}
	Set-ItemProperty -Path $RegPath -Name "AllowInsecureGuestAuth" -Value 1
}


# View
Function TweakViewInsecureGuestLogons { # RESINFO
	Write-Output "Viewing SMB client to use insecure guest logons to an SMB server (0 or not exist: Disable, 1: Enable)..."
	$RegPath = 'HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters'
	$RegFields = @{
		AllowInsecureGuestAuth = @{
			OkValues = @(0, $Null)
			Description = "Insecure guest logons to an SMB server"
			Remediation = "DisableInsecureGuestLogons (W11 STIG V-253360)"
		}
	}
	SWMB_GetRegistrySettings -Path $RegPath -Rules $RegFields | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# https://techcommunity.microsoft.com/blog/filecab/configure-smb-signing-with-confidence/2418102
# https://firesecure.fr/activer-les-signatures-smb/
# https://www.blumira.com/integration/how-to-configure-smb-signing/
# HKLM:\Software\Policies\Microsoft\Windows\LanmanWorkstation
# HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters
# Windows SMB client must be configured to always perform SMB packet signing
# Require SMB client to sign message - W11 STIG V-253449 https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253449

# Enable SMBClientSigning
Function TweakEnableSMBClientSigning { # RESINFO
	Write-Output "Enabling (require) SMB client to use signing messages..."
	#$RegPath = 'HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters'
	#If (!(Test-Path $RegPath)) {
	#	New-Item -Path $RegPath -Force | Out-Null
	#}
	#Set-ItemProperty -Path $RegPath -Name "EnableSecuritySignature" -Value 1
	#Set-ItemProperty -Path $RegPath -Name "RequireSecuritySignature" -Value 1
	Set-SmbClientConfiguration -EnableSecuritySignature $True -Force
	Set-SmbClientConfiguration -RequireSecuritySignature $True -Force
}

# Disable (default)
Function TweakDisableSMBClientSigning { # RESINFO
	Write-Output "Disabling (so allow) SMB client to use only signing messages..."
	#$RegPath = 'HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters'
	#If (Test-Path $RegPath) {
	#	ForEach ($Field in 'EnableSecuritySignature', 'RequireSecuritySignature') {
	#		Remove-ItemProperty -Path $RegPath -Name "$Field" -ErrorAction SilentlyContinue
	#	}
	#}
	Set-SmbClientConfiguration -EnableSecuritySignature $False -Force
	Set-SmbClientConfiguration -RequireSecuritySignature $False -Force
}

# View
Function TweakViewSMBClientSigning { # RESINFO
	Write-Output "Viewing (require) SMB client to use signing messages (0 or not exist: Disable, 1: Enable)..."
	$Hash = @{}
	$Rules = [ordered]@{
		EnableSecuritySignature = @{
			OkValues = @($True)
			Description = "Enable Security Signature"
			Remediation = "EnableSMBClientSigning and reboot"
		}
		RequireSecuritySignature = @{
			OkValues = @($True)
			Description = "Require Security Signature"
			Remediation = "EnableSMBClientSigning and reboot"
		}
	}
	ForEach ($Feature in $Rules.keys) {
		$Hash[$Feature] = (Get-SmbClientConfiguration).$Feature
	}
	SWMB_GetHashSettings -Hash $Hash -Rules $Rules | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# https://techcommunity.microsoft.com/blog/filecab/configure-smb-signing-with-confidence/2418102
# Windows SMB server must be configured to always perform SMB packet signing
# Require SMB server to sign message - W11 STIG V-253451 https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253451

# Enable
Function TweakEnableSMBServerSigning { # RESINFO
	Write-Output "Enabling (require) SMB server to use signing messages..."
	Set-SmbServerConfiguration `
		-EnableSecuritySignature $True `
		-RequireSecuritySignature $True `
		-Force
}

# Disable
Function TweakDisableSMBServerSigning { # RESINFO
	Write-Output "Disabling (so allow) SMB server to use signing messages..."
	Set-SmbServerConfiguration `
		-EnableSecuritySignature $False `
		-RequireSecuritySignature $False `
		-Force
}

# View
Function TweakViewSMBServerSigning { # RESINFO
	Write-Output "Viewing (require) SMB server to use signing messages (0 or not exist: Disable, 1: Enable (Recommended))..."
	$Hash = @{}
	$Rules = [ordered]@{
		EnableSecuritySignature = @{
			OkValues = @($True)
			Description = "Enable Security Signature"
			Remediation = "EnableSMBServerSigning and reboot"
		}
		RequireSecuritySignature = @{
			OkValues = @($True)
			Description = "Require Security Signature"
			Remediation = "EnableSMBServerSigning and reboot"
		}
	}
	ForEach ($Feature in $Rules.keys) {
		$Hash[$Feature] = (Get-SmbServerConfiguration).$Feature
	}
	SWMB_GetHashSettings -Hash $Hash -Rules $Rules | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# Disable offering of drivers through network
# Prevent device metadata retrieval from the Internet
# https://www.windows-security.org/ea9773339e846046b904be53f19e009e/prevent-device-metadata-retrieval-from-the-internet

# Disable
Function TweakDisableAutoloadDriver { # RESINFO
	Write-Output "Disabling autoload driver from network..."
	$RegPath = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Device Metadata'
	If (!(Test-Path $RegPath)) {
		New-Item -Path $RegPath -Force | Out-Null
	}
	Set-ItemProperty -Path $RegPath -Name "PreventDeviceMetadataFromNetwork" -Type DWord -Value 1
}

# Enable
Function TweakEnableAutoloadDriver { # RESINFO
	Write-Output "Enabling autoload driver from network..."
	$RegPath = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Device Metadata'
	Remove-ItemProperty -Path $RegPath -Name "PreventDeviceMetadataFromNetwork" -ErrorAction SilentlyContinue
}

# View
Function TweakViewAutoloadDriver { # RESINFO
	Write-Output "Viewing Autoload driver from network (0 or not exist: Enable, 1: Disable)..."
	$RegPath = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Device Metadata'
	$RegFields = @{
		PreventDeviceMetadataFromNetwork = @{
			OkValues = @(1)
			Description = "Prevent device metadata retrieval from the Internet "
			Remediation = "DisableAutoloadDriver"
		}
	}
	SWMB_GetRegistrySettings -Path $RegPath -Rules $RegFields | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# User must be prompted for a password on resume (battery or plugged in)
# W11 STIG V-253380 https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253380
# W11 STIG V-253381 https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253381

# Enable
Function TweakEnablePasswordOnResume { # RESINFO
	Write-Output "Enabling (prompt) password on resume (plugged in and battery)..."
	$RegPath = 'HKLM:\SOFTWARE\Policies\Microsoft\Power\PowerSettings\0e796bdb-100d-47d6-a2d5-f7d2daa51f51'
	$RegFields = @("DCSettingIndex", "ACSettingIndex")

	If (!(Test-Path $RegPath)) {
		New-Item -Path $RegPath -Force | Out-Null
	}
	ForEach ($Field in $RegFields) {
		Set-ItemProperty -Path $RegPath -Name $Field -Type DWord -Value 1
	}
}

# Disable
Function TweakDisablePasswordOnResume { # RESINFO
	Write-Output "Disabling (prompt) password on resume (plugged in and battery)..."
	$RegPath = 'HKLM:\SOFTWARE\Policies\Microsoft\Power\PowerSettings\0e796bdb-100d-47d6-a2d5-f7d2daa51f51'
	$RegFields = @("DCSettingIndex", "ACSettingIndex")

	If (Test-Path $RegPath) {
		ForEach ($Field in $RegFields) {
			Remove-ItemProperty -Path $RegPath -Name $Field -ErrorAction SilentlyContinue
		}
	}
}

# View
Function TweakViewPasswordOnResume { # RESINFO
	Write-Output "Viewing (prompt) password on resume (0 or not exist: Disable (Default), 1: Enable (Recommended))..."
	$RegPath = 'HKLM:\SOFTWARE\Policies\Microsoft\Power\PowerSettings\0e796bdb-100d-47d6-a2d5-f7d2daa51f51'
	$RegFields = @{
		ACSettingIndex = @{
			OkValues = @(1)
			Description = "Prompt for a password on resume on plugged in"
			Remediation = "EnablePasswordOnResume (W11 STIG V-253381)"
		}
		DCSettingIndex = @{
			OkValues = @(1)
			Description = "Prompt for a password on resume on battery"
			Remediation = "EnablePasswordOnResume (W11 STIG V-253380)"
		}
	}
	SWMB_GetRegistrySettings -Path $RegPath -Rules $RegFields | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# Turn off hybrid sleep
# https://admx.help/?Category=Windows_10_2016&Policy=Microsoft.Policies.PowerManagement::DCStandbyWithHiberfileEnable_2
# https://admx.help/?Category=Windows_10_2016&Policy=Microsoft.Policies.PowerManagement::ACStandbyWithHiberfileEnable_2

# Disable
Function TweakDisableHybridSleep { # RESINFO
	Write-Output "Disabling (Turn Off) hybrid sleep (plugged in and battery)..."
	If (!(Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\Power\PowerSettings\94ac6d29-73ce-41a6-809f-6363ba21b47e")) {
		New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Power\PowerSettings\94ac6d29-73ce-41a6-809f-6363ba21b47e" -Force | Out-Null
	}
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Power\PowerSettings\94ac6d29-73ce-41a6-809f-6363ba21b47e" -Name "ACSettingIndex" -Type DWord -Value 0
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Power\PowerSettings\94ac6d29-73ce-41a6-809f-6363ba21b47e" -Name "DCSettingIndex" -Type DWord -Value 0
}

# Enable
Function TweakEnableHybridSleep { # RESINFO
	Write-Output "Enabling (Turn On) hybrid sleep (plugged in and battery)..."
	If (!(Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\Power\PowerSettings\94ac6d29-73ce-41a6-809f-6363ba21b47e")) {
		New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Power\PowerSettings\94ac6d29-73ce-41a6-809f-6363ba21b47e" -Force | Out-Null
	}
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Power\PowerSettings\94ac6d29-73ce-41a6-809f-6363ba21b47e" -Name "ACSettingIndex" -Type DWord -Value 1
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Power\PowerSettings\94ac6d29-73ce-41a6-809f-6363ba21b47e" -Name "DCSettingIndex" -Type DWord -Value 1
}

################################################################

# Windows_FW_Rules_DR11
# GPO Configuration Ordinateur / Paramètres Windows / Paramètres de sécurité / Pare-feu Windows avec sécurité avancée
# Paramètres du profil de domaine | Paramètres du profil privé | Paramètres du profil public

# Disable Firewall
Function TweakDisableDomainProfile { # RESINFO
	Write-Output "Disabling Domain Profile..."
	If (!(Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile")) {
		New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile" -Force | Out-Null
	}
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile" -Name "EnableFirewall" -Type DWord -Value 0
}

# Enable Firewall
Function TweakEnableDomainProfile { # RESINFO
	Write-Output "Enabling Domain Profile..."
	If (!(Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile")) {
		New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile" -Force | Out-Null
	}
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile" -Name "EnableFirewall" -Type DWord -Value 1
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile" -Name "DefaultInboundAction" -Type DWord -Value 1
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile" -Name "DefaultOutboundAction" -Type DWord -Value 0
}

################################################################

Function TweakDisablePrivateProfile { # RESINFO
	Write-Output "Disabling Private Profile..."
	If (!(Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile")) {
		New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile" -Force | Out-Null
	}
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile" -Name "EnableFirewall" -Type DWord -Value 0
}

Function TweakEnablePrivateProfile { # RESINFO
	Write-Output "Enabling Private Profile..."
	If (!(Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile")) {
		New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile" -Force | Out-Null
	}
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile" -Name "EnableFirewall" -Type DWord -Value 1
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile" -Name "DefaultInboundAction" -Type DWord -Value 1
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile" -Name "DefaultOutboundAction" -Type DWord -Value 0
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile" -Name "DoNotAllowExceptions" -Type DWord -Value 1
}

################################################################

Function TweakDisablePublicProfile { # RESINFO
	Write-Output "Disabling Public Profile..."
	If (!(Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile")) {
		New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" -Force | Out-Null
	}
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" -Name "EnableFirewall" -Type DWord -Value 0
}

Function TweakEnablePublicProfile { # RESINFO
	Write-Output "Enabling Public Profile..."
	If (!(Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile")) {
		New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" -Force | Out-Null
	}
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" -Name "EnableFirewall" -Type DWord -Value 1
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" -Name "DefaultInboundAction" -Type DWord -Value 1
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" -Name "DefaultOutboundAction" -Type DWord -Value 0
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" -Name "AllowLocalPolicyMerge" -Type DWord -Value 1
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" -Name "AllowLocalIPsecPolicyMerge" -Type DWord -Value 1
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" -Name "DisableNotifications" -Type DWord -Value 0
	Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" -Name "DoNotAllowExceptions" -Type DWord -Value 1
}

################################################################

# Cloud
# Computer configuration / Windows settings / Security settings / Local policies / Security options / Accounts : Block Microsoft accounts / Users cannot add or log in to Microsoft accounts
# [fr] Configuration Ordinateur / Paramètres Windows / Paramètres de Sécurité / Stratégies Locales / Options de sécurité / Comptes : Bloquer les comptes Microsoft /  Les utilisateurs ne peuvent pas ajouter de comptes Microsoft ni se connecter avec ces derniers

# Disable
Function TweakDisableMicrosoftAccount { # RESINFO
	Write-Output "Disabling (Block) Microsoft Account..."
	$RegPath = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
	If (!(Test-Path $RegPath)) {
		New-Item -Path $RegPath -Force | Out-Null
	}
	Set-ItemProperty -Path $RegPath -Name "NoConnectedUser" -Type DWord -Value 3
}

# Enable
Function TweakEnableMicrosoftAccount { # RESINFO
	Write-Output "Enabling Microsoft Account..."
	$RegPath = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
	If (!(Test-Path $RegPath)) {
		New-Item -Path $RegPath -Force | Out-Null
	}
	Set-ItemProperty -Path $RegPath -Name "NoConnectedUser" -Type DWord -Value 0
}

# View
Function TweakViewMicrosoftAccount { # RESINFO
	Write-Output "Viewing Microsoft Account(0: Enable (Default), 3: Disable (Recommended))..."
	$RegPath = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
	$RegFields = @{
		NoConnectedUser = @{
			OkValues = @(3)
			Description = "Users cannot add or log in to a Microsoft accounts"
			Remediation = "DisableMicrosoftAccount (CNRS)"
		}
	}
	SWMB_GetRegistrySettings -Path $RegPath -Rules $RegFields | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# See https://gricad-gitlab.univ-grenoble-alpes.fr/legi/soft/trokata/winsoft-main/-/blob/main/windows11update/pre-install.ps1
# Force a registry key so that hardware not supported for accepting Windows 11 upgrades can continue to benefit from updates (use at your own risk).
# This only applies to machines already running Windows 11.
# This tweak does nothing for computers running Windows 10 (build < 22000).

# Disable
Function TweakDisableUpgradesOnUnsupportedHard { # RESINFO
	Write-Output "Disabling Windows 11 upgrades with unsupported hardware..."
	If ([System.Environment]::OSVersion.Version.Build -ge 22000) {
		Remove-ItemProperty -Path "HKLM:\SYSTEM\Setup\MoSetup" -Name "AllowUpgradesWithUnsupportedTPMOrCPU" -ErrorAction SilentlyContinue
	}
}

# Enable
Function TweakEnableUpgradesOnUnsupportedHard { # RESINFO
	Write-Output "Enabling Windows 11 upgrades with unsupported hardware..."
	If ([System.Environment]::OSVersion.Version.Build -ge 22000) {
		[cultureinfo]::CurrentUICulture='en-US'
		$CheckTPM_Version = (Get-Tpm).ManufacturerVersionFull20
		If (($CheckTPM_Version -like '*not supported*') -Or ($CheckTPM_Version -like '*non pris*')) {
			Write-Output ' TPM not 2.0 - registry bypass force'
			If (!(Test-Path 'HKLM:\SYSTEM\Setup\MoSetup')) {
				New-Item -Path 'HKLM:\SYSTEM\Setup\MoSetup' -Force | Out-Null
			}
			Set-ItemProperty -Path 'HKLM:\SYSTEM\Setup\MoSetup' -Name 'AllowUpgradesWithUnsupportedTPMOrCPU' -Type DWord -Value 1
		}
	}
}

# View
Function TweakViewUpgradesOnUnsupportedHard { # RESINFO
	Write-Output "Viewing Windows 11 upgrades with unsupported hardware (0 or not exist: Disable, 1: Enable)..."
	If ([System.Environment]::OSVersion.Version.Build -ge 22000) {
		$RegPath = 'HKLM:\SYSTEM\Setup\MoSetup'
		$RegFields = @{
			'AllowUpgradesWithUnsupportedTPMOrCPU' = @{
				OkValues = @(0, $Null)
				Description = "Do not upgrades on unsupported hardware"
				Remediation = "DisableUpgradesOnUnsupportedHard"
			}
		}
		SWMB_GetRegistrySettings -Path $RegPath -Rules $RegFields | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
	} Else {
		$Hash = @{
			'AllowUpgradesWithUnsupportedTPMOrCPU' = 'NotExist'
		}
		$Rules = [ordered]@{
			'AllowUpgradesWithUnsupportedTPMOrCPU' = @{
				OkValues = @('NotExist')
				Description = "Operating system not running Windows 11 or higher"
				Remediation = "Upgrade your OS"
			}
		}
		SWMB_GetHashSettings -Hash $Hash -Rules $Rules | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
	}
}

################################################################

# Disable or enable AutoLogon with a DefaultUserName
# See https://learn.microsoft.com/fr-fr/troubleshoot/windows-server/user-profiles-and-logon/turn-on-automatic-logon
# Via netplwiz https://lecrabeinfo.net/netplwiz-creer-modifier-et-supprimer-les-utilisateurs-sur-windows.html
# We see only that the register value DefaultUserName exist but is empty
# Need better work to take netplwiz config properly

# Disable
Function TweakDisableAutoLogon { # RESINFO
	Write-Output "Disabling Windows AutoLogon..."
	Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" -Name "DefaultUserName" -ErrorAction SilentlyContinue
	Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" -Name "AutoAdminLogon" -ErrorAction SilentlyContinue
}

# Enable
Function TweakEnableAutoLogon { # RESINFO
	Write-Output "Enabling Windows AutoLogon..."
	If ([string]::IsNullOrEmpty($Global:SWMB_Custom.AutoLogon_UserName)) {
		Write-Output ' Error: Global variable $Global:SWMB_Custom.AutoLogon_UserName is not defined'
		Return
	}
	Set-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon' -Name "DefaultUserName" -Type String -Value $Global:SWMB_Custom.AutoLogon_UserName -Force
	Set-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon' -Name 'AutoAdminLogon' -Type DWord -Value 1 -Force
}

# View
Function TweakViewAutoLogon { # RESINFO
	Write-Output "Viewing Windows AutoLogon..."
	$RegPath = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
	$RegFields = [ordered]@{
		'DefaultUserName' = @{
			OkValues = @( If ([string]::IsNullOrEmpty($Global:SWMB_Custom.AutoLogon_UserName)) { $Null } Else { $Global:SWMB_Custom.AutoLogon_UserName } )
			Description = 'AutoLogon default UserName after Boot'
			Remediation = 'DisableAutoLogon or EnableAutoLogon and $Global:SWMB_Custom.AutoLogon_UserName variable'
		}
		'AutoAdminLogon' = @{
			OkValues = @( If ([string]::IsNullOrEmpty($Global:SWMB_Custom.AutoLogon_UserName)) { $Null } Else { 1 } )
			Description = 'AutoLogon status after Boot'
			Remediation = 'DisableAutoLogon or EnableAutoLogon and $Global:SWMB_Custom.AutoLogon_UserName variable'
		}
	}
	SWMB_GetRegistrySettings -Path $RegPath -Rules $RegFields | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# Disable or enable program execution on removable media (USB)
# ACSC ASD Win11 https://www.cyber.gov.au/sites/default/files/2025-09/hardening_microsoft_windows_11_workstations_september_2025.pdf
# See https://techdirectarchive.com/2019/11/05/how-to-restrict-access-to-usb-drives/

# Disable
Function TweakDisableRemovableStorageExe { # RESINFO
	Write-Output "Disabling Windows RemovableStorage Program Execution..."
	If (!(Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\RemovableStorageDevices")) {
		New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\RemovableStorageDevices" -Force | Out-Null
	}
	Try {
		Get-ItemPropertyValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\RemovableStorageDevices" -Name "Deny_Execute" | Out-Null
	} Catch {
		Write-Output " GPO Update"
		Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\RemovableStorageDevices" -Name "Deny_Execute" -Type DWord -Value 1
		gpupdate /force
	}
}

# Enable
Function TweakEnableRemovableStorageExe { # RESINFO
	Write-Output "Enabling Windows RemovableStorage Program Execution..."
	If (Get-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\RemovableStorageDevices" -Name "Deny_Execute" -ErrorAction SilentlyContinue) {
		Write-Output " GPO Update"
		Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\RemovableStorageDevices" -Name "Deny_Execute" -ErrorAction SilentlyContinue
		gpupdate /force
	}
}

# View
Function TweakViewRemovableStorageExe { # RESINFO
	Write-Output "Viewing Windows RemovableStorage Program Execution..."
	$RegPath = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\RemovableStorageDevices'
	$RegFields = [ordered]@{
		'Deny_Execute' = @{
			OkValues = @(1)
			Description = 'Program Execution on removable media'
			Remediation = 'DisableRemovableStorageExe'
		}
	}
	SWMB_GetRegistrySettings -Path $RegPath -Rules $RegFields | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# Structured Exception Handling Overwrite Protection (SEHOP) must be enabled
# W11 STIG V-253284 https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253284

# Enable
Function TweakEnableSEHOP { # RESINFO
	Write-Output "Enabling Structured Exception Handling Overwrite Protection (SEHOP)..."
	$RegPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel'
	If (!(Test-Path $RegPath)) {
		New-Item -Path $RegPath -Force | Out-Null
	}
	Set-ItemProperty -Path $RegPath -Name 'DisableExceptionChainValidation' -Value 0
}

# Disable
Function TweakDisableSEHOP { # RESINFO
	Write-Output "Disabling Structured Exception Handling Overwrite Protection (SEHOP)..."
	$RegPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel'
	If (Test-Path $RegPath) {
		Remove-ItemProperty -Path $RegPath -Name 'DisableExceptionChainValidation' -ErrorAction SilentlyContinue
	}
}

# View
Function TweakViewSEHOP { # RESINFO
	Write-Output "Viewing Structured Exception Handling Overwrite Protection (SEHOP) (0: Enable (Recommended), 1 or not exist: Disable)..."
	$RegPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel'
	$RegFields = @{
		DisableExceptionChainValidation = @{
			OkValues = @(0)
			Description = "Enable Structured Exception Handling Overwrite Protection (SEHOP)"
			Remediation = "EnableSEHOP (W11 STIG V-253284)"
		}
	}
	SWMB_GetRegistrySettings -Path $RegPath -Rules $RegFields | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# Credential Guard must be running on Windows 11 domain-joined systems
# W11 STIG V-253370 https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253370

# Enable
Function TweakEnableCredentialGuard {
	Write-Output "Enabling Credential Guard (STIG V-253370)..."
	$RegPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel'
	If (!(Test-Path $RegPath)) {
		New-Item -Path $RegPath -Force | Out-Null
	}
	Set-ItemProperty -Path $RegPath -Name 'LsaCfgFlags' -Value 1 -Force
}

# Disable
Function TweakDisableCredentialGuard {
	Write-Output "Disabling Credential Guard (STIG V-253370)..."
	$RegPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel'
	If (Test-Path $RegPath) {
		Remove-ItemProperty -Path $RegPath -Name 'LsaCfgFlags' -ErrorAction SilentlyContinue
	}
}

# View
Function TweakViewCredentialGuard { # RESINFO
	Write-Output "Viewing Credential Guard status (STIG V-253370)..."
	$RegPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel'
	$RegFields = @{
		LsaCfgFlags = @{
			OkValues = @(1)
			Description = "Credential Guard uses Virtualization-Based Security (VBS) to protect information"
			Remediation = "EnableCredentialGuard and EnableVBS (W11 STIG V-253370)"
		}
	}
	SWMB_GetRegistrySettings -Path $RegPath -Rules $RegFields | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')

	$DeviceGuard = Get-CimInstance -ClassName 'Win32_DeviceGuard' -Namespace 'root\Microsoft\Windows\DeviceGuard'
	$Hash = @{
		'SecurityServicesRunning' = $DeviceGuard.SecurityServicesRunning
	}
	$Rules = [ordered]@{
		SecurityServicesRunning = @{
			OkValues = @(1)
			Description = 'Credential Guard uses Virtualization-Based Security (VBS) to protect information'
			Remediation = 'EnableCredentialGuard and EnableVBS (W11 STIG V-253370)'
		}
	}
	SWMB_GetHashSettings -Hash $Hash -Rules $Rules | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# Only accounts responsible for the administration of a system must have Administrator rights on the system
# W11 STIG V-253269 https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253269

Function TweakRemoveUserInAdminGroup { # RESINFO
	Write-Output "Removing user from Admin group (if not verify LocalAdminRegex regex)..."

	$ComputerSID = ((Get-LocalUser | Select-Object -First 1).SID).AccountDomainSID.ToString()
	$UserAdminSID = "$ComputerSID-500"
	$GroupAdminSID = "S-1-5-32-544"

	$Count = 0
	$FalseAccount = @()
	Get-LocalGroupMember -SID $GroupAdminSID -ErrorAction SilentlyContinue | Select SID | ForEach-Object {
		$UserSID = $_.SID
		$UserAccount = Get-LocalUser -SID $UserSID
		If ($UserAccount.Enabled -ne $True) {
			Return # ForEach-Object
		}
		$UserName = $UserAccount.Name
		If ($UserName -match $($Global:SWMB_Custom.LocalAdminRegex) -Or $UserSID -eq $UserAdminSID) {
			$Count++
			Return # ForEach-Object
			}
		$FalseAccount += $UserSID
		Write-Output " Admin: $UserName / $UserSID"
	}
	If ($Count -gt 0) {
		ForEach ($UserSID in $FalseAccount) {
			Write-Output " Remove from Admin group: $UserSID"
			Remove-LocalGroupMember -SID $GroupAdminSID -Member $UserSID -ErrorAction SilentlyContinue
		}
	}
}

Function TweakViewUserInAdminGroup { # RESINFO
	Write-Output "Viewing user from Admin group (ok if verify LocalAdminRegex regex)..."

	$ComputerSID = ((Get-LocalUser | Select-Object -First 1).SID).AccountDomainSID.ToString()
	$UserAdminSID = "$ComputerSID-500"
	$GroupAdminSID = "S-1-5-32-544"

	$Hash = @{}
	$Rules = [ordered]@{}

	$GroupMembers = (Get-LocalGroupMember -SID $GroupAdminSID -ErrorAction SilentlyContinue | Select SID).SID
	ForEach ($UserSID in $GroupMembers){
		$UserAccount = Get-LocalUser -SID $UserSID
		If ($UserAccount.Enabled -ne $True) {
			Continue
		}
		$UserName = $UserAccount.Name
		$Hash[$UserName] = 'OutFromRegex'
		$Rules[$UserName] = @{
			OkValues    = @('AdminRegex')
			Description = "Administrator account"
			Remediation = "RemoveUserInAdminGroup (W11 STIG V-253269)"
		}
		If ($UserName -match $($Global:SWMB_Custom.LocalAdminRegex) -Or $UserSID -eq $UserAdminSID) {
			$Hash[$UserName] = 'AdminRegex'
			}
	}
	SWMB_GetHashSettings -Hash $Hash -Rules $Rules | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# Only accounts (users or groups) that match the regular expression $Global:SWMB_Custom.LocalRDUsersRegex are valid
# As well as the local administrators group, see SeRemoteInteractiveLogonRight (Privilege Rights)

Function TweakSetUserInRDGroup { # RESINFO
	Write-Output "Setting user for Remote Desktop group (ok if verify LocalRDUsersRegex regex)..."

	If ([string]::IsNullOrWhiteSpace($Global:SWMB_Custom.LocalRDUsersRegex)) {
		Return
	}

	$ComputerSID = ((Get-LocalUser | Select-Object -First 1).SID).AccountDomainSID.ToString()
	$UserAdminSID = "$ComputerSID-500"
	$GroupAdminSID = "S-1-5-32-544"
	$GroupRDPSID = "S-1-5-32-555"

	$AllSID = @()
	# All users with profile
	$AllSID += Get-CimInstance Win32_UserProfile | Where-Object { $_.Special -ne $True } | Select-Object -ExpandProperty SID
	# All groups
	$AllSID += Get-CimInstance Win32_Group | Select-Object -ExpandProperty SID
	$AllSID = $AllSID | Sort-Object -Unique

	ForEach ($UserSID in $AllSID) {
		If ($UserSID -eq $GroupAdminSID) {
			# See SeRemoteInteractiveLogonRight (Privilege Rights)
			Continue
		}
		Try {
			$UserAccount = Get-LocalUser -SID $UserSID -ErrorAction Stop
			If ($UserAccount.Enabled -ne $True) {
				Continue
			}
			$UserName = $UserAccount.Name
			$Type = 'user'
		} Catch {
			$SIDObject = New-Object System.Security.Principal.SecurityIdentifier($UserSID)
			$UserName = $SIDObject.Translate([System.Security.Principal.NTAccount]).Value
			$Type = 'group'
		}

		If ($UserName -match $($Global:SWMB_Custom.LocalRDUsersRegex) -Or $UserSID -match $($Global:SWMB_Custom.LocalRDUsersRegex)) {
			$Found = Get-LocalGroupMember -SID $GroupRDPSID -ErrorAction SilentlyContinue | Where-Object  { $_.SID.Value -eq $UserSID }
			If ($Found) {
				Continue
			} Else {
				Try {
					Add-LocalGroupMember -SID $GroupRDPSID -Member $UserSID -ErrorAction Stop
					Write-Host " Group add: $UserSID ($Type $UserName)"
				} Catch {
					Write-Host " Error: group add $UserSID ($Type $UserName) not possible"
				}
			}
		}
	}

	# Remove users/groups not matching regex
	$CurrentMembers = Get-LocalGroupMember -SID $GroupRDPSID -ErrorAction SilentlyContinue
	ForEach ($Member in $CurrentMembers) {
		$MemberSID  = $Member.SID.Value
		$MemberName = $Member.Name

		# Keep Administrators implicit RDP right
		If ($MemberSID -eq $GroupAdminSID) {
			Continue
		}

		$Allowed = (
			$MemberName -match $Global:SWMB_Custom.LocalRDUsersRegex
		) -Or (
			$MemberSID -match $Global:SWMB_Custom.LocalRDUsersRegex
		)
		If (-not $Allowed) {
			Write-Host " Group remove : $MemberName"
			Remove-LocalGroupMember `
				-SID $GroupRDPSID `
				-Member $MemberSID `
				-ErrorAction SilentlyContinue
		}
	}
}

Function TweakUnsetUserInRDGroup { # RESINFO
	Write-Output "Unsetting user for Remote Desktop group..."
	$GroupRDPSID   = "S-1-5-32-555"

	$CurrentMembers = Get-LocalGroupMember -SID $GroupRDPSID -ErrorAction SilentlyContinue
	ForEach ($Member in $CurrentMembers) {
		$MemberSID  = $Member.SID.Value
		$MemberName = $Member.Name

		Try {
			Remove-LocalGroupMember `
				-SID $GroupRDPSID `
				-Member $MemberSID `
				-ErrorAction Stop
			Write-Host " Remove: $MemberName"
		} Catch {
			Write-Host " Remove: $MemberName"
		}
	}
}

Function TweakViewUserInRDGroup { # RESINFO
	Write-Output "Viewing users in the Remote Desktop group (OK if the LocalRDUsersRegex regex is valid)..."

	$ComputerSID = ((Get-LocalUser | Select-Object -First 1).SID).AccountDomainSID.ToString()
	$UserAdminSID = "$ComputerSID-500"
	$GroupAdminSID = "S-1-5-32-544"
	$GroupRDPSID = "S-1-5-32-555"

	$Hash = @{}
	$Rules = [ordered]@{}

	$GroupMembers = (Get-LocalGroupMember -SID $GroupRDPSID -ErrorAction SilentlyContinue | Select SID).SID
	ForEach ($UserSID in $GroupMembers){
		Try {
			$UserAccount = Get-LocalUser -SID $UserSID -ErrorAction Stop
			If ($UserAccount.Enabled -ne $True) {
				Continue
			}
			$UserName = $UserAccount.Name
		} Catch {
			$UserName = $UserSID.Translate([System.Security.Principal.NTAccount]).Value
		}

		$Hash[$UserName] = 'OutFromRegex'
		$Rules[$UserName] = @{
			OkValues    = @('RDUsersRegex')
			Description = "Administrator account"
			Remediation = "RemoveUserInAdminGroup (W11 STIG V-253269)"
		}
		If (($UserName -match $($Global:SWMB_Custom.LocalRDUsersRegex) -Or $UserSID -match $($Global:SWMB_Custom.LocalRDUsersRegex)) -Or $UserSID -eq $GroupAdminSID) {
			$Hash[$UserName] = 'RDUsersRegex'
			}
	}
	SWMB_GetHashSettings -Hash $Hash -Rules $Rules | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# Windows 11 systems must be maintained at a supported servicing level
# W11 STIG V-253263 https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253263

Function TweakViewWindowsServicingLevel { # RESINFO
	Write-Output "Viewing Windows Servicing Level..."
	$OSColor = SWMB_GetOSVersionColor
	$Hash = @{
		'ServicingLevel' = $OSColor
	}
	$Rules = [ordered]@{
		'ServicingLevel' = @{
			OkValues    = @('Green', 'Blue', 'Orange')
			Description = "Windows maintained at a supported servicing level"
			Remediation = "Upgrade your Windows (W11 STIG V-253263)"
		}
	}
	SWMB_GetHashSettings -Hash $Hash -Rules $Rules | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################
###### Crypt Bitlocker
################################################################

# Systems must use BitLocker to encrypt all disks to protect the confidentiality and integrity of all information at rest
# W10 STIG V-220702 https://stigviewer.cyberprotection.com/stigs/microsoft_windows_10/2025-02-25/finding/V-220702
# Encrypt all disks - W11 STIG V-253259 https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253259
# Minimum PIN length - W11 STIG V-253261 https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253261

# Enable
Function TweakEnableBitlocker { # RESINFO
	# Write-Output "Enabling Bitlocker on all drive..."
	## PowerShell Bitlocker commands
	# https://docs.microsoft.com/en-us/powershell/module/bitlocker/?view=win10-ps

	Function _GetNetworkKeyBackupFolder() {
		Param (
			[Parameter(Mandatory = $True)] [string]$WantToSave
		)

		If ($WantToSave -eq $False) {
			$QueryNetWorkBackup = Read-Host -Prompt "Do you want to save recovery keys on a network drive? [y/N]"
			If ($QueryNetWorkBackup.ToLower() -ne "y") {
				Return $Null
			}
		}

		Do {
			$QueryNetWorkBackupPath = Read-Host -Prompt "Provide a CIFS/SMB writable network path with UNC syntax \\serverName\SharedFolder"
		} Until (($QueryNetWorkBackupPath.Length -gt 2) -and ("\\" -ccontains $QueryNetWorkBackupPath.Substring(0, 2)))

		If ($QueryNetWorkBackupPath.Substring($QueryNetWorkBackupPath.Length - 1) -ne "\") {
			$QueryNetWorkBackupPath += "\"
		}

		Try {
			New-Item -Name isWriteAllowed.txt -ItemType File -Path $QueryNetWorkBackupPath -Force -ErrorAction stop | Out-Null
			Return $QueryNetWorkBackupPath
			# Todo question : do I delete the file afterwards?
		} Catch {
			Write-Output ("$QueryNetWorkBackupPath is not writable! Choose another location!") -ForegroundColor Red
			_GetNetworkKeyBackupFolder -WantToSave $True
		}
	}

	Function _DecryptAndWait () {
		Param (
			[string]$Letter
		)

		Disable-BitLocker -MountPoint $Letter
		Write-Output "decryption in progress for $Letter"
		While ((Get-BitLockerVolume -MountPoint $Letter).EncryptionPercentage -gt 0 ) {
			Start-Sleep -Seconds 20
		}
		Write-Output "$Letter is fully decrypted"
	}

	Function _EncryptSytemDrive() {
		Param (
			[Parameter(Mandatory = $True)] [string]$SystemDrive,
			[AllowNull()][AllowEmptyString()] [string]$NetworkKeyBackupFolder
		)

		$SystemDriveLetter = $SystemDrive.Substring(0, 1)

		$QueryUsePin = Read-Host -Prompt "Activation Bitlocker - Do you want to use PIN code? [Y/n]"
		If ($QueryUsePin.ToLower() -ne "n") {
			$QueryCodePin = Read-Host -AsSecureString -Prompt "Code PIN (6 digits)"
			Write-Output "Enabling Bitlocker on system drive $SystemDrive with PIN code"
			Enable-BitLocker -MountPoint "$SystemDrive" -TpmAndPinProtector -Pin $QueryCodePin -EncryptionMethod "XtsAes256" 3> $Null
			Write-EventLog -LogName Application -Source "SWMB" -EntryType Information -EventID 2 `
				-Message "SWMB: Enable Bitlocker on system drive $SystemDrive with PIN code"
		} Else {
			Write-Output "Enabling Bitlocker on system drive $SystemDrive without PIN code"
			Enable-BitLocker -MountPoint "$SystemDrive" -TpmProtector -EncryptionMethod "XtsAes256"
			Write-EventLog -LogName Application -Source "SWMB" -EntryType Information -EventID 3 `
				-Message "SWMB: Enable Bitlocker on system drive $SystemDrive without PIN code"
		}

		Write-Output "Add system drive key"
		Add-BitLockerKeyProtector -MountPoint "$SystemDrive" -RecoveryPasswordProtector
		Write-Output "Copy system drive key on $SystemDrive"
		$PathKey = $SystemDrive + "\" + ${Env:ComputerName} + "-bitlockerRecoveryKey-" + $DateNow + "-" + $SystemDriveLetter + ".txt"
		If (Test-Path -Path $PathKey -PathType leaf) {
			$OldKey = $SystemDrive + "\" + ${Env:ComputerName} + "-bitlockerRecoveryKey-" + $DateNow + "-" + $SystemDriveLetter + ".txt.old"
			Write-Output "Warning: $PathKey already exist => rename with .old extension"
			If (Test-Path -Path $OldKey -PathType leaf) {
				Write-Output "Warning: delete before old key $OldKey"
				Remove-Item -Path $OldKey -Force
			}
			Rename-Item -Path $PathKey -NewName $OldKey
		}
		(Get-BitLockerVolume -MountPoint $SystemDriveLetter).KeyProtector > $PathKey
		# ACL on key see https://stackoverflow.com/a/43317244
		icacls.exe $PathKey /Reset
		icacls.exe $PathKey /Grant:r "$((Get-Acl -Path $PathKey).Owner):(R)"
		icacls.exe $PathKey /InheritanceLevel:r

		# Copy key if $NetworkKeyBackup
		If (!([string]::IsNullOrEmpty($NetworkKeyBackupFolder))) {
			Try {
				Copy-Item $PathKey -Destination $NetworkKeyBackupFolder -ErrorAction Continue
			} Catch {
				$Message = "Error backuping $PathKey on network folder $NetworkKeyBackupFolder"
				Write-Output $Message
				Write-EventLog -LogName Application -Source "SWMB" -EntryType Warning -EventID 4 -Message $Message
			}
		}
	}

	# We treat all partitions that have an associated letter and that are of type fixed
	# ie we don't take into account the usb keys
	Function _EncryptNonSytemDrives() {
		Param (
			[Parameter(Mandatory = $True)] [string]$SystemDrive,
			[AllowNull()][AllowEmptyString()] [string]$NetworkKeyBackupFolder
		)

		$SystemDriveLetter = $SystemDrive.Substring(0, 1)

		# Other drives encryption
		$ListVolume = Get-volume | Where-Object { $_.DriveType -eq "Fixed" -and $_.DriveLetter -ne $Null } |
			ForEach-Object {
				$Disk = Get-Partition -DriveLetter $_.DriveLetter -ErrorAction SilentlyContinue | Get-Disk
				If ($Disk.BusType -notmatch "USB|UASP|SD|MMC") { $_ }
			}
		ForEach ($Volume in $ListVolume) {
			If ($Volume.DriveLetter -eq $SystemDriveLetter) { Continue }

			$Letter = $Volume.DriveLetter
			$LetterColon = $Letter + ":"
			$QueryCryptDrive = Read-Host -Prompt "The $Letter drive is not removable and hosts a file system. Do you want to enable encryption on this drive? [Y/n]"
			If ($QueryCryptDrive.ToLower() -eq "n") { Continue }

			# Test if partition is already encrypted (like for C:)
			If ((Get-BitLockerVolume $Letter).ProtectionStatus -eq "On") {
				Write-Output "Bitlocker on drive $Letter is already ON!"
				Continue
			}

			Write-Output "Bitlocker activation on drive $Letter is going to start"

			Enable-BitLocker -MountPoint $Letter -RecoveryPasswordProtector -UsedSpaceOnly -EncryptionMethod "XtsAes256" 3> $Null
			Resume-BitLocker -MountPoint $Letter
			Write-EventLog -LogName Application -Source "SWMB" -EntryType Information -EventID 1 -Message "SWMB: Bitlocker enable drive $Letter"

			Write-Output "Copy drive $Letter key"
			$BackupFile = $SystemDrive + "\" + ${Env:ComputerName} + "-bitlockerRecoveryKey-" + $DateNow + "-" + $Letter + ".txt"
			Write-Output $BackupFile
			(Get-BitLockerVolume -MountPoint $LetterColon).KeyProtector > $BackupFile

			icacls.exe $BackupFile /Reset
			icacls.exe $BackupFile /Grant:r "$((Get-Acl -Path $BackupFile).Owner):(R)"
			icacls.exe $BackupFile /InheritanceLevel:r
			Write-Output "Bitlocker activation on drive $Letter ended with success"

			# Copy key if $NetworkKeyBackup
			If (!([string]::IsNullOrEmpty($NetworkKeyBackupFolder))) {
				Try {
					Copy-Item $BackupFile -Destination $NetworkKeyBackupFolder -ErrorAction Continue
				} Catch {
					$Message = "Error backuping $BackupFile on network folder $NetworkKeyBackupFolder"
					Write-Output $Message
					Write-EventLog -LogName Application -Source "SWMB" -EntryType Warning -EventID 4 -Message $Message
				}
			}

			# AutoUnlock
			If ((Get-BitLockerVolume ${Env:SystemDrive}).ProtectionStatus -eq "On") {
				Enable-BitLockerAutoUnlock -MountPoint $Letter
			} Else {
				$TaskTrigger  = New-ScheduledTaskTrigger -AtStartup
				$TaskUser     = "NT AUTHORITY\SYSTEM"
				$KeyProtector = (Get-BitLockerVolume -MountPoint $Letter).KeyProtector | Where-Object {$_.KeyProtectorType -eq 'RecoveryPassword'} | Select-Object -Property RecoveryPassword
				$Password     = $KeyProtector.RecoveryPassword
				$TaskName     = 'swmb-bitlocker-' + $Letter + '-' + (Get-Random -Minimum 1000 -Maximum 9999)
				$TaskAction   = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-command &{Unlock-BitLocker -MountPoint $Letter -RecoveryPassword $Password ; Enable-BitLockerAutoUnlock -MountPoint $Letter ; Write-EventLog -LogName Application -Source 'SWMB' -EntryType Information -EventID 5 -Message 'SWMB: Bitlocker finish ScheduledTask $TaskName' ; Unregister-ScheduledTask $TaskName -confirm:`$False}"
				Register-ScheduledTask -Force -TaskName $TaskName -Trigger $TaskTrigger -User $TaskUser -Action $TaskAction -RunLevel Highest
				Write-EventLog -LogName Application -Source "SWMB" -EntryType Information -EventID 4 -Message "SWMB: Bitlocker add ScheduledTask $TaskName"
			}
		}
	}

	Function _EnforceCryptGPO() {
		# All registry keys :
		# https://admx.help/HKLM/Software/Policies/Microsoft/FVE
		If (!(Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\FVE")) {
			New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\" -Name "FVE"
		}
		$RegPath = 'HKLM:\SOFTWARE\Policies\Microsoft\FVE'

		# 256 bits# XTS-AES 256-bit
		# https://admx.help/?Category=MDOP&Policy=Microsoft.Policies.BitLockerManagement::BLEncryptionMethodWithXts_Name

		# Encryption method for operating system drives
		Set-ItemProperty -Path $RegPath -Name "EncryptionMethodWithXtsOs" -Value 7
		# Encryption method for fixed data drives
		Set-ItemProperty -Path $RegPath -Name "EncryptionMethodWithXtsFdv" -Value 7
		# Encryption method for removable data drives
		Set-ItemProperty -Path $RegPath -Name "EncryptionMethodWithXtsRdv" -Value 7

		# Additional authentication at startup
		# https://admx.help/?Category=Windows_10_2016&Policy=Microsoft.Policies.VolumeEncryption::ConfigureAdvancedStartup_Name
		# If you enable this policy setting, users can configure advanced startup options in the BitLocker setup wizard.
		# If you disable or do not configure this policy setting, users can configure only basic options on computers with a TPM.
		# Active this GPO
		Set-ItemProperty -Path $RegPath -Name "UseAdvancedStartup" -Value 1
		# Don't allow Bitlocker without TPM
		Set-ItemProperty -Path $RegPath -Name "EnableBDEWithNoTPM" -Value 0
		# Dont allow =>0, allow =>2, require=>1
		Set-ItemProperty -Path $RegPath -Name "UseTPM" -Value 2
		Set-ItemProperty -Path $RegPath -Name "UseTPMPIN" -Value 2
		Set-ItemProperty -Path $RegPath -Name "UseTPMKey" -Value 2
		Set-ItemProperty -Path $RegPath -Name "UseTPMKeyPIN" -Value 2
		# Disable PIN change by a standard user
		# https://admx.help/?Category=Windows_8.1_2012R2&Policy=Microsoft.Policies.VolumeEncryption::DisallowStandardUsersCanChangePIN_Name
		Set-ItemProperty -Path $RegPath -Name "DisallowStandardUserPINReset" -Value 1
		# W11 STIG V-253261 Windows 11 systems must use a BitLocker PIN with a minimum length of six digits for pre-boot authentication
		Set-ItemProperty -Path $RegPath -Name "MinimumPIN" -Value 6

		# Allowed recovery method
		# https://admx.help/?Category=Windows_10_2016&Policy=Microsoft.Policies.VolumeEncryption::OSRecoveryUsage_Name
		# Active this GPO
		Set-ItemProperty -Path $RegPath -Name "OSRecovery" -Value 1
		# Allow data recovery agent
		Set-ItemProperty -Path $RegPath -Name "OSManageDRA" -Value 1
		# Allow 48-digit recovery password
		Set-ItemProperty -Path $RegPath -Name "OSRecoveryPassword" -Value 2
		# Allow 256-bit recovery key
		Set-ItemProperty -Path $RegPath -Name "OSRecoveryKey" -Value 2
		# Omit recovery options from the BitLocker setup wizard
		Set-ItemProperty -Path $RegPath -Name "OSHideRecoveryPage" -Value 0
		# Don't Save BitLocker recovery information to AD DS for operating system drives
		Set-ItemProperty -Path $RegPath -Name "OSActiveDirectoryBackup" -Value 0
		# Store recovery passwords and key packages
		Set-ItemProperty -Path $RegPath -Name "OSActiveDirectoryInfoToStore" -Value 1
		# Do not enable BitLocker until recovery information is stored to AD DS for operating system drives
		Set-ItemProperty -Path $RegPath -Name "OSRequireActiveDirectoryBackup" -Value 0

		# Update GPO
		gpupdate /force
		# Invoke-GPUpdate -Force # don't work on all powershell versions
	}

	Function _EncryptAllDrives() {
		# Preliminary Test on SecureBoot and TPM
		$SecureBootAvailable = Test-Path "HKLM:\SYSTEM\CurrentControlSet\Control\SecureBoot\State"
		If (-not $SecureBootAvailable) {
			Write-Error "Error SecureBoot: Verify if your BIOS support SecureBoot"
			Return
		}
		Try {
			If (!(Confirm-SecureBootUEFI)) {
				Write-Error "SecureBoot is OFF!"
				Return
			}
		} Catch {
			Write-Error "Error SecureBoot: Verify if your BIOS support SecureBoot"
			Write-Warning "exit"
			Return
		}
		If (!(Get-Tpm).TpmReady) {
			Write-Output "Get-TPM informations"
			Get-Tpm
			Write-Error "TPM not ready!"
			Return
		}

		$DateNow     = (Get-Date).ToString("yyyyMMddhhmm")
		$SystemDrive = ${Env:SystemDrive}

		$DrivePStatus = (Get-BitLockerVolume $SystemDrive).ProtectionStatus
		$DriveVStatus = (Get-BitLockerVolume $SystemDrive).VolumeStatus
		$DriveEMethod = (Get-BitLockerVolume $SystemDrive).EncryptionMethod

		If (($DriveVStatus -eq "FullyDecrypted") -and ((Get-BitLockerVolume $SystemDrive).KeyProtector)) {
			Write-Warning "Your are FullyDecrypted with a Key protector. Your computer need reboot"
			Return
		}

		If ($DriveEMethod -eq "None") {
			# Use network to save key ?
			$NetworkBackup = _GetNetworkKeyBackupFolder -WantToSave $False

			# Disk ready for encryption
			$QueryApplyGPO = Read-Host -Prompt "Your disk is ready for encryption. Are you agree to apply Resinfo GPO and start encryption [Y/n]"
			If ($QueryApplyGPO.ToLower() -eq "n") {
				Write-Warning "Stop script. Your drive is not encrypted"
				Return
			}
			_EnforceCryptGPO
			_EncryptSytemDrive -NetworkKeyBackupFolder $NetworkBackup -SystemDrive $SystemDrive
			_EncryptNonSytemDrives -NetworkKeyBackupFolder $NetworkBackup -SystemDrive $SystemDrive

			$QueryReboot = Read-Host -Prompt "The computer must be restarted to finish the system disk encryption. Reboot now? [Y/n]"
			If ($QueryReboot.ToLower() -ne "n") {
				Restart-Computer -Force
			}
		} ElseIf ($DriveEMethod -eq "XtsAes256") {
			# Disk crypt but...
			If (($DriveVStatus -eq "DecryptionInProgress") -or ($DriveVStatus -eq "EncryptionInProgress")) {
				Write-Warning "Operation in progress on your ${Env:SystemDrive} => $DriveVStatus"
				Write-Output ("Stop and try later - Encryption percentage = " + (Get-BitLockerVolume $SystemDrive).EncryptionPercentage)
				Return
			} Else {
				If ($DrivePStatus -eq "On") {
					Write-Warning "Your ${Env:SystemDrive} is already encrypt (XtsAes256) and activated"
					Write-Output "Nothing to do on System drive !"

					# Use network to save key ?
					$NetworkBackup = _GetNetworkKeyBackupFolder -WantToSave $False
					_EncryptNonSytemDrives -NetworkKeyBackupFolder $NetworkBackup -SystemDrive $SystemDrive
					Return
				} Else {
					Write-Output "Bitlocker is suspend, resume with :"
					Write-Output "Resume-BitLocker $SystemDrive ... and save your key"
					Return
				}
			}
		} ElseIf ($DriveEMethod -ne "XtsAes256") {
			# Disk crypt but not with XtsAes256
			Write-Warning "Your ${Env:SystemDrive} is not encrypt in XtsAes256, the encryption is $DriveEMethod"
			$QueryDecrypt = Read-Host -Prompt "Do you want to decrypt all fixed drive [Y/n]"
			If ($QueryDecrypt.ToLower() -ne "n") {
				TweakDisableBitlocker
				Write-Output "Wait for the end of decryption and launch this script again"
			} Else {
				Write-Output "You can decrypt with command : .\swmb.ps1 DisableBitlocker"
			}
			Return
		}
	}

	$QueryCrypt = Read-Host -Prompt "Activation Bitlocker - Do you really want to crypt your system? [Y/n]"
	If ($QueryCrypt.ToLower() -eq "n") {
		Return
	}

	If (!(Get-Eventlog -LogName Application -Source "SWMB")) {
		New-EventLog -LogName Application -Source "SWMB"
	}

	_EncryptAllDrives

	Write-Output "`nActivation Bitlocker - Press any key to finish..."
	[Console]::ReadKey($True) | Out-Null
}

# Disable
Function TweakDisableBitlocker { # RESINFO
	Write-Output "Disabling Bitlocker on all drive..."
	$ListVolume = Get-volume | Where-Object { $_.DriveType -eq "Fixed" }
	ForEach ($Volume in $ListVolume) {
		If (!($Volume.DriveLetter)) { Continue }
		$Letter = $Volume.DriveLetter
		Disable-BitLocker $Letter
	}
}

# View
Function TweakViewBitlocker { # RESINFO
	Write-Output "Viewing Bitlocker on all fixed drives (XtsAes256 Recommended)..."
	$ListVolume = Get-volume | Where-Object { $_.DriveType -eq "Fixed" -and $_.DriveLetter -ne $Null }
	$BitLockerVolumes = @{}
	Get-CimInstance -Namespace 'root\CIMV2\Security\MicrosoftVolumeEncryption' -ClassName 'Win32_EncryptableVolume' -ErrorAction SilentlyContinue |
		Where-Object { $Null -ne $_.DriveLetter } |
		ForEach-Object {
			$BitLockerVolumes[$_.DriveLetter] = $_
		}
	$Hash = @{}
	$DriveRules = @{}
	ForEach ($Volume in $ListVolume) {
		$Letter = $Volume.DriveLetter
		$LetterColon = $Letter + ":"
		$DiskBusType = (Get-Partition -DriveLetter $Volume.DriveLetter -ErrorAction SilentlyContinue | Get-Disk).BusType
		$Hash[$LetterColon] = 'OFF'
		$Action = 'Encrypt'
		$BitLockerVolume = $Null

		If ($BitLockerVolumes.ContainsKey($LetterColon)) {
			$OldErrorActionPreference = $ErrorActionPreference
			Try {
				$ErrorActionPreference = 'SilentlyContinue'
				# Get-BitLockerVolume does not fully honor -ErrorAction in PowerShell 5.1
				$BitLockerVolume = Get-BitLockerVolume -MountPoint $LetterColon -ErrorAction SilentlyContinue
			} Finally {
				$ErrorActionPreference = $OldErrorActionPreference
			}

			If (($Null -ne $BitLockerVolume) -and ($BitLockerVolume.ProtectionStatus -eq "On")) {
				$Hash[$LetterColon] = $BitLockerVolume.EncryptionMethod
				$Action = 'Re-encrypt'
			}
		}

		If ($DiskBusType -match "USB|UASP|SD|MMC") {
			$DriveRules[$LetterColon] = @{
				Description = "External Disk $DiskBusType"
			}
		} Else {
			$DriveRules[$LetterColon] = @{
				OkValues = @('XtsAes256')
				Description = "Encrytion on drive $LetterColon"
				Remediation = "$Action drive $LetterColon with XtsAes256 (W11 STIG V-253259 + ANSSI)"
			}
		}
	}
	$Rules = [ordered]@{}
	$DriveRules.Keys | Sort-Object | ForEach-Object {
		$Rules[$_] = $DriveRules[$_]
	}
	SWMB_GetHashSettings -Hash $Hash -Rules $Rules | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# Suspend or Resume Bitlocker
# Set
Function TweakSetBitlockerActive { # RESINFO
	Write-Output "Setting Bitlocker on all crypt drive (Resume)..."
	Get-BitLockerVolume | Resume-BitLocker
}

# Unset
Function TweakUnsetBitlockerActive { # RESINFO
	Write-Output "Unsetting Bitlocker on all crypt drive (Suspend)..."
	Get-BitLockerVolume | Suspend-BitLocker -RebootCount 0
}

################################################################

# Windows 10 must use a BitLocker PIN for pre-boot authentication
# W10 STIG V-220703
# BitLocker PIN for pre-boot authentication - W11 STIG V-253260 https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253260
# BitLocker network unlock may be used in conjunction with a BitLocker PIN.
# See https://docs.microsoft.com/en-us/windows/security/information-protection/bitlocker/bitlocker-how-to-enable-network-unlock
# BitLocker PIN with a minimum length for pre-boot authentication - W11 STIG V-253261 https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253261

Function TweakViewBitlockerTPM { # RESINFO
	Write-Output "Viewing Bitlocker TPM PIN (2: Enable (Recommended))..."
	$RegPath = 'HKLM:\SOFTWARE\Policies\Microsoft\FVE'
	$RegFields = @{
		UseTPM = @{
			OkValues = @(2)
			Description = "Use TPM"
			Remediation = "EnableBitlocker - interactive tweak (W11 STIG V-220703)"
		}
		UseTPMPIN = @{
			OkValues = @(2)
			Description = "Use TPM PIN"
			Remediation = "EnableBitlocker - interactive tweak (W11 STIG V-220703)"
		}
		MinimumPIN = @{
			OkValues = @('>5')
			Description = " Minimum PIN length"
			Remediation = "EnableBitlocker - interactive tweak (W11 STIG V-253261)"
		}
	}
	SWMB_GetRegistrySettings -Path $RegPath -Rules $RegFields | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# SecureBoot UEFI CA 2023 Update
# https://support.microsoft.com/en-us/topic/registry-key-updates-for-secure-boot-windows-devices-with-it-managed-updates-a7be69c9-4634-42e1-9ca1-df06f43f360d
# https://www.dell.com/community/en/conversations/optiplex-desktops/legacy-dell-pc-successful-windows-uefi-ca-2023-update/69d28a8eafab7825ebb77bf9
# https://lecrabeinfo.net/tutoriels/secure-boot-comment-verifier-si-les-certificats-2023-sont-bien-installes-sur-votre-pc/
# https://www.it-connect.fr/windows-anticiper-la-mise-a-jour-des-certificats-secure-boot-en-2026/

Function TweakInstallUEFICA23 { # RESINFO
	Write-Output "Installing SecureBoot UEFI CA 2023..."
	$SecureBootAvailable = Test-Path "HKLM:\SYSTEM\CurrentControlSet\Control\SecureBoot\State"
	If (-not $SecureBootAvailable) {
		Write-Output ' SecureBoot not supported or disabled'
	} ElseIf (-not([System.Text.Encoding]::ASCII.GetString((Get-SecureBootUEFI db).bytes) -match 'Windows UEFI CA 2023')) {
		If ([System.Text.Encoding]::ASCII.GetString((Get-SecureBootUEFI db).bytes) -match 'Microsoft Windows Production PCA 2011') {
			Write-Output " Fix AvailableUpdates register key"
			Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\SecureBoot" -Name "AvailableUpdates" -Value 0x5944
			Start-ScheduledTask -TaskName "\Microsoft\Windows\PI\Secure-Boot-Update"
		} Else {
			Write-Output " SecureBoot must be enabled before installing the CA"
		}
	}
}

Function TweakViewUEFICA23 { # RESINFO
	Write-Output "Viewing SecureBoot UEFI CA 2023..."

	# Call a subroutine to prevent any error messages related to the dbdefault field
	Function _GetSafeSecureBootUEFI {
		Param (
			[Parameter(Mandatory)][String]$Name
		)

		$Command = @"
`$ErrorActionPreference = 'Stop'
Try {
	`$Variable = Get-SecureBootUEFI -Name '$Name'
	[Convert]::ToBase64String(`$Variable.Bytes)
	Exit 0
}
Catch {
	Exit 1
}
"@

		$Output = & powershell.exe -NoProfile -Command $Command 2> $Null
		If ($LASTEXITCODE -ne 0 -or $Null -eq $Output) {
			Return $Null
		}
		Return [System.Text.Encoding]::ASCII.GetString([Convert]::FromBase64String($Output -join ''))
	}

	$SecureBootAvailable = Test-Path "HKLM:\SYSTEM\CurrentControlSet\Control\SecureBoot\State"
	$Message = 'fix AvailableUpdates to 0x5944'
	If ($SecureBootAvailable) {
		$CAStatus = (Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\SecureBoot\Servicing' -Name 'UEFICA2023Status' -ErrorAction SilentlyContinue).UEFICA2023Status
		$CAError  = (Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\SecureBoot\Servicing' -Name 'UEFICA2023Error'  -ErrorAction SilentlyContinue).UEFICA2023Error
		If ($CAStatus -eq "InProgress") {
			If ($CAError -eq 0) {
				$Message = 'CA Update is actively in progress'
			} Else {
				$Message = "CA Update is in error: $CAError"
			}
		}
	} Else {
		$Message = 'SecureBoot not supported or disabled'
	}

	$Hash = @{}
	$Rules = [ordered]@{
		'db' = @{
			OkValues = @($True)
			Description = "UEFI CA 2023"
			Remediation = "InstallUEFICA23 ($Message)"
		}
		'dbdefault' = @{
			OkValues = @($True)
			Description = "UEFI CA 2023"
			Remediation = "InstallUEFICA23 ($Message)"
		}
	}
	ForEach ($Feature in $Rules.keys) {
		If (-not $SecureBootAvailable) {
			$Hash[$Feature] = 'NotAvailable'
			Continue
		}
		$UEFIVariable = _GetSafeSecureBootUEFI -Name $Feature
		If ($Null -eq $UEFIVariable) {
			Continue
		}
		$Hash[$Feature] = $UEFIVariable -match 'Windows UEFI CA 2023'
	}
	If ($Hash['db'] -eq 'True') {
		$Rules['dbdefault'].OkValues += $Null
	}
	SWMB_GetHashSettings -Hash $Hash -Rules $Rules | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# The Windows 11 system must use an antivirus program
# W11 STIG V-253264 https://system32.eventsentry.com/stig/viewer/V-253264

# https://ourcodeworld.com/articles/read/878/how-to-identify-detect-and-name-the-antivirus-software-installed-on-the-pc-with-c-on-winforms
#
# Decimal  Hex        Comment
# 262144   0x040000   Disabled + signatures up to date
# 262160   0x040010   Disabled + signatures out of date
# 266240   0x041000   Enabled + signatures up to date
# 266256   0x041010   Enabled + signatures out of date
# 327680   0x050000   Other state/type + signatures up to date
# 331776   0x051000   Other state/type + signatures up to date
# 393216   0x060000   Disabled + signatures up to date
# 393472   0x060100   Defender Disabled
# 393488   0x060110   Disabled + signatures out of date
# 397312   0x061000   Enabled + signatures up to date
# 397568   0x061100   Defender Enabled + up to date
# 397584   0x061110   Enabled + signatures out of date
# 458752   0x070000   Other state/type
# 462848   0x071000   Enabled + signatures up to date

Function TweakViewAntivirusServices { # RESINFO
	Write-Output "Viewing Active Antivirus Services..."

	Function _GetAntivirusProductState {
		Param (
			[int]$ProductState
		)

		Switch ($ProductState) {
			262144 { Return 'Disabled' }
			262160 { Return 'OutOfDate' }
			266240 { Return 'Enabled' }
			266256 { Return 'OutOfDate' }
			393216 { Return 'Disabled' }
			393472 { Return 'Disabled' }
			393488 { Return 'OutOfDate' }
			397312 { Return 'Enabled' }
			397568 { Return 'Enabled' }
			397584 { Return 'OutOfDate' }
			462848 { Return 'Enabled' }
			Default { Return 'Unknown' }
		}
	}

	# Initialize the list of objects to store results
	$ServiceResults = @()
	$OneAntivirusIsUp = $False
	ForEach ($AntivirusCurrent in (Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntivirusProduct)) {
		$AntivirusName = $AntivirusCurrent.displayName `
			-replace 'Kaspersky Endpoint Security for Windows', 'Kaspersky-Endpoint-Security' `
			-replace 'WithSecure™ Client Security Premium', 'WithSecure-Client-Security' `
			-replace ' ', '-'
		$AntivirusState = _GetAntivirusProductState($AntivirusCurrent.productState)
		$ServiceObject = [PSCustomObject]@{
			Name        = $AntivirusName
			Value       = $AntivirusState
			Exists      = $True
			Status      = If ($AntivirusState -eq 'Enabled') { 'PASS' } Else { 'FAIL' }
			Description = "Antivirus $($AntivirusCurrent.DisplayName) in state: $AntivirusState ($($AntivirusCurrent.productState))"
			Remediation = If ($AntivirusState -ne 'Enabled') { "Enable the antivirus $($AntivirusCurrent.DisplayName)" } Else { $Null }
		}

		If ($AntivirusState -eq 'Enabled') {
			$OneAntivirusIsUp = $True
		}

		# Add the service result object to the list
		$ServiceResults += $ServiceObject
	}

	If (-not $OneAntivirusIsUp) {
		# List of antivirus-specific keywords
		$AntivirusKeywords = @(
			"hlab_hurukai",           # Harfang Hurukai
			"WinDefend",              # Microsoft Defender
			"AshServ",                # Avast
			"avgsvc",                 # AVG service
			"vsserv",                 # Bitdefender
			"ekrn",                   # ESET
			"hlab_hurukai",           # Harfang Hurukai
			"avp",                    # Kaspersky
			"McAfeeFrameworkService", # McAfee Framework Service (example)
			"McAfeeRealTimeScan",     # McAfee Real-Time Scan
			"ccSvcHst",               # Symantec/Norton
			"SEP",                    # Symantec Endpoint Protection
			"tmsrv"                   # Trend Micro
		)
		# Initialize the list of objects to store results
		#$ServiceResults = @()

		# Get the services and filter by their names
		$AntivirusServices = Get-Service | Where-Object {
			$AntivirusKeywords -contains $_.Name
		}

		#$OneAntivirusIsUp = $False
		# Check if any antivirus services are found
		If ($AntivirusServices) {
			ForEach ($Service in $AntivirusServices) {
				# Create a custom object for each service result
				$ServiceObject = [PSCustomObject]@{
					Name        = $Service.Name
					Value       = If ($Service.Status -eq 'Running') { 'Running' } Else { 'Stopped' }
					Exists      = $True
					Status      = If ($Service.Status -eq 'Running') { 'PASS' } Else { 'FAIL' }
					Description = "Antivirus $($Service.DisplayName) in state: $($Service.Status)"
					Remediation = If ($Service.Status -ne 'Running') { "Start the service $($Service.DisplayName)" } Else { $Null }
				}

				If ($Service.Status -eq 'Running') {
					$OneAntivirusIsUp = $True
				}

				# Add the service result object to the list
				$ServiceResults += $ServiceObject
			}
		} Else {
			# Add a result if no antivirus service is found
			$ServiceObject = [PSCustomObject]@{
				Name        = 'NoAntivirusFound'
				Value       = 'NotExist'
				Exists      = $False
				Status      = 'FAIL'
				Remediation = 'Install an antivirus (W11 STIG V-253264)'
			}
			$ServiceResults += $ServiceObject
		}
	}

	If ($OneAntivirusIsUp) {
		#$ServiceResults = $ServiceResults | Where-Object { $_.Status -eq 'PASS' }
		ForEach ($ServiceCurrent in $ServiceResults) {
			If ($ServiceCurrent.Status -eq 'FAIL') {
				$ServiceCurrent.Status = 'INFO'
				$ServiceCurrent.Remediation = $Null
			}
		}
	}

	# Pass the results to the SWMB_WriteSettings function for output
	$ServiceResults | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################

# Local volumes must be formatted using NTFS
# W11 STIG V-253265 https://system32.eventsentry.com/stig/viewer/V-253265

# View
Function TweakViewVolumeBadlyFormatted { # RESINFO
	Write-Output "Viewing Local Volumes that are Badly Formatted (non-NTFS)..."
	$ListVolume = Get-volume | Where-Object { $_.DriveType -eq "Fixed" -and $_.DriveLetter -ne $Null }
#		ForEach-Object {
#			$Disk = Get-Partition -DriveLetter $_.DriveLetter -ErrorAction SilentlyContinue | Get-Disk
#			If ($Disk.BusType -notmatch "USB|UASP|SD|MMC") { $_ }
#		}
	$Hash = @{}
	$DriveRules = @{}
	ForEach ($Volume in $ListVolume) {
		$LetterColon = "$($Volume.DriveLetter):"
		$DiskBusType = (Get-Partition -DriveLetter $Volume.DriveLetter -ErrorAction SilentlyContinue | Get-Disk).BusType

		# ---- DriveIni ----
		$Hash[$LetterColon] = $Volume.FileSystem

		# ---- DriveRules ----
		If ($DiskBusType -match "USB|UASP|SD|MMC") {
			$DriveRules[$LetterColon] = @{
				Description = "External Disk $DiskBusType"
			}
		} Else { # Internal disk
			$DriveRules[$LetterColon] = @{
				OkValues    = @('NTFS')
				Description = "Format of the $LetterColon drive"
				Remediation = "Reformat the $LetterColon drive in NTFS (W11 STIG V-253265)"
			}
		}
	}
	$Rules = [ordered]@{}
	$DriveRules.Keys | Sort-Object | ForEach-Object {
		$Rules[$_] = $DriveRules[$_]
	}
	SWMB_GetHashSettings -Hash $Hash -Rules $Rules | SWMB_WriteSettings -Tweak ($MyInvocation.MyCommand.Name -replace '^Tweak', '')
}

################################################################
###### Export Functions
################################################################

# Export functions
Export-ModuleMember -Function Tweak*
