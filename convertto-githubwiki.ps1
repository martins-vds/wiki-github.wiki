$wikiPath = "."

# Convert all markdown files in the current directory to GitHub wiki format
function ReadPages ([string]$path) {
    $orderFile = Join-Path $path ".order"
    if (Test-Path $orderFile) {
        return @(Get-Content $orderFile)
    }

    return @()
}

function MigratePage ([string] $page) {
    $content = Get-Content $page

    $content = $content | ForEach-Object {
        $line = $_
        $line = MigrateImage $line

        $line
    }

    return $content
}

function MigrateImage ([string] $line) {
    return $line -replace "!\[([^\]]*)\]\(([^\)]*)\)", "![$($matches[1])](./$($matches[2]))"
}

function TraverseDirectory ([string] $path) {
    $pages = ReadPages $path

    for ($i = 0; $i -lt $pages.Count; $i++) {
        $page = $pages[$i]

        $pagePath = Join-Path $wikiPath "$page.md"
        $pageContent = Get-Content $pagePath
        $pageContent = MigratePage $pageContent
    }
}

TraverseDirectory $wikiPath