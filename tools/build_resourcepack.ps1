param(
    [string]$RepositoryRoot = (Split-Path -Parent $PSScriptRoot)
)

# Produit DEUX archives distinctes, jamais une seule combinée.
#
# 1. Le pack SERVEUR, minimal : langues du Lys Noir, police, objets du mod. C'est lui que
#    `server.properties` impose à tous les joueurs. Il doit rester petit et ne rien écraser
#    des packs personnels, car un pack serveur s'applique en priorité maximale par-dessus eux.
# 2. Le pack MATCHA, optionnel : les assets de Matcha Flavoured 1.03, que chaque joueur
#    installe et positionne lui-même dans son empilement s'il le souhaite.
#
# Décision de Waru du 2026-08-10 : ne pas imposer Matcha à tout le monde.

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath $RepositoryRoot).Path
$packRoot = Join-Path $root 'lystoria-resourcepack\pack'
$matchaPackRoot = Join-Path $root 'lystoria-resourcepack\matcha-pack'
$matchaRoot = Join-Path $root 'lystoria-datapack\vendor\matcha-flavoured-1.03'
$matchaUpstream = Join-Path $matchaRoot 'upstream'
$matchaAssets = Join-Path $matchaUpstream 'assets'
$matchaCredits = Join-Path $matchaUpstream 'CREDITS.txt'
$matchaMetadata = Join-Path $matchaRoot 'UPSTREAM-METADATA.md'
$buildRoot = Join-Path $root 'lystoria-resourcepack\build'

$serverArchive = Join-Path $buildRoot 'lystoria-resourcepack-serveur.zip'
$matchaArchive = Join-Path $buildRoot 'lystoria-resourcepack-matcha-1.03.zip'

foreach ($required in @(
    (Join-Path $packRoot 'pack.mcmeta'),
    (Join-Path $matchaPackRoot 'pack.mcmeta'),
    (Join-Path $matchaPackRoot 'LICENSE.txt'),
    $matchaAssets,
    $matchaCredits,
    $matchaMetadata
)) {
    if (-not (Test-Path -LiteralPath $required)) {
        throw "Source requise introuvable : $required"
    }
}

if ((Get-Content -LiteralPath $matchaMetadata -Raw) -notmatch 'CC-BY-NC-SA-4\.0') {
    throw 'La licence CC-BY-NC-SA-4.0 de Matcha manque dans les métadonnées amont.'
}

New-Item -ItemType Directory -Force -Path $buildRoot | Out-Null

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

# Horodatage ZIP fixe : sans cela, chaque exécution inscrit l'heure courante et le SHA
# change à contenu identique, ce qui rend `resource-pack-sha1` invérifiable.
$fixedTimestamp = [DateTimeOffset]::new(2000, 1, 1, 0, 0, 0, [TimeSpan]::Zero)

function Write-Pack {
    param(
        [string]$Archive,
        [System.Collections.Generic.Dictionary[string, string]]$Entries
    )

    if (Test-Path -LiteralPath $Archive) { Remove-Item -LiteralPath $Archive }
    $zip = [System.IO.Compression.ZipFile]::Open(
        $Archive,
        [System.IO.Compression.ZipArchiveMode]::Create
    )
    try {
        $Entries.GetEnumerator() |
            Sort-Object Key |
            ForEach-Object {
                $entry = $zip.CreateEntry($_.Key, [System.IO.Compression.CompressionLevel]::Optimal)
                $entry.LastWriteTime = $fixedTimestamp
                $reader = [System.IO.File]::OpenRead($_.Value)
                $writer = $entry.Open()
                try { $reader.CopyTo($writer) } finally { $writer.Dispose(); $reader.Dispose() }
            }
    } finally {
        $zip.Dispose()
    }
}

# --- pack serveur ---------------------------------------------------------------------
$serverEntries = [System.Collections.Generic.Dictionary[string, string]]::new(
    [StringComparer]::Ordinal
)
$serverFiles = @(Get-ChildItem -LiteralPath $packRoot -Recurse -File)
foreach ($file in $serverFiles) {
    $relative = [System.IO.Path]::GetRelativePath($packRoot, $file.FullName).Replace('\', '/')
    $serverEntries[$relative] = $file.FullName
}
Write-Pack -Archive $serverArchive -Entries $serverEntries

# --- pack Matcha optionnel ------------------------------------------------------------
$matchaEntries = [System.Collections.Generic.Dictionary[string, string]]::new(
    [StringComparer]::Ordinal
)
$matchaFiles = @(Get-ChildItem -LiteralPath $matchaAssets -Recurse -File)
foreach ($file in $matchaFiles) {
    $relative = [System.IO.Path]::GetRelativePath($matchaAssets, $file.FullName).Replace('\', '/')
    $matchaEntries["assets/$relative"] = $file.FullName
}
$matchaEntries['MATCHA-CREDITS.txt'] = $matchaCredits
foreach ($file in @(Get-ChildItem -LiteralPath $matchaPackRoot -Recurse -File)) {
    $relative = [System.IO.Path]::GetRelativePath($matchaPackRoot, $file.FullName).Replace('\', '/')
    $matchaEntries[$relative] = $file.FullName
}
Write-Pack -Archive $matchaArchive -Entries $matchaEntries

# --- rapport --------------------------------------------------------------------------
foreach ($pair in @(
    @{ Nom = 'SERVEUR (imposé)'; Chemin = $serverArchive; Compte = $serverEntries.Count },
    @{ Nom = 'MATCHA (optionnel)'; Chemin = $matchaArchive; Compte = $matchaEntries.Count }
)) {
    $item = Get-Item -LiteralPath $pair.Chemin
    Write-Host ""
    Write-Host "Pack $($pair.Nom)"
    Write-Host "  fichier  : $($item.Name)"
    Write-Host "  entrées  : $($pair.Compte)"
    Write-Host "  taille   : $($item.Length) octets"
    Write-Host "  SHA-1    : $((Get-FileHash -LiteralPath $pair.Chemin -Algorithm SHA1).Hash)"
    Write-Host "  SHA-256  : $((Get-FileHash -LiteralPath $pair.Chemin -Algorithm SHA256).Hash)"
}
Write-Host ""
Write-Host 'Rappel : server.properties attend le SHA-1 dans resource-pack-sha1, pas le SHA-256.'
