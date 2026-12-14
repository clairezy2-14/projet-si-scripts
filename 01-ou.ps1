$racine = 'DC=corp,DC=local'
$root = 'OU=CORP,' + $racine
New-ADOrganizationalUnit -Name CORP -Path $racine -
ProtectedFromAccidentalDeletion $false
foreach ($n in 'Utilisateurs','Groupes','Ordinateurs','Comptes_Service') {
New-ADOrganizationalUnit -Name $n -Path $root -
ProtectedFromAccidentalDeletion $false
}
foreach ($n in 'Direction','Compta','IT','Commercial') {
New-ADOrganizationalUnit -Name $n -Path ('OU=Utilisateurs,' + $root) -
ProtectedFromAccidentalDeletion $false
}
foreach ($n in 'Postes','Serveurs') {
New-ADOrganizationalUnit -Name $n -Path ('OU=Ordinateurs,' + $root) -
ProtectedFromAccidentalDeletion $false
}
Write-Host 'OU creees'
