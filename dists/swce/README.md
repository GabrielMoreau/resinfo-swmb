# SWCE - Secure Windows Compliance Enforcement

## Context

SWCE stands for Secure Windows Compliance Enforcement.
It is a tool from the SWMB galaxy.

SWCE is a tool that allows you to check the compliance of a workstation with a number of rules.
The rules are not enforced.
An assessment is carried out to identify what needs to be remedied in order to achieve compliance.

There is therefore no risk in running the tool on a workstation.
It is a PowerShell script (`LocalMachine-SWCE.ps1`).
The lines of code are extracted from SWMB modules.
These are only read-only functions on the system.

## Download the SWCE archive

The latest version of the SWCE archive is available on the [download page](https://resinfo-gt.pages.in2p3.fr/swmb/resinfo-swmb/).
However, the website still displays previous versions.

The most recent version is available under the name [SWCE-Latest](https://resinfo-gt.pages.in2p3.fr/swmb/resinfo-swmb/SWCE-Latest.zip).

## Usage

### Simple execution

Unzip the SWCE archive, for example into a temporary folder (this is not best practice, however).
Open a PowerShell console in administrator mode.
Then, if necessary, unlock the script to allow it to run.

```ps1
cd C:\Temp
Invoke-WebRequest -UseBasicParsing `
  -Uri 'https://resinfo-gt.pages.in2p3.fr/swmb/resinfo-swmb/SWCE-Latest.zip' `
  -OutFile '.\SWCE-Latest.zip'
ls *.zip

Expand-Archive -Path '.\SWCE-Latest.zip' -DestinationPath '.\SWCE'
cd '.\SWCE'
ls

Get-ExecutionPolicy -List
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
Unblock-File -Path .\LocalMachine-SWCE.ps1
& .\LocalMachine-SWCE.ps1
```

And that's it!

### CSV export

The `LocalMachine-SWCE.ps1` script has a `-CSVFile` option that allows you to export the results to a CSV file in addition to the TXT output.

```ps1
& .\LocalMachine-SWCE.ps1 -CSVFile report.csv
```

### SWMB Graphical User Interface

In the SWMB graphical interface, there is a `Check Compliance Enforcement` section.
In this section, a `Check LM` button launches a console with the SWCE compliance tests.

### Deploy across a computer inventory

The ZIP archive to be deployed contains an `install.bat` file that must be run on the workstations.
All you need to do is deploy this archive and run the script using your deployment tool.
This is particularly easy with the OCS Inventory software.

You can add a `push-config.ini` file to this archive.
This will upload the compliance tests to a GitLab server with the filenames `LocalMachine-SWCE-%HOSTNAME%.txt` (TXT format) and `LocalMachine-SWCE-%HOSTNAME%.csv` (CSV format).
As a result, you will find two files per computer in your Git repository.
It’s up to you whether you prefer to process one format over the other—or both!

The `push-config.ini` configuration file must specify the server, as well as the project ID, branch, and a token.

```ini
[Default]
GITLAB_Server    = gitlab.example.fr
GITLAB_ProjectId = 1294
GITLAB_Branch    = upload
GITLAB_Token     = F6EKJHKJJHKSBKBJHdhdgk.04.0z0b1ofxb
```

If the Git server is not defined, the compliance tests are written to the local `C:\Temp` folder in the file `LocalMachine-SWCE-PS1.log`.

### Big CSV computers database

On your computer, synchronize your repository.

```
git pull
```

The CSV file for each machine does not contain a column with the machine's name.
This allows you to run a diff (`meld` command) between the files from two machines and highlight only the lines that differ.

However, it is very easy to add a first column with the machine's name afterward.
You can then create a large CSV file that combines all the CSV files on your computer.

```bash
rm -f AllMachines-SWCE.csv
for f in LocalMachine-SWCE*.csv;
do
  h="${f#LocalMachine-SWCE-}"
  h="${h%.csv}"
  sed "s/^/\"$h\",/;" $f >> AllMachines-SWCE.csv
done

loffice AllMachines-SWCE.csv
```

You can now search and sort the columns as you like.

## List of GPOs tested for compliance

Run the `make` command in the current folder and read the `tmp/LocalMachine-SWCE.ps1` file in the temporary folder to get a more accurate list.

| Rule Name       | Description |
|-----------------|-------------|
| `SysRequireAdmin`                | Application must be run under an administrator account |
| `ViewTelemetry`                  | Disable many Telemetry breaks Windows Insider Program and Microsoft Intune enrollment/deployment |
| `ViewCortana`                    | Cortana is a Digital assistant providing voice commands, search, reminders, and personalized assistance |
| `ViewRecall`                     | Recall is a feature that allows you to quickly access your documents, applications, and personal information through indexing |
| `ViewDiagTrack`                  | Connected User Experiences and Telemetry (Diagnostics Tracking Service) - [ANSSI Guide Win10](https://messervices.cyber.gouv.fr/guides/restreindre-la-collecte-de-donnees-sous-windows-10) |
| `ViewPCASvc`                     | Disable Windows Program Compatibility Assistant Service - Aegis-Privacy-Shield |
| `ViewCDPSvc`                     | Disable Connected Devices Platform (Computer + User) Service - Aegis-Privacy-Shield |
| `ViewWERCPlSupport`              | Windows Error Reporting Control Panel Support - Aegis-Privacy-Shield |
| `ViewWAPPush`                    | Device Management Wireless Application Protocol (WAP) Push Message Routing Service - Aegis-Privacy-Shield |
| `ViewAutologgerDiagTrack`        | Disable ETW Autologger DiagTrack Listener during System Startup (Event Tracing for Windows) - [BSI SiSyPHuS Win10](https://www.bsi.bund.de/SharedDocs/Downloads/EN/BSI/Cyber-Security/SiSyPHuS/AP11/Hardening_Guideline.pdf) |
| `ViewUWPAccessLocation`          | Disable device's location access for Windows UWP apps |
| `ViewVBS`                        | VBS (Virtualization-Based Security) |
| `ViewHVCI`                       | Hypervisor-Protected Code Integrity - Enable Core Isolation Memory Integrity, better for VBS (Virtualization-Based Security) |
| `ViewScriptHost`                 | Windows Script Host (execution of *.vbs scripts and alike) - [BSI SiSyPHuS Win10](https://www.bsi.bund.de/SharedDocs/Downloads/EN/BSI/Cyber-Security/SiSyPHuS/AP11/Hardening_Guideline.pdf) |
| `ViewDEP`                        | Data Execution Prevention (DEP) must be configured for at least OptOut - [W11 STIG V-253283](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253283) |
| `ViewASLR`                       | Randomize memory allocations (Bottom-Up ASLR), must be on - Old W10 STIG V-220874 |
| `ViewInsecureGuestLogons`        | Disable SMB client to use insecure guest logons to an SMB server - [W11 STIG V-253360](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253360) |
| `ViewSMBClientSigning`           | Require SMB client to sign message - [W11 STIG V-253449](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253449) |
| `ViewSMBServerSigning`           | Require SMB server to sign message - [W11 STIG V-253451](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253451) |
| `ViewSMB1Protocol`               | Disable Server Message Block (SMB) v1 protocol - [W11 STIG V-253287](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253287) |
| `ViewNetBIOS`                    | NetBIOS over TCP/IP status on all currently installed network interfaces - [ACSC ASD Win11](https://www.cyber.gov.au/sites/default/files/2025-09/hardening_microsoft_windows_11_workstations_september_2025.pdf) |
| `ViewPasswordOnResume`           | Prompt for a password on resume (battery or plugged in) - [W11 STIG V-253380](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253380) - [W11 STIG V-253381](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253381) |
| `ViewMicrosoftAccount`           | Users cannot add or log in to a Microsoft accounts |
| `ViewAutoLogon`                  | Disable or Enable AutoLogon - Enable use the global variable $Global:SWMB_Custom.AutoLogon_UserName |
| `ViewRemovableStorageExe`        | Disable program execution on removable media (USB) - [ACSC ASD Win11](https://www.cyber.gov.au/sites/default/files/2025-09/hardening_microsoft_windows_11_workstations_september_2025.pdf) |
| `ViewSessionLockTimeout`         | Lock System after Inactivity Timeout - [W11 STIG V-253444](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253444) |
| `ViewSEHOP`                      | Enable Structured Exception Handling Overwrite Protection (SEHOP) - [W11 STIG V-253284](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253284) |
| `ViewCredentialGuard`            | Enable Credential Guard service - [W11 STIG V-253370](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253370) |
| `ViewUserInAdminGroup`           | Limit Users in Admin Group - [W11 STIG V-253269](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253269) |
| `ViewWindowsServicingLevel`      | Windows systems must be maintained - [W11 STIG V-253263](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253263) |
| `ViewLanManAuthLevelHigh`        | Enable LanMan Authentication Level to NTLMv2 - [W11 STIG V-253462](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253462) |
| `ViewPrintOverHTTP`              | Disable Printing over HTTP - [W11 STIG V-253376](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253376) |
| `ViewConnectionSharing`          | Disable Internet Connection Sharing - [W11 STIG V-253361](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253361) |
| `ViewAnonymousNameTranslation`   | Disable Anonymous SID/Name translation - [W11 STIG V-253452](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253452) |
| `ViewAnonymousSAMEnumeration`    | Disable Anonymous enumeration of SAM accounts - [W11 STIG V-253453](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253453) |
| `ViewAnonymousShareEnumeration`  | Disable Anonymous enumeration of shares - [W11 STIG V-253454](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253454) |
| `ViewAnonymousShareAccess`       | Disable Anonymous access to Named Pipes and Shares - [W11 STIG V-253456](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253456) |
| `ViewRemoteAssistance`           | Disable (Solicited) Remote Assistance - [W11 STIG V-253382](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253382) |
| `ViewRemoteDesktop`              | Disable Remote Desktop Service |
| `ViewRDCSavePassword`            | Remote Desktop Client could not save Passwords - [W11 STIG V-253402](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253402) |
| `ViewRDCShareLocalDrive`         | Remote Desktop Client could not share Local Drive - [W11 STIG V-253403](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253403) |
| `ViewWinRMBasicAuth`             | Disable Windows Remote Management Basic Authentication Client - [W11 STIG V-253416](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253416) - Service - [W11 STIG V-253418](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253418) |
| `ViewTargetRelease`              | Windows Target Release Version - Set use the global variable $Global:SWMB_Custom.WindowsXX.TargetReleaseVersionInfo (XX = 10 or 11) |
| `ViewAutoplay`                   | Disable Autoplay for non Volume - [W11 STIG V-253386](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253386) |
| `ViewAutorun`                    | Disable Autorun on all kinds of drives - [W11 STIG V-253388](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253388) - Prevent autorun commands - [W11 STIG V-253387](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253387) |
| `ViewIISCore`                    | Disable Internet Information System (IIS) Core - [W11 STIG V-253275](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253275) |
| `ViewNetworkOnLockScreen`        | Hide network options from Logon and Lock Screen - [W11 STIG V-253378](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253378) |
| `ViewCameraFromLockScreen`       | Camera access from the lock screen must be disabled - [W11 STIG V-253350](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253350) |
| `ViewWidgetsNewsAndInterests`    | Disable or Enable Widget news and interests |
| `ViewMostUsedApps`               | Show or Hide Most Used Apps |
| `ViewEdgeSendBrowsingHistory`    | Prevents personalization of ads, search and news by sending browsing history to Microsoft |
| `ViewPowerShellV2`               | PowerShell 2.0 feature must be disabled - [W11 STIG V-253285](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253285) |
| `ViewTelnetClient`               | Uninstall Telnet Client - [W11 STIG V-253278](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253278) |
| `ViewTFTPClient`                 | Uninstall TFTP Client - [W11 STIG V-253279](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253279) |
| `ViewWindowsHello`               | Windows Hello Authentification |
| `ViewAdobeEnhancedSecurity`      | Adobe Enhanced Security in a Standalone Application or In Browser - [App STIG V-213168](https://www.stigviewer.com/stigs/adobe_acrobat_reader_dc_continuous_track/2021-06-22/finding/V-213168) - [App STIG V-213169](https://www.stigviewer.com/stigs/adobe_acrobat_reader_dc_continuous_track/2021-06-22/finding/V-213169) |
| `ViewAdminNetApps`               | Disabling Net Applications for Admins - [W11 STIG V-253294](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253294) |
| `ViewFirefoxTLS`                 | Firefox TLS Minimum Version - [App STIG V-251546](https://www.stigviewer.com/stigs/mozilla_firefox/2025-02-11/finding/V-251546) |
| `ViewTCBPrivilege`               | Unset Trusted Computing Base Privilege - Set use the global variable $Global:SWMB_Custom.TCBPrivilege - [W11 STIG V-253481](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253481) |
| `ViewCreateTokenObject`          | Unset Create a Token Object all accounts - Set use the global variable $Global:SWMB_Custom.CreateTokenObject - [W11 STIG V-253486](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253486) |
| `ViewDebugPrograms`              | Unset Debug Programs user right only to the Administrators group - Set use the global variable $Global:SWMB_Custom.DebugPrograms - [W11 STIG V-253490](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253490) |
| `ViewPasswordPolicy`             | PasswordHistorySize - [W11 STIG V-253300](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253300) - MinimumPasswordAge - [W11 STIG V-253301](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253301) - MaximumPasswordAge - [W11 STIG V-253302](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253302) - MinimumPasswordLength - [W11 STIG V-253303](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253303) |
| `ViewPasswordComplexity`         | Enable Password complexity filter - [W11 STIG V-253304](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253304) |
| `ViewPasswordClearText`          | Disable Reversible password encryption - [W11 STIG V-253305](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253305) |
| `ViewPasswordLMHash`             | Disable Password LM Hash Storage - [W11 STIG V-253305](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253461) |
| `ViewPrivilegesElevation`        | Disable Elevation of privileges during installation - [W11 STIG V-253411](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253411) |
| `ViewVolumeBadlyFormatted`       | Local volumes must be formatted using NTFS - [W11 STIG V-253265](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253265) |
| `ViewBitlocker`                  | Enable Bitlocker on all fixed drives (Tweak Enable is done interactively) - [W11 STIG V-253259](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253259) |
| `ViewBitlockerTPM`               | BitLocker PIN for pre-boot authentication - [W11 STIG V-253260](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253260) - BitLocker PIN with a minimum length for pre-boot authentication - [W11 STIG V-253261](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253261) |
| `ViewUEFICA23`                   | SecureBoot UEFI CA 2023 Update |
| `ViewAntivirusServices`          | Windows must use an antivirus program - [W11 STIG V-253264](https://www.stigviewer.com/stigs/microsoft-windows-11-security-technical-implementation-guide/2025-05-15/finding/V-253264) |
