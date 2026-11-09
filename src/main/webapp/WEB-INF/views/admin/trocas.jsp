<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Gestão de Trocas — Livraria Raízes</title>
<meta name="description" content="Consulte solicitações de troca por cliente e data, autorize trocas, confirme o recebimento e gere cupons." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap">
  <h1 class="page-title">Gestão de Trocas</h1>
  <p class="page-sub">Filtre solicitações por cliente, período ou status e acompanhe da autorização até a geração do cupom de troca e reentrada em estoque.</p>
  <div id="admin-nav"></div>

  <section class="card card-sm">
    <form action="${pageContext.request.contextPath}/admin/trocas" method="GET">
      <div class="row gap-3 wrapflex" style="align-items:flex-end;">
        <div>
          <label class="lbl">Cliente</label>
          <select name="clienteId" class="field" style="width:auto; min-width:13rem;">
            <option value="">Todos os clientes</option>
            <c:forEach var="cli" items="${clientes}">
              <option value="${cli.id}" ${param.clienteId == cli.id.toString() ? 'selected' : ''}>${cli.nome}</option>
            </c:forEach>
          </select>
        </div>
        <div>
          <label class="lbl">Data Início</label>
          <input type="date" name="dataInicio" class="field" value="${param.dataInicio}" style="width:auto;" />
        </div>
        <div>
          <label class="lbl">Data Fim</label>
          <input type="date" name="dataFim" class="field" value="${param.dataFim}" style="width:auto;" />
        </div>
        <div>
          <label class="lbl">Status da Troca</label>
          <select name="status" class="field" style="width:auto; min-width:12rem;">
            <option value="">Todos os status</option>
            <option value="EM_TROCA" ${param.status == 'EM_TROCA' ? 'selected' : ''}>EM TROCA</option>
            <option value="TROCA_AUTORIZADA" ${param.status == 'TROCA_AUTORIZADA' ? 'selected' : ''}>TROCA AUTORIZADA</option>
            <option value="TROCADO" ${param.status == 'TROCADO' ? 'selected' : ''}>TROCADO</option>
          </select>
        </div>
        <div class="row gap-2">
          <button type="submit" class="btn btn-leaf" style="padding:.625rem 1.5rem;font-size:.875rem">Filtrar</button>
          <a href="${pageContext.request.contextPath}/admin/trocas" class="btn" style="padding:.625rem 1.5rem;font-size:.875rem">Limpar</a>
        </div>
      </div>
    </form>
  </section>

  <c:if test="${empty trocas}">
    <div class="card" style="padding:2.5rem; text-align:center; margin-top:1.5rem;">
      <p class="muted">Nenhuma solicitação de troca encontrada para os filtros selecionados.</p>
    </div>
  </c:if>

  <c:forEach var="troca" items="${trocas}">
    <section class="card section" style="margin-top:1.5rem;">
      <div class="between wrapflex start">
        <div>
          <p class="serif" style="font-size:1.125rem">
            <c:forEach var="it" items="${troca.itens}" varStatus="loop">
              ${it.livro.titulo} (${it.quantidade}x)${!loop.last ? ', ' : ''}
            </c:forEach>
          </p>
          <p class="xsmall muted mt-2">
            Troca #TR-${troca.id} · Pedido #${troca.pedidoId} · Cliente: <strong>${troca.cliente.nome}</strong> · Solicitada em <fmt:formatDate value="${troca.dataSolicitacao}" pattern="dd/MM/yyyy HH:mm"/>
          </p>
          <p class="xsmall muted mt-2"><strong>Motivo:</strong> ${troca.motivo} <c:if test="${not empty troca.descricao}">— ${troca.descricao}</c:if></p>
          <p class="xsmall muted"><strong>Valor Total da Troca:</strong> R$ <fmt:formatNumber value="${troca.valorTotal}" pattern="#,##0.00"/></p>
        </div>

        <div>
          <c:choose>
            <c:when test="${troca.status == 'EM_TROCA'}">
              <span class="status-badge status-aberto">EM TROCA</span>
            </c:when>
            <c:when test="${troca.status == 'TROCA_AUTORIZADA'}">
              <span class="status-badge status-troca">TROCA AUTORIZADA</span>
            </c:when>
            <c:when test="${troca.status == 'TROCADO'}">
              <span class="status-badge status-entregue">TROCADO (CUPOM GERADO)</span>
            </c:when>
            <c:otherwise>
              <span class="status-badge">${troca.status}</span>
            </c:otherwise>
          </c:choose>
        </div>
      </div>

      <ol class="steps" style="margin-top:1.5rem;">
        <li class="${troca.status == 'EM_TROCA' || troca.status == 'TROCA_AUTORIZADA' || troca.status == 'TROCADO' ? 'done' : ''}">
          <span class="bar"></span><span class="txt">EM TROCA</span>
        </li>
        <li class="${troca.status == 'TROCA_AUTORIZADA' || troca.status == 'TROCADO' ? 'done' : ''}">
          <span class="bar"></span><span class="txt">TROCA AUTORIZADA</span>
        </li>
        <li class="${troca.status == 'TROCADO' ? 'done' : ''}">
          <span class="bar"></span><span class="txt">TROCADO (CUPOM & ESTOQUE)</span>
        </li>
      </ol>

      <div class="row gap-2 mt-6 wrapflex">
        <c:if test="${troca.status == 'EM_TROCA'}">
          <form action="${pageContext.request.contextPath}/admin/trocas/autorizar" method="POST" style="margin:0;">
            <input type="hidden" name="trocaId" value="${troca.id}">
            <button type="submit" class="btn btn-leaf btn-autorizar-troca">Autorizar Troca</button>
          </form>
        </c:if>

        <c:if test="${troca.status == 'TROCA_AUTORIZADA'}">
          <form action="${pageContext.request.contextPath}/admin/trocas/receber" method="POST" style="margin:0; display:flex; align-items:center; gap:1rem; flex-wrap:wrap;">
            <input type="hidden" name="trocaId" value="${troca.id}">
            <label class="small row gap-2" style="cursor:pointer;">
              <select name="retornarEstoque" class="field" style="width:auto; padding:0.35rem 0.75rem; font-size:0.8rem;">
                <option value="true" selected>Retornar itens ao estoque: Sim</option>
                <option value="false">Retornar itens ao estoque: Não (Avaria/Descarte)</option>
              </select>
            </label>
            <button type="submit" class="btn btn-leaf btn-confirmar-recebimento">Confirmar Recebimento dos Itens</button>
          </form>
        </c:if>

        <c:if test="${troca.status == 'TROCADO'}">
          <div style="background:#f0fdf4; border:1px solid #bbf7d0; color:#166534; padding:0.5rem 1rem; border-radius:6px; font-size:0.85rem;">
            ✓ Recebimento confirmado, itens reentrados em estoque e cupom gerado: <strong>${troca.cupomGerado != null ? troca.cupomGerado.codigo : ''}</strong>
          </div>
        </c:if>
      </div>
    </section>
  </c:forEach>
</main>

<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
