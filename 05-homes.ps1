$root = 'OU=CORP,DC=corp,DC=local'
New-Item -ItemType Directory -Path C:\Homes -Force | Out-Null
icacls C:\Homes /inheritance:r | Out-Null
icacls C:\Homes /grant 'Administrators:(OI)(CI)F' 'SYSTEM:(OI)(CI)F'
'Authenticated Users:(RX)' | Out-Null
New-SmbShare -Name 'Homes$' -Path C:\Homes -FullAccess 'Everyone' -
FolderEnumerationMode AccessBased
Get-ADUser -Filter * -SearchBase ('OU=Utilisateurs,' + $root) | ForEach-
Object {
$dir = 'C:\Homes\' + $_.SamAccountName
New-Item -ItemType Directory -Path $dir -Force | Out-Null
icacls $dir /inheritance:r | Out-Null
icacls $dir /grant 'Administrators:(OI)(CI)F' 'SYSTEM:(OI)(CI)F' | Out-Null
icacls $dir /grant ('CORP\' + $_.SamAccountName + ':(OI)(CI)M') | Out-Null
Set-ADUser -Identity $_ -HomeDirectory ('\\dc01-corp\Homes$\' +
$_.SamAccountName) -HomeDrive 'H:'
}
Write-Host 'Dossiers personnels crees'
