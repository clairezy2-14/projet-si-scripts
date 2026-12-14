$root = 'OU=CORP,DC=corp,DC=local'
$g = 'OU=Groupes,' + $root
foreach ($n in 'GG_Direction','GG_Compta','GG_IT','GG_Commercial','GG_Tous')
{
New-ADGroup -Name $n -GroupScope Global -GroupCategory Security -Path $g
}
foreach ($n in
'DL_Commun_RW','DL_Compta_RW','DL_Compta_R','DL_Direction_RW','DL_IT_RW','DL_
Commercial_RW','DL_Inter_RW') {
New-ADGroup -Name $n -GroupScope DomainLocal -GroupCategory Security -Path
$g
}
Add-ADGroupMember -Identity GG_Tous -Members
GG_Direction,GG_Compta,GG_IT,GG_Commercial
Add-ADGroupMember -Identity DL_Commun_RW -Members GG_Tous
Add-ADGroupMember -Identity DL_Compta_RW -Members GG_Compta
Add-ADGroupMember -Identity DL_Compta_R -Members GG_Direction
Add-ADGroupMember -Identity DL_Direction_RW -Members GG_Direction
Add-ADGroupMember -Identity DL_IT_RW -Members GG_IT
Add-ADGroupMember -Identity DL_Commercial_RW -Members GG_Commercial
Add-ADGroupMember -Identity DL_Inter_RW -Members GG_IT
Write-Host 'Groupes crees'
