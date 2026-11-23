# IA Generativa & Pipeline de Ajuste Fino QLoRA — Livraria Raízes (RNF0044)

Este diretório documenta e operacionaliza o **treinamento / ajuste fino real (QLoRA)** do chatbot de recomendação da **Livraria Raízes**, em atendimento integral ao requisito **RNF0044** do DRS (`regras.txt`) e aos critérios de avaliação (`proxima-etapa.txt`).

---

## 1. Justificativa da Escolha da IA Generativa (Critérios 3b e 3c)

Na etapa inicial de concepção (`img-tecnologias.png`), o grupo havia previsto a utilização da *Gemini API*. Entretanto, ao implementar o requisito **RNF0044 — Item 3** e o **Critério 3(c)** (*"O modelo deve passar por treinamento ou ajuste fino com dados de vendas e feedback dos usuários. Não basta enviar esses dados como contexto das perguntas"*), verificamos que o **Google AI Studio descontinuou o fine-tuning gratuito (`tunedModels`)**, migrando o ajuste fino supervisionado do Gemini exclusivamente para o *Google Cloud Vertex AI* (ambiente corporativo/pago).

Diante disso, adotamos uma arquitetura de **LLM Open-Source com Ajuste Fino Real via QLoRA + Serving Local via Ollama no Docker**:

- **Modelo Base:** `Qwen2.5-1.5B-Instruct` (quantização `Q4_K_M`, ~1 GB em disco, ~1,8 GB RAM) — excelente fluência em Português-BR, suporte nativo a *system prompt* (`ChatML`) e baixa latência mesmo em notebooks sem GPU dedicada. *(O mesmo notebook também suporta `Qwen2.5-3B-Instruct` alterando 1 variável.)*
- **Técnica de Ajuste Fino:** **QLoRA** (*Quantized Low-Rank Adaptation*, `r=16`, `lora_alpha=32`) via `Unsloth + TRL (SFTTrainer)` em GPU T4 gratuita do Google Colab.
- **Execução Local no Docker:** Serviço `ollama` embutido diretamente no `docker-compose.yml` (`livraria_ollama` na porta `11434`), consumido pelo backend Java 17 via `HttpClient` REST (`POST /api/chat`).
- **Principais benefícios:**
  1. **Ajuste fino real dos pesos (LoRA merge -> GGUF)** com dados de vendas e feedback dos usuários;
  2. **Custo zero** de treinamento e inferência;
  3. **Privacidade dos dados** (dados de clientes/vendas permanecem no ambiente local);
  4. **Portabilidade total para a apresentação presencial:** basta levar a pasta do projeto com o arquivo `ai-training/models/livraria-raizes.gguf` para qualquer notebook com Docker e executar `docker compose up -d`.

---

## 2. Estratégia de Obtenção de Preferências do Cliente (Critério 3e)

Como o DRS não especifica a forma de captura das preferências, adotamos uma **estratégia híbrida** implementada em `PerfilLeitorService.java`:

1. **Preferências Explícitas (`preferencias_cliente` e `preferencias_cliente_categorias`):**
   - O cliente informa/edita diretamente em **Minha Conta** (`/cliente/conta`) suas **categorias favoritas**, **autores favoritos**, **temas de interesse** e **estilo/ritmo de leitura**.
   - Permite personalização imediata mesmo para clientes recém-cadastrados (*cold start*).
2. **Preferências Implícitas (Histórico de Compras + Feedback no Chat):**
   - Extraídas automaticamente dos pedidos efetivados (`APROVADA`, `EM_TRANSPORTE`, `ENTREGUE`), calculando as categorias e autores mais adquiridos e identificando os livros que o cliente **já comprou** (evitando recomendações repetidas).
   - Incorpora também os sinais de avaliação **👍 Útil / 👎 Não útil** registrados em `chat_feedback`.

---

## 3. Como Executar o Ajuste Fino (Fine-Tuning QLoRA) e Personalização Contínua

### Passo 1 — Exportar o Dataset Real do Sistema
1. Com o sistema rodando (`docker compose up -d`), acesse o painel administrativo:
   `http://localhost:8080/admin/ia`
2. Clique em **"Exportar Dataset de Treino (.jsonl)"** (`/admin/ia/exportar-dataset`).
3. O arquivo `dataset_treino_livraria.jsonl` é gerado dinamicamente a partir de:
   - **Vendas reais** (`pedidos` + `itens_pedido` + `preferencias_cliente`);
   - **Feedbacks positivos (`UTIL`)** reforçando boas recomendações;
   - **Feedbacks negativos (`NAO_UTIL`)** convertidos em exemplos corretivos;
   - **Catálogo completo** (busca, dúvidas sobre sinopses/páginas/preços e trilhas literárias).

### Passo 2 — Treinar o Modelo no Google Colab (Gratuito)
1. Abra [finetune_livraria_lora.ipynb](finetune_livraria_lora.ipynb) no **Google Colab** (`https://colab.research.google.com`).
2. Ative a GPU gratuita: `Ambiente de execução -> Alterar tipo de ambiente de execução -> GPU T4`.
3. Execute as células em ordem e faça upload do `dataset_treino_livraria.jsonl`.
4. Ao final (~5 a 10 minutos), baixe:
   - `livraria-raizes.gguf` (modelo final ajustado com pesos LoRA fundidos e quantizados `Q4_K_M`);
   - `training_report.json` (métricas de `loss_inicial` e `loss_final`);
   - `curva_loss_livraria.png` (gráfico de convergência do treino para a apresentação).

### Passo 3 — Publicar no Container Docker do Ollama
1. Salve o arquivo baixado em:
   `ai-training/models/livraria-raizes.gguf`
2. Execute o script PowerShell (com o Docker em execução):
   ```powershell
   .\ai-training\publicar_modelo_ollama.ps1
   ```
   *(Ou simplesmente reinicie o container `docker compose restart ollama`, pois o entrypoint detecta automaticamente `livraria-raizes.gguf` e executa `ollama create livraria-raizes -f /models/Modelfile`!)*
3. No painel `/admin/ia`, preencha o formulário **"Registrar Novo Ciclo de Ajuste Fino"** com a versão (ex.: `v1.1-qlora`) e o `loss_inicial`/`loss_final` do `training_report.json` — o sistema registrará o histórico em `ia_versoes_modelo` e marcará todos os feedbacks pendentes como **Incorporados** (`incorporado_treino = 1`).

---

## 4. Como Levar para Outro Notebook na Apresentação

1. Copie o repositório do projeto + o arquivo `ai-training/models/livraria-raizes.gguf` (via pen drive ou Google Drive) para o notebook da apresentação.
2. No outro notebook (que só precisa ter **Docker Desktop** instalado), execute na raiz do projeto:
   ```powershell
   docker compose up -d --build
   ```
3. O container `livraria_ollama` detectará automaticamente `/models/livraria-raizes.gguf` e carregará o modelo ajustado `livraria-raizes` sem nenhum passo manual extra!
4. Acesse `http://localhost:8080/cliente/conta` para alternar entre **#14 — Lucas Mendes** (Sci-Fi/Distopia/Tecnologia) e **#15 — Mariana Costa** (Fantasia/Romance/Suspense) e testar o chatbot em `http://localhost:8080/cliente/chatbot`.
