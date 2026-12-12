# Builds the blog the way GitHub Pages does (same Jekyll and plugins, in Docker) into _preview\blog\,
# so it can be served at http://localhost:4000/blog/ by the "blog" entry in Desktop\.claude\launch.json.
#   tools\preview.ps1            published posts only, like the live site
#   tools\preview.ps1 -Drafts    also the posts in _drafts\
param([switch]$Drafts)
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$out = Join-Path $repo '_preview'

docker image inspect blog-jekyll *> $null
if ($LASTEXITCODE -ne 0) { docker build -t blog-jekyll (Join-Path $repo 'tools'); if ($LASTEXITCODE) { exit 1 } }

$jekyllArgs = @('jekyll', 'build', '--source', '/src', '--destination', '/out/blog', '--baseurl', '/blog')
if ($Drafts) { $jekyllArgs += '--drafts' }

# docker cp rather than a bind mount: no WSL file-sharing for the build to read through.
$cid = (docker create blog-jekyll @jekyllArgs).Trim()
try {
    if (Test-Path $out) { Remove-Item -Recurse -Force $out }
    docker cp "$repo\." "${cid}:/src" | Out-Null
    docker start -a $cid
    if ($LASTEXITCODE) { throw "jekyll build failed" }
    New-Item -ItemType Directory -Force $out | Out-Null
    docker cp "${cid}:/out/." $out | Out-Null
    Write-Host "Built: $out\blog  ->  http://localhost:4000/blog/"
} finally {
    docker rm $cid | Out-Null
}
