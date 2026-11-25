$ErrorActionPreference = 'Stop'

$docx = 'C:\fikri\project\apk\proposal\proposal-bab1-3.docx'
$pdf = 'C:\fikri\project\apk\proposal\proposal-bab1-3.pdf'

$word = New-Object -ComObject Word.Application
$word.Visible = $false
$word.DisplayAlerts = 0
try {
    $document = $word.Documents.Open($docx, $false, $false)
    $document.Repaginate()
    foreach ($toc in $document.TablesOfContents) {
        $toc.Update() | Out-Null
    }
    $document.Fields.Update() | Out-Null
    $document.Repaginate()
    $document.Save()
    $document.SaveAs2($pdf, 17)
    Write-Output "PAGES=$($document.ComputeStatistics(2))"
    $document.Close($false)
} finally {
    try {
        $word.Quit()
    } catch {
        Write-Output "WORD_QUIT_WARNING=$($_.Exception.Message)"
    }
}
Write-Output "PDF=$pdf"
