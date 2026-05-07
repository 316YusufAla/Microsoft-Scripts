# /\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\
# Shared Mailbox Permissions Export Script
# Made by Yusuf
# /\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\


$ExportPath = "C:\SharedMailboxPermissions.csv"

$SharedMailboxes = Get-EXOMailbox -RecipientTypeDetails SharedMailbox -ResultSize Unlimited

Write-Host "Aantal shared mailboxen gevonden: $($SharedMailboxes.Count)" -ForegroundColor Cyan

$Report = foreach ($Mailbox in $SharedMailboxes) {

    Write-Host "Verwerken: $($Mailbox.PrimarySmtpAddress)" -ForegroundColor Yellow

    # Full Access rechten
    $FullAccessPermissions = Get-EXOMailboxPermission -Identity $Mailbox.PrimarySmtpAddress |
        Where-Object {
            $_.AccessRights -contains "FullAccess" -and
            $_.IsInherited -eq $false -and
            $_.User -notlike "NT AUTHORITY\SELF"
        }

    foreach ($Permission in $FullAccessPermissions) {
        [PSCustomObject]@{
            SharedMailboxName    = $Mailbox.DisplayName
            SharedMailboxAddress = $Mailbox.PrimarySmtpAddress
            PermissionType       = "Full Access"
            User                 = $Permission.User
            AccessRights         = ($Permission.AccessRights -join ", ")
        }
    }

    # Send As rechten
    $SendAsPermissions = Get-EXORecipientPermission -Identity $Mailbox.PrimarySmtpAddress |
        Where-Object {
            $_.AccessRights -contains "SendAs" -and
            $_.IsInherited -eq $false -and
            $_.Trustee -notlike "NT AUTHORITY\SELF"
        }

    foreach ($Permission in $SendAsPermissions) {
        [PSCustomObject]@{
            SharedMailboxName    = $Mailbox.DisplayName
            SharedMailboxAddress = $Mailbox.PrimarySmtpAddress
            PermissionType       = "Send As"
            User                 = $Permission.Trustee
            AccessRights         = ($Permission.AccessRights -join ", ")
        }
    }
}

$Report | Export-Csv -Path $ExportPath -NoTypeInformation -Encoding UTF8 -Delimiter ";"

Write-Host ""
Write-Host "Klaar." -ForegroundColor Green
Write-Host "Aantal shared mailboxen: $($SharedMailboxes.Count)"
Write-Host "Rapport opgeslagen als: $ExportPath"