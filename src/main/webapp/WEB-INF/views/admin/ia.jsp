<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>IA & Treinamento (RNF0044) — Painel Administrativo</title>
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css?v=3" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap">
  <div class="between wrapflex" style="align-items:flex-end;">
    <div>
      <h1 class="page-title">IA Generativa & Treinamento Contínuo</h1>
      <p class="page-sub">Gestão do modelo ajustado (QLoRA + Ollama), monitoramento de feedbacks e exportação do dataset para retreinamento (RNF0044).</p>
    </div>
    <div class="row gap-3">
      <a id="btnExportarDataset" href="${pageContext.request.contextPath}/admin/ia/exportar-dataset" class="btn btn-leaf">Exportar Dataset de Treino (.jsonl)</a>
    </div>
  </div>

  <div id="admin-nav"></div>

  <c:if test="${param.sucesso == 'versao_registrada'}">
    <div style="background:#d1fae5; color:#065f46; padding:12px 16px; border-radius:8px; margin-bottom:1.5rem; font-size:0.875rem;">
      Nova versão do modelo registrada com sucesso! Os feedbacks pendentes foram marcados como incorporados ao treinamento.
    </div>
  </c:if>
  <c:if test="${not empty param.erro}">
    <div style="background:#fee2e2; color:#991b1b; padding:12px 16px; border-radius:8px; margin-bottom:1.5rem; font-size:0.875rem;">
      Erro: <c:out value="${param.erro}" />
    </div>
  </c:if>

  <!-- KPIs -->
  <section class="grid grid-4">
    <div class="kpi">
      <p class="lbl">Status do Modelo (Ollama)</p>
      <div class="mt-4">
        <span id="statusOllamaAdmin" class="status-badge ${statusOllama.online && statusOllama.modeloDisponivel ? 'badge-online' : 'badge-offline'}" style="font-size:0.75rem; padding:0.25rem 0.65rem;">
          ${statusOllama.online && statusOllama.modeloDisponivel ? 'ONLINE · PRONTO' : (statusOllama.online ? 'ONLINE · CARREGANDO' : 'OFFLINE')}
        </span>
      </div>
      <p class="small muted mt-2">Modelo: <strong>${statusOllama.modeloConfigurado}</strong></p>
      <p class="xsmall muted">Endpoint: ${statusOllama.baseUrl}</p>
    </div>

    <div class="kpi">
      <p class="lbl">Dataset Pronto (JSONL)</p>
      <p id="kpiTotalExemplos" class="val">${datasetStats.totalExemplos}</p>
      <p class="small muted mt-2">Vendas: ${datasetStats.exemplosVendas} · Feedbacks: ${datasetStats.exemplosFeedbackUtil + datasetStats.exemplosFeedbackCorretivo} · Catálogo: ${datasetStats.exemplosCatalogo}</p>
    </div>

    <div class="kpi">
      <p class="lbl">Vendas Efetivadas</p>
      <p id="kpiVendasUsadas" class="val">${datasetStats.totalVendasEfetivadas}</p>
      <p class="small muted mt-2">Pedidos APROVADA / EM_TRANSPORTE / ENTREGUE usados na personalização</p>
    </div>

    <div class="kpi">
      <p class="lbl">Feedbacks dos Usuários</p>
      <p id="kpiFeedbacksTotal" class="val">${datasetStats.totalFeedbacks}</p>
      <p class="small muted mt-2">
        👍 ${totalUtil} úteis · 👎 ${totalNaoUtil} não úteis ·
        <strong id="kpiFeedbacksPendentes" style="color:var(--clay);">${datasetStats.feedbacksPendentes} pendente(s) de treino</strong>
      </p>
    </div>
  </section>

  <!-- Pipeline de Ajuste Fino Contínuo -->
  <section class="card section mt-8">
    <div class="between wrapflex">
      <div>
        <h2 class="serif" style="font-size:1.25rem">Pipeline de Ajuste Fino Contínuo (QLoRA -> GGUF -> Ollama)</h2>
        <p class="small muted mt-2">Como novos dados de vendas e feedbacks registrados no chat passam a ser incorporados ao modelo de IA (RNF0044, item 3):</p>
      </div>
      <a href="${pageContext.request.contextPath}/admin/ia/exportar-dataset" class="btn btn-dark">Baixar dataset_treino_livraria.jsonl</a>
    </div>

    <div class="grid grid-4 mt-6">
      <div class="panel">
        <p class="xsmall muted" style="text-transform:uppercase; font-weight:700;">Etapa 1 · Coleta</p>
        <p class="small mt-2">Novas vendas efetivadas, preferências de clientes e avaliações <strong>Útil / Não útil</strong> são salvas no MySQL com flag <code>incorporado_treino = 0</code>.</p>
      </div>
      <div class="panel">
        <p class="xsmall muted" style="text-transform:uppercase; font-weight:700;">Etapa 2 · Exportação JSONL</p>
        <p class="small mt-2">O <code>DatasetTreinamentoService</code> converte vendas, feedbacks positivos (reforço), feedbacks negativos (exemplos corretivos) e catálogo em formato ChatML JSONL.</p>
      </div>
      <div class="panel">
        <p class="xsmall muted" style="text-transform:uppercase; font-weight:700;">Etapa 3 · Fine-Tuning QLoRA</p>
        <p class="small mt-2">O notebook <code>ai-training/finetune_livraria_lora.ipynb</code> (Google Colab T4 gratuito) treina adaptadores LoRA sobre <strong>Qwen2.5-1.5B-Instruct</strong> e exporta o arquivo <code>livraria-raizes.gguf</code>.</p>
      </div>
      <div class="panel">
        <p class="xsmall muted" style="text-transform:uppercase; font-weight:700;">Etapa 4 · Publicação Docker</p>
        <p class="small mt-2">Basta colocar o novo <code>livraria-raizes.gguf</code> em <code>ai-training/models/</code> e executar <code>publicar_modelo_ollama.ps1</code> (ou reiniciar o container Ollama) e registrar a nova versão abaixo.</p>
      </div>
    </div>

    <details class="mt-6">
      <summary class="small link-leaf">Visualizar prévia do dataset JSONL gerado em tempo real (primeiras 6 amostras)</summary>
      <pre style="margin-top:.75rem; background:var(--muted); border:1px solid var(--border); border-radius:8px; padding:1rem; font-size:0.72rem; overflow-x:auto; white-space:pre-wrap;"><c:out value="${datasetPreview}" /></pre>
    </details>
  </section>

  <!-- Tabela de Feedbacks Registrados -->
  <section class="section mt-8">
    <div class="between wrapflex">
      <div>
        <h2 class="serif" style="font-size:1.25rem">Feedbacks Registrados no Chatbot</h2>
        <p class="small muted mt-2">Avaliações realizadas pelos clientes em cada resposta do chatbot (mais recentes primeiro).</p>
      </div>
    </div>

    <div class="table-wrap">
      <table id="tabelaFeedbacks">
        <thead>
          <tr>
            <th>#</th>
            <th>Cliente</th>
            <th>Pergunta do Cliente</th>
            <th>Avaliação</th>
            <th>Comentário</th>
            <th>Status Treino</th>
            <th>Data</th>
          </tr>
        </thead>
        <tbody>
          <c:forEach var="fb" items="${feedbacks}">
            <tr>
              <td>#${fb.id}</td>
              <td><strong><c:out value="${fb.clienteNome}" /></strong></td>
              <td style="max-width:260px;"><c:out value="${fb.perguntaUsuario}" /></td>
              <td>
                <span class="status-badge ${fb.avaliacao == 'UTIL' ? 'status-entregue' : 'status-cancelado'}">
                  ${fb.avaliacao == 'UTIL' ? '👍 Útil' : '👎 Não útil'}
                </span>
              </td>
              <td class="small muted"><c:out value="${not empty fb.comentario ? fb.comentario : '—'}" /></td>
              <td>
                <span class="status-badge ${fb.incorporadoTreino ? 'status-aberto' : 'status-troca'}">
                  ${fb.incorporadoTreino ? 'Incorporado' : 'Pendente de Treino'}
                </span>
              </td>
              <td class="small muted"><fmt:formatDate value="${fb.dataAvaliacao}" pattern="dd/MM/yyyy HH:mm" /></td>
            </tr>
          </c:forEach>
        </tbody>
      </table>
    </div>
  </section>

  <!-- Histórico de Versões do Modelo e Registro de Retreinamento -->
  <section class="grid grid-2 section mt-8" style="gap:1.5rem; align-items:start;">
    <div class="card">
      <h2 class="serif" style="font-size:1.25rem">Histórico de Versões Treinadas</h2>
      <p class="small muted mt-2">Rastreabilidade dos ciclos de ajuste fino executados (dados utilizados e evolução de loss).</p>
      <div class="table-wrap mt-4">
        <table id="tabelaVersoes" style="min-width:100%;">
          <thead>
            <tr>
              <th>Versão</th>
              <th>Dados</th>
              <th>Loss</th>
              <th>Status</th>
            </tr>
          </thead>
          <tbody>
            <c:forEach var="v" items="${versoes}">
              <tr>
                <td>
                  <strong><c:out value="${v.versao}" /></strong><br/>
                  <span class="xsmall muted"><c:out value="${v.modeloBase}" /></span>
                </td>
                <td class="small">
                  ${v.totalExemplosTreino} ex.<br/>
                  <span class="xsmall muted">${v.qtdVendasUsadas} vendas · ${v.qtdFeedbacksUsados} feedbacks</span>
                </td>
                <td class="small">
                  <c:if test="${v.lossInicial != null && v.lossFinal != null}">
                    ${v.lossInicial} → <strong>${v.lossFinal}</strong>
                  </c:if>
                </td>
                <td>
                  <span class="status-badge ${v.ativo ? 'status-entregue' : 'status-aberto'}">
                    ${v.ativo ? 'Ativo' : 'Anterior'}
                  </span>
                </td>
              </tr>
            </c:forEach>
          </tbody>
        </table>
      </div>
    </div>

    <div class="card">
      <h2 class="serif" style="font-size:1.25rem">Registrar Novo Ciclo de Ajuste Fino</h2>
      <p class="small muted mt-2">Após executar o notebook Colab com o novo dataset e atualizar o arquivo <code>.gguf</code> no Ollama, registre a nova versão aqui para marcar os feedbacks pendentes como incorporados.</p>

      <form id="formRegistrarVersao" action="${pageContext.request.contextPath}/admin/ia/registrar-versao" method="post" class="mt-4 stack">
        <div class="grid grid-2">
          <div>
            <label class="lbl">Versão do Modelo</label>
            <input class="field field-card" type="text" name="versao" placeholder="Ex.: v1.1-qlora" required />
          </div>
          <div>
            <label class="lbl">Nome no Ollama</label>
            <input class="field field-card" type="text" name="nome_modelo_ollama" value="${statusOllama.modeloConfigurado}" required />
          </div>
        </div>

        <div>
          <label class="lbl">Modelo Base & Técnica</label>
          <input class="field field-card" type="text" name="modelo_base" value="Qwen2.5-1.5B-Instruct (QLoRA 4-bit)" required />
        </div>

        <div class="grid grid-2">
          <div>
            <label class="lbl">Loss Inicial</label>
            <input class="field field-card" type="text" name="loss_inicial" placeholder="Ex.: 2.1800" />
          </div>
          <div>
            <label class="lbl">Loss Final</label>
            <input class="field field-card" type="text" name="loss_final" placeholder="Ex.: 0.5420" />
          </div>
        </div>

        <div>
          <label class="lbl">Observações do Ciclo</label>
          <textarea class="field field-card" name="observacoes" rows="3" placeholder="Ex.: Retreinamento incorporando novos pedidos e feedbacks coletados na apresentação."></textarea>
        </div>

        <label class="row gap-2 small" style="cursor:pointer;">
          <input type="checkbox" name="marcar_incorporados" checked style="accent-color:var(--leaf);" />
          Marcar todos os feedbacks pendentes (${datasetStats.feedbacksPendentes}) como incorporados ao treinamento
        </label>

        <div class="row" style="justify-content:flex-end;">
          <button type="submit" class="btn btn-leaf">Registrar Nova Versão</button>
        </div>
      </form>
    </div>
  </section>
</main>

<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js?v=6"></script>
</body>
</html>
