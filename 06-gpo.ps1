Set-ADDefaultDomainPasswordPolicy -Identity corp.local -MinPasswordLength 10
-ComplexityEnabled $true -LockoutThreshold 5 -LockoutDuration 00:15:00 -
LockoutObservationWindow 00:15:00
$root = 'OU=CORP,DC=corp,DC=local'
New-GPO -Name 'GPO_Lecteurs_Reseau' | New-GPLink -Target ('OU=Utilisateurs,'
+ $root) | Out-Null
New-GPO -Name 'GPO_Postes' | New-GPLink -Target ('OU=Postes,OU=Ordinateurs,'
+ $root) | Out-Null
New-GPO -Name 'GPO_Restrictions' | Out-Null
foreach ($s in 'Direction','Compta','Commercial') {
New-GPLink -Name 'GPO_Restrictions' -Target ('OU=' + $s +
',OU=Utilisateurs,' + $root) | Out-Null
}
Set-GPRegistryValue -Name 'GPO_Restrictions' -Key
'HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer' -ValueName
NoControlPanel -Type DWord -Value 1
Set-GPRegistryValue -Name 'GPO_Restrictions' -Key
'HKCU\Software\Policies\Microsoft\Windows\System' -ValueName DisableCMD -Type
DWord -Value 1
Set-GPRegistryValue -Name 'GPO_Postes' -Key
'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -ValueName
InactivityTimeoutSecs -Type DWord -Value 600
Write-Host 'GPO creees et liees'
