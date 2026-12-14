$root = 'OU=CORP,DC=corp,DC=local'
$mdp = Read-Host 'Mot de passe des comptes' -AsSecureString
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
New-ADUser -Name ($_.Prenom + ' ' + $_.Nom) -GivenName $_.Prenom -Surname
$_.Nom -SamAccountName $_.Login -UserPrincipalName ($_.Login + '@corp.local')
-Path $path -AccountPassword $mdp -Enabled $true
Add-ADGroupMember -Identity ('GG_' + $_.Service) -Members $_.Login
}
Get-ADUser -Filter * -SearchBase ('OU=Utilisateurs,' + $root) | Select-Object
Name,SamAccountName
