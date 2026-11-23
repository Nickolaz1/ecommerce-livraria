<#
.SYNOPSIS
    Publica ou atualiza o modelo GGUF ajustado (fine-tuned QLoRA) no container Docker do Ollama.
.EXAMPLE
    .\ai-training\publicar_modelo_ollama.ps1
    .\ai-training\publicar_modelo_ollama.ps1 -GgufPath "C:\Users\Downloads\livraria-raizes.gguf"
#>
param(
    [string]$GgufPath = "",
    [string]$ModelName = "livraria-raizes",
    [string]$ContainerName = "livraria_ollama"
)

$ErrorActionPreference = "Stop"
$ModelsDir = Join-Path $PSScriptRoot "models"
$TargetGguf = Join-Path $ModelsDir "livraria-raizes.gguf"

if ($GgufPath -ne "") {
    if (-not (Test-Path $GgufPath)) {
        Write-Error "Arquivo GGUF não encontrado em: $GgufPath"
    }
    Write-Host "Copiando $GgufPath -> $TargetGguf ..." -ForegroundColor Cyan
    Copy-Item -Path $GgufPath -Destination $TargetGguf -Force
}

if (-not (Test-Path $TargetGguf)) {
    Write-Error "Arquivo $TargetGguf não encontrado. Baixe o .gguf gerado pelo Google Colab e coloque-o em ai-training/models/livraria-raizes.gguf (ou informe -GgufPath)."
}

Write-Host "Registrando modelo ajustado '$ModelName' no container '$ContainerName'..." -ForegroundColor Green
docker exec $ContainerName ollama create $ModelName -f /models/Modelfile

Write-Host "`nModelos disponíveis no Ollama:" -ForegroundColor Cyan
docker exec $ContainerName ollama list

Write-Host "`nPronto! O modelo '$ModelName' já está ativo no chatbot da Livraria Raízes." -ForegroundColor Green
