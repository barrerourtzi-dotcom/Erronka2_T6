# ==================================================================
#  AD-kudeaketa.ps1  -  SEA IE7: Active Directory PowerShell bidez
#  WS_T6 zerbitzarian exekutatu, administratzaile gisa (PowerShell ISE)
#  Proba objektuak "Proba" OUan sortzen dira, benetakoak ez ukitzeko.
# =====================================================================

Set-StrictMode -Version Latest        # Akatsak goiz detektatzeko (aldagai ez-definituak...)
$ErrorActionPreference = 'Stop'        # Errore bat dagoenean catch-era joateko
Import-Module ActiveDirectory

$Domeinua  = (Get-ADDomain).DistinguishedName          # DC=core,DC=lan
$OuGurasoa = "OU=Core,$Domeinua"
$OuProba   = "OU=Proba,$OuGurasoa"
$Taldea    = 'ProbaTaldea'
$Erabiltzaileak = @(
    @{ Izena = 'Ane';   Abizena = 'Proba'; Kontua = 'aproba' },
    @{ Izena = 'Mikel'; Abizena = 'Proba'; Kontua = 'mproba' }
)

# ---------------------------------------------------------------------
# 1. ANTOLAKUNTZA-UNITATEA (OU)
# ---------------------------------------------------------------------
if (-not (Get-ADOrganizationalUnit -Filter "Name -eq 'Proba'" -SearchBase $OuGurasoa -ErrorAction SilentlyContinue)) {
    New-ADOrganizationalUnit -Name 'Proba' -Path $OuGurasoa -ProtectedFromAccidentalDeletion $false
    Write-Host "OU sortuta: $OuProba" -ForegroundColor Green
} else {
    Write-Host "OUa badago: $OuProba" -ForegroundColor Yellow
}

# ---------------------------------------------------------------------
# 2. TALDEA
# ---------------------------------------------------------------------
if (-not (Get-ADGroup -Filter "Name -eq '$Taldea'")) {
    New-ADGroup -Name $Taldea -GroupScope Global -GroupCategory Security -Path $OuProba `
                -Description 'SEA IE7 proba taldea'
    Write-Host "Taldea sortuta: $Taldea" -ForegroundColor Green
} else {
    Write-Host "Taldea badago: $Taldea" -ForegroundColor Yellow
}

# ---------------------------------------------------------------------
# 3. ERABILTZAILEAK (begizta + try/catch)
#    Proba kontuak desgaituta sortzen dira, pasahitzik gabe:
#    administratzaileak gaitu behar ditu pasahitza jarri ondoren.
# ---------------------------------------------------------------------
foreach ($E in $Erabiltzaileak) {
    try {
        if (Get-ADUser -Filter "SamAccountName -eq '$($E.Kontua)'") {
            Write-Host "Erabiltzailea badago: $($E.Kontua)" -ForegroundColor Yellow
            continue
        }
        New-ADUser -Name "$($E.Izena) $($E.Abizena)" `
                   -GivenName $E.Izena -Surname $E.Abizena `
                   -SamAccountName $E.Kontua `
                   -UserPrincipalName "$($E.Kontua)@core.lan" `
                   -Path $OuProba -Enabled $false
        Add-ADGroupMember -Identity $Taldea -Members $E.Kontua
        Write-Host "Sortuta eta taldean sartuta: $($E.Kontua)" -ForegroundColor Green
    }
    catch {
        Write-Host "ERROREA $($E.Kontua): $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Erabiltzaile baten aldaketa: deskribapena eta saila
Set-ADUser -Identity 'aproba' -Description 'Proba kontua (SEA IE7)' -Department 'IT'

# ---------------------------------------------------------------------
# 4. KONTSULTAK (iragazkiak + pipe-ak)
# ---------------------------------------------------------------------
Write-Host "`n--- Erabiltzaileak: Proba OUkoak ---" -ForegroundColor Cyan
Get-ADUser -Filter * -SearchBase $OuProba -Properties Description, Department |
    Select-Object SamAccountName, Name, Enabled, Department, Description |
    Format-Table -AutoSize

Write-Host "--- Erabiltzaileak: desgaitutako kontuak domeinu osoan ---" -ForegroundColor Cyan
Get-ADUser -Filter 'Enabled -eq $false' | Select-Object SamAccountName, DistinguishedName | Format-Table -AutoSize

Write-Host "--- Taldeak: segurtasun-talde globalak, izenaren arabera ordenatuta ---" -ForegroundColor Cyan
Get-ADGroup -Filter "GroupCategory -eq 'Security' -and GroupScope -eq 'Global'" -SearchBase $OuGurasoa |
    Sort-Object Name | Select-Object Name, GroupScope | Format-Table -AutoSize

Write-Host "--- Taldeak: kide kopurua talde bakoitzeko ---" -ForegroundColor Cyan
Get-ADGroup -Filter * -SearchBase $OuGurasoa |
    ForEach-Object { [PSCustomObject]@{ Taldea = $_.Name; Kideak = @(Get-ADGroupMember $_).Count } } |
    Sort-Object Kideak -Descending | Format-Table -AutoSize

Write-Host "--- Ekipoak: Windows 11 bezeroak ---" -ForegroundColor Cyan
Get-ADComputer -Filter "OperatingSystem -like '*Windows 11*'" -Properties OperatingSystem, LastLogonDate |
    Select-Object Name, OperatingSystem, LastLogonDate | Format-Table -AutoSize

Write-Host "--- OUak: zuhaitza ---" -ForegroundColor Cyan
Get-ADOrganizationalUnit -Filter * | Sort-Object DistinguishedName |
    Select-Object Name, DistinguishedName | Format-Table -AutoSize

Write-Host "--- Laburpena: objektu kopurua motaren arabera ---" -ForegroundColor Cyan
Get-ADObject -Filter "ObjectClass -eq 'user' -or ObjectClass -eq 'group' -or ObjectClass -eq 'organizationalUnit'" |
    Group-Object ObjectClass | Select-Object Name, Count | Format-Table -AutoSize

# ---------------------------------------------------------------------
# 5. GARBIKETA (aukerakoa): probak amaitzean, deskomentatu eta exekutatu
# ---------------------------------------------------------------------
# Remove-ADOrganizationalUnit -Identity $OuProba -Recursive -Confirm:$false
