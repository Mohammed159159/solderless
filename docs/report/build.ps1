param(
    [switch]$Clean
)

$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    if ($Clean) {
        Remove-Item -ErrorAction SilentlyContinue *.aux, *.bbl, *.blg, *.log, *.lof, *.lot, *.out, *.toc, *.fls, *.fdb_latexmk, *.synctex.gz
        Write-Output "Cleaned LaTeX auxiliary files."
        return
    }

    $miktexBin = Join-Path $env:LOCALAPPDATA "Programs\MiKTeX\miktex\bin\x64"
    if ((Test-Path $miktexBin) -and ($env:PATH -notlike "*$miktexBin*")) {
        $env:PATH = "$miktexBin;$env:PATH"
    }

    $pdflatex = Get-Command pdflatex -ErrorAction SilentlyContinue
    $bibtex   = Get-Command bibtex -ErrorAction SilentlyContinue
    if (-not $pdflatex -or -not $bibtex) {
        Write-Error "pdflatex and bibtex are required on PATH (MiKTeX / TeX Live), or upload docs/report + outputs/figures + cad/renders to Overleaf."
    }

    pdflatex -interaction=nonstopmode -halt-on-error main.tex
    bibtex main
    pdflatex -interaction=nonstopmode -halt-on-error main.tex
    pdflatex -interaction=nonstopmode -halt-on-error main.tex
    pdflatex -interaction=nonstopmode -halt-on-error main.tex
    Write-Output "Built docs/report/main.pdf successfully."
}
finally {
    Pop-Location
}
