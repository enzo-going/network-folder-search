function Get-PastaCatalogoLocal {
    if (-not $env:LOCALAPPDATA) { throw 'LOCALAPPDATA nao esta definido.' }
    $pasta = Join-Path $env:LOCALAPPDATA 'NetworkFolderSearch'

    if (Test-Path -LiteralPath $pasta) {
        $item = Get-Item -LiteralPath $pasta -Force -ErrorAction Stop
        if (-not $item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw 'A pasta local do catalogo deve ser um diretorio sem redirecionamento.'
        }
    } else {
        New-Item -ItemType Directory -Path $pasta -ErrorAction Stop | Out-Null
    }

    $usuario = [Security.Principal.WindowsIdentity]::GetCurrent().User
    $sistema = New-Object Security.Principal.SecurityIdentifier('S-1-5-18')
    $acl = New-Object Security.AccessControl.DirectorySecurity
    $acl.SetAccessRuleProtection($true, $false)
    foreach ($sid in @($usuario, $sistema)) {
        $regra = New-Object Security.AccessControl.FileSystemAccessRule(
            $sid, 'FullControl', 'ContainerInherit,ObjectInherit', 'None', 'Allow')
        $acl.AddAccessRule($regra)
    }
    if ($PSVersionTable.PSEdition -eq 'Desktop') {
        [IO.Directory]::SetAccessControl($pasta, $acl)
    } else {
        [IO.FileSystemAclExtensions]::SetAccessControl([IO.DirectoryInfo]::new($pasta), $acl)
    }
    return $pasta
}

function Get-CaminhoCatalogoLocal([string]$Pasta, [string]$Nome) {
    if ($Nome -notmatch '^[a-zA-Z0-9_-][a-zA-Z0-9_.-]*\.csv$') {
        throw 'indexFile deve ser um nome .csv sem pastas ou caminho de rede.'
    }
    return (Join-Path $Pasta $Nome)
}
