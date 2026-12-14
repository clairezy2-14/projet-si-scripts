$racine = 'C:\Partages' 
$dossiers = 'Commun','Compta','Direction','IT','Commercial','Inter_Forets' 
foreach ($d in $dossiers) { New-Item -ItemType Directory -Path ($racine + '\' 
+ $d) -Force | Out-Null } 
function Set-Droits($dossier, $rw, $ro) { 
icacls $dossier /inheritance:r | Out-Null 
icacls $dossier /grant 'Administrators:(OI)(CI)F' 'SYSTEM:(OI)(CI)F' | Out
Null 
icacls $dossier /grant ('CORP\' + $rw + ':(OI)(CI)M') | Out-Null 
if ($ro) { icacls $dossier /grant ('CORP\' + $ro + ':(OI)(CI)RX') | Out
Null } 
} 
Set-Droits 'C:\Partages\Commun' 'DL_Commun_RW' $null 
Set-Droits 'C:\Partages\Compta' 'DL_Compta_RW' 'DL_Compta_R' 
Set-Droits 'C:\Partages\Direction' 'DL_Direction_RW' $null 
Set-Droits 'C:\Partages\IT' 'DL_IT_RW' $null 
Set-Droits 'C:\Partages\Commercial' 'DL_Commercial_RW' $null 
Set-Droits 'C:\Partages\Inter_Forets' 'DL_Inter_RW' $null 
foreach ($d in $dossiers) { 
New-SmbShare -Name $d -Path ($racine + '\' + $d) -FullAccess 'Everyone' 
FolderEnumerationMode AccessBased 
} 
Get-SmbShare
