$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$dist = Join-Path $root 'dist'
$stage = Join-Path $dist 'win-unpacked'
if (!(Test-Path (Join-Path $stage 'SiriusXM.exe'))) { throw 'Packaged executable missing' }
$sdk = Get-ChildItem (Join-Path ${env:ProgramFiles(x86)} 'Windows Kits\10\bin') -Directory |
    Where-Object { Test-Path (Join-Path $_.FullName 'x64\makeappx.exe') } |
    Sort-Object { [version]$_.Name } -Descending | Select-Object -First 1
if (!$sdk) { throw 'Windows SDK MakeAppx not found' }
$makeappx = Join-Path $sdk.FullName 'x64\makeappx.exe'
$signtool = Join-Path $sdk.FullName 'x64\signtool.exe'
$assets = Join-Path $stage 'Assets'
New-Item -ItemType Directory -Force $assets | Out-Null
foreach ($size in @(150, 50, 44)) {
    Copy-Item (Join-Path $root "build\generated\$size.png") (Join-Path $assets "$size.png") -Force
}
$pkg = Get-Content (Join-Path $root 'package.json') -Raw | ConvertFrom-Json
$version = "$($pkg.version).0"
$publisher = 'CN=JamieeLee'
$manifest = @"
<?xml version="1.0" encoding="utf-8"?>
<Package xmlns="http://schemas.microsoft.com/appx/manifest/foundation/windows10"
         xmlns:uap="http://schemas.microsoft.com/appx/manifest/uap/windows10"
         xmlns:rescap="http://schemas.microsoft.com/appx/manifest/foundation/windows10/restrictedcapabilities"
         IgnorableNamespaces="uap rescap">
  <Identity Name="JamieeLee.SiriusXMUpgrade" Publisher="$publisher" Version="$version" ProcessorArchitecture="x64" />
  <Properties>
    <DisplayName>SiriusXM</DisplayName>
    <PublisherDisplayName>JamieeLee (unofficial)</PublisherDisplayName>
    <Logo>Assets\50.png</Logo>
  </Properties>
  <Resources><Resource Language="en-US" /></Resources>
  <Dependencies>
    <TargetDeviceFamily Name="Windows.Desktop" MinVersion="10.0.22000.0" MaxVersionTested="10.0.26100.0" />
  </Dependencies>
  <Applications>
    <Application Id="SiriusXM" Executable="SiriusXM.exe" EntryPoint="Windows.FullTrustApplication">
      <uap:VisualElements DisplayName="SiriusXM" Description="Unofficial SiriusXM desktop player" BackgroundColor="transparent" Square150x150Logo="Assets\150.png" Square44x44Logo="Assets\44.png" />
    </Application>
  </Applications>
  <Capabilities><rescap:Capability Name="runFullTrust" /></Capabilities>
</Package>
"@
$manifestPath = Join-Path $stage 'AppxManifest.xml'
[IO.File]::WriteAllText($manifestPath, $manifest, [Text.UTF8Encoding]::new($false))
$bundle = Join-Path $dist 'msix-install'
New-Item -ItemType Directory -Force $bundle | Out-Null
$output = Join-Path $bundle 'SiriusXM.msix'
& $makeappx pack /d $stage /p $output /o
if ($LASTEXITCODE -ne 0) { throw "MakeAppx failed: $LASTEXITCODE" }

$certPath = Join-Path $bundle 'SiriusXM-Publisher.cer'
if (![string]::IsNullOrWhiteSpace($env:MSIX_CERTIFICATE_BASE64)) {
    $pfx = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString() + '.pfx')
    try {
        [IO.File]::WriteAllBytes($pfx, [Convert]::FromBase64String($env:MSIX_CERTIFICATE_BASE64))
        $cert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new(
            $pfx, $env:MSIX_CERTIFICATE_PASSWORD,
            [System.Security.Cryptography.X509Certificates.X509KeyStorageFlags]::EphemeralKeySet)
        if ($cert.Subject -ne $publisher) { throw "Signing certificate subject must be $publisher" }
        & $signtool sign /fd SHA256 /f $pfx /p $env:MSIX_CERTIFICATE_PASSWORD $output
        if ($LASTEXITCODE -ne 0) { throw "SignTool failed: $LASTEXITCODE" }
        [IO.File]::WriteAllBytes($certPath, $cert.Export([System.Security.Cryptography.X509Certificates.X509ContentType]::Cert))
        $cert.Dispose()
    } finally { Remove-Item $pfx -Force -ErrorAction SilentlyContinue }
} else {
    # Create a short-lived build-only private key in memory instead of using
    # the PowerShell certificate provider (which is absent on some runners).
    $rsa = [System.Security.Cryptography.RSA]::Create(2048)
    $cert = $null
    $pfx = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString() + '.pfx')
    $password = [guid]::NewGuid().ToString('N') + [guid]::NewGuid().ToString('N')
    try {
        $request = [System.Security.Cryptography.X509Certificates.CertificateRequest]::new(
            $publisher, $rsa,
            [System.Security.Cryptography.HashAlgorithmName]::SHA256,
            [System.Security.Cryptography.RSASignaturePadding]::Pkcs1)
        $request.CertificateExtensions.Add([System.Security.Cryptography.X509Certificates.X509BasicConstraintsExtension]::new($false, $false, 0, $true))
        $request.CertificateExtensions.Add([System.Security.Cryptography.X509Certificates.X509KeyUsageExtension]::new(
            [System.Security.Cryptography.X509Certificates.X509KeyUsageFlags]::DigitalSignature, $true))
        $eku = [System.Security.Cryptography.OidCollection]::new()
        [void]$eku.Add([System.Security.Cryptography.Oid]::new('1.3.6.1.5.5.7.3.3'))
        $request.CertificateExtensions.Add([System.Security.Cryptography.X509Certificates.X509EnhancedKeyUsageExtension]::new($eku, $false))
        $cert = $request.CreateSelfSigned([DateTimeOffset]::UtcNow.AddMinutes(-5), [DateTimeOffset]::UtcNow.AddYears(2))
        [IO.File]::WriteAllBytes($pfx, $cert.Export([System.Security.Cryptography.X509Certificates.X509ContentType]::Pfx, $password))
        & $signtool sign /fd SHA256 /f $pfx /p $password $output
        if ($LASTEXITCODE -ne 0) { throw "SignTool failed: $LASTEXITCODE" }
        [IO.File]::WriteAllBytes($certPath, $cert.Export([System.Security.Cryptography.X509Certificates.X509ContentType]::Cert))
        Write-Host "Public signing certificate thumbprint: $($cert.Thumbprint)"
    } finally {
        Remove-Item $pfx -Force -ErrorAction SilentlyContinue
        if ($cert) { $cert.Dispose() }
        $rsa.Dispose()
    }
}
Copy-Item (Join-Path $PSScriptRoot 'Install-SiriusXM.ps1') $bundle -Force
Copy-Item (Join-Path $PSScriptRoot 'Install-SiriusXM.cmd') $bundle -Force
Write-Host "Created $output and local-trust installation bundle"
