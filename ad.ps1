$ErrorActionPreference = 'Stop'
$racine = 'DC=corp,DC=local'
$root = 'OU=CORP,' + $racine
$mdp = Read-Host 'Mot de passe des comptes' -AsSecureString

Write-Host '1/6 Unites d organisation'
New-ADOrganizationalUnit -Name CORP -Path $racine -ProtectedFromAccidentalDeletion $false
foreach ($n in 'Utilisateurs','Groupes','Ordinateurs','Comptes_Service') { New-ADOrganizationalUnit -Name $n -Path $root -ProtectedFromAccidentalDeletion $false }
foreach ($n in 'Direction','Compta','IT','Commercial') { New-ADOrganizationalUnit -Name $n -Path ('OU=Utilisateurs,' + $root) -ProtectedFromAccidentalDeletion $false }
foreach ($n in 'Postes','Serveurs') { New-ADOrganizationalUnit -Name $n -Path ('OU=Ordinateurs,' + $root) -ProtectedFromAccidentalDeletion $false }

Write-Host '2/6 Groupes'
$g = 'OU=Groupes,' + $root
foreach ($n in 'GG_Direction','GG_Compta','GG_IT','GG_Commercial','GG_Tous') { New-ADGroup -Name $n -GroupScope Global -GroupCategory Security -Path $g }
foreach ($n in 'DL_Commun_RW','DL_Compta_RW','DL_Compta_R','DL_Direction_RW','DL_IT_RW','DL_Commercial_RW','DL_Inter_RW') { New-ADGroup -Name $n -GroupScope DomainLocal -GroupCategory Security -Path $g }
Add-ADGroupMember -Identity GG_Tous -Members GG_Direction,GG_Compta,GG_IT,GG_Commercial
Add-ADGroupMember -Identity DL_Commun_RW -Members GG_Tous
Add-ADGroupMember -Identity DL_Compta_RW -Members GG_Compta
Add-ADGroupMember -Identity DL_Compta_R -Members GG_Direction
Add-ADGroupMember -Identity DL_Direction_RW -Members GG_Direction
Add-ADGroupMember -Identity DL_IT_RW -Members GG_IT
Add-ADGroupMember -Identity DL_Commercial_RW -Members GG_Commercial
Add-ADGroupMember -Identity DL_Inter_RW -Members GG_IT

Write-Host '3/6 Utilisateurs'
$csv = @'
Prenom,Nom,Login,Service
Mona,Fenianos,dir.fenianos,Direction
Lea,Sayde,lea.sayde,Compta
Joy,Sayde,joy.sayde,Compta
Pierre,Admin,pierre.admin,IT
Noe,Support,Noe.support,IT
Coline,Mennrath,coline.mennrath,Commercial
'@
$csv | ConvertFrom-Csv | ForEach-Object {
  $path = 'OU=' + $_.Service + ',OU=Utilisateurs,' + $root
  New-ADUser -Name ($_.Prenom + ' ' + $_.Nom) -GivenName $_.Prenom -Surname $_.Nom -SamAccountName $_.Login -UserPrincipalName ($_.Login + '@corp.local') -Path $path -AccountPassword $mdp -Enabled $true
  Add-ADGroupMember -Identity ('GG_' + $_.Service) -Members $_.Login
}

Write-Host '4/6 Partages et permissions'
$base = 'C:\Partages'
$dossiers = 'Commun','Compta','Direction','IT','Commercial','Inter_Forets'
foreach ($d in $dossiers) { New-Item -ItemType Directory -Path ($base + '\' + $d) -Force | Out-Null }
function Set-Droits($dossier, $rw, $ro) {
  icacls $dossier /inheritance:r | Out-Null
  icacls $dossier /grant 'Administrators:(OI)(CI)F' 'SYSTEM:(OI)(CI)F' | Out-Null
  icacls $dossier /grant ('CORP\' + $rw + ':(OI)(CI)M') | Out-Null
  if ($ro) { icacls $dossier /grant ('CORP\' + $ro + ':(OI)(CI)RX') | Out-Null }
}
Set-Droits 'C:\Partages\Commun' 'DL_Commun_RW' $null
Set-Droits 'C:\Partages\Compta' 'DL_Compta_RW' 'DL_Compta_R'
Set-Droits 'C:\Partages\Direction' 'DL_Direction_RW' $null
Set-Droits 'C:\Partages\IT' 'DL_IT_RW' $null
Set-Droits 'C:\Partages\Commercial' 'DL_Commercial_RW' $null
Set-Droits 'C:\Partages\Inter_Forets' 'DL_Inter_RW' $null
foreach ($d in $dossiers) { New-SmbShare -Name $d -Path ($base + '\' + $d) -FullAccess 'Everyone' -FolderEnumerationMode AccessBased | Out-Null }

Write-Host '5/6 Dossiers personnels'
New-Item -ItemType Directory -Path C:\Homes -Force | Out-Null
icacls C:\Homes /inheritance:r | Out-Null
icacls C:\Homes /grant 'Administrators:(OI)(CI)F' 'SYSTEM:(OI)(CI)F' 'Authenticated Users:(RX)' | Out-Null
New-SmbShare -Name 'Homes$' -Path C:\Homes -FullAccess 'Everyone' -FolderEnumerationMode AccessBased | Out-Null
Get-ADUser -Filter * -SearchBase ('OU=Utilisateurs,' + $root) | ForEach-Object {
  $dir = 'C:\Homes\' + $_.SamAccountName
  New-Item -ItemType Directory -Path $dir -Force | Out-Null
  icacls $dir /inheritance:r | Out-Null
  icacls $dir /grant 'Administrators:(OI)(CI)F' 'SYSTEM:(OI)(CI)F' | Out-Null
  icacls $dir /grant ('CORP\' + $_.SamAccountName + ':(OI)(CI)M') | Out-Null
  Set-ADUser -Identity $_ -HomeDirectory ('\\dc01-corp\Homes$\' + $_.SamAccountName) -HomeDrive 'H:'
}

Write-Host '6/6 Strategies de groupe'
Set-ADDefaultDomainPasswordPolicy -Identity corp.local -MinPasswordLength 10 -ComplexityEnabled $true -LockoutThreshold 5 -LockoutDuration 00:15:00 -LockoutObservationWindow 00:15:00
New-GPO -Name 'GPO_Lecteurs_Reseau' | New-GPLink -Target ('OU=Utilisateurs,' + $root) | Out-Null
New-GPO -Name 'GPO_Postes' | New-GPLink -Target ('OU=Postes,OU=Ordinateurs,' + $root) | Out-Null
New-GPO -Name 'GPO_Restrictions' | Out-Null
foreach ($s in 'Direction','Compta','Commercial') { New-GPLink -Name 'GPO_Restrictions' -Target ('OU=' + $s + ',OU=Utilisateurs,' + $root) | Out-Null }
Set-GPRegistryValue -Name 'GPO_Restrictions' -Key 'HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer' -ValueName NoControlPanel -Type DWord -Value 1 | Out-Null
Set-GPRegistryValue -Name 'GPO_Restrictions' -Key 'HKCU\Software\Policies\Microsoft\Windows\System' -ValueName DisableCMD -Type DWord -Value 1 | Out-Null
Set-GPRegistryValue -Name 'GPO_Postes' -Key 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -ValueName InactivityTimeoutSecs -Type DWord -Value 600 | Out-Null
Write-Host 'Termine : OU, groupes, 6 comptes, partages, dossiers personnels, GPO'
