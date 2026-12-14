$base = 'https://raw.githubusercontent.com/clairezy2-14/projet-si-
scripts/main/'
foreach ($f in '01-ou.ps1','02-groupes.ps1','03-utilisateurs.ps1','04-
partages.ps1','05-homes.ps1','06-gpo.ps1') {
Invoke-WebRequest -UseBasicParsing -Uri ($base + $f) -OutFile $f
Write-Host ('Telecharge : ' + $f)
}
