param([switch]$TrustOnly)
$ErrorActionPreference = 'Stop'
try {
    $package = Join-Path $PSScriptRoot 'SiriusXM.msix'
    $certPath = Join-Path $PSScriptRoot 'SiriusXM-Publisher.cer'
    $cert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new($certPath)
    if ($cert.Subject -ne 'CN=JamieeLee') { throw 'Unexpected certificate publisher.' }
    if ($cert.NotAfter -lt (Get-Date) -or $cert.NotBefore -gt (Get-Date)) { throw 'Certificate is not currently valid.' }
    $signature = Get-AuthenticodeSignature -LiteralPath $package
    if (!$signature.SignerCertificate -or $signature.SignerCertificate.Thumbprint -ne $cert.Thumbprint) {
        throw 'The package signing certificate does not match the supplied public certificate.'
    }
    if ($signature.Status -in @('HashMismatch','NotSigned')) { throw "Package signature error: $($signature.Status)" }
    $store = "Cert:\LocalMachine\TrustedPeople\$($cert.Thumbprint)"
    if ($TrustOnly) {
        if (!(Test-Path $store)) {
            Import-Certificate -FilePath $certPath -CertStoreLocation 'Cert:\LocalMachine\TrustedPeople' | Out-Null
        }
        exit 0
    }
    Write-Host 'SiriusXM Upgrade - unofficial Windows-managed desktop app'
    Write-Host 'Not affiliated with or signed by SiriusXM.'
    if (!(Test-Path $store) -and $signature.Status -ne 'Valid') {
        Write-Host ''
        Write-Host 'This package uses an independent signing certificate.'
        Write-Host 'Installing it requires trusting the certificate in Local Computer > Trusted People.'
        Write-Host 'Only continue if you trust the repository and obtained these files from it.'
        Write-Host "Publisher: $($cert.Subject)"
        Write-Host "Certificate thumbprint: $($cert.Thumbprint)"
        Write-Host 'Windows will trust other packages signed with the same certificate as well.'
        $answer = Read-Host 'Trust this certificate and install SiriusXM? [y/N]'
        if ($answer -notmatch '^(y|yes)$') { Write-Host 'Installation cancelled.'; exit 0 }
        $arguments = '-NoProfile -ExecutionPolicy Bypass -File "' + $PSCommandPath + '" -TrustOnly'
        $child = Start-Process -FilePath "$PSHOME\powershell.exe" -ArgumentList $arguments -Verb RunAs -Wait -PassThru
        if ($child.ExitCode -ne 0 -or !(Test-Path $store)) { throw 'Certificate installation failed or was cancelled.' }
    } else {
        Write-Host 'The signing certificate is already trusted.'
        $answer = Read-Host 'Install or update SiriusXM? [y/N]'
        if ($answer -notmatch '^(y|yes)$') { Write-Host 'Installation cancelled.'; exit 0 }
    }
    Add-AppxPackage -Path $package
    Write-Host 'Installation complete. Open SiriusXM from the Start menu.'
    exit 0
} catch {
    Write-Host "Installation failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
