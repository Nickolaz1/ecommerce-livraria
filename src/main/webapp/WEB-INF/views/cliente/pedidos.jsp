<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Meus Pedidos — Livraria Raízes</title>
<meta name="description" content="Consulte seus pedidos, acompanhe os status e solicite troca de itens entregues." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap">
  <h1 class="page-title">Meus Pedidos</h1>
  <p class="page-sub">Consulte, acompanhe os status de cada etapa da compra e solicite trocas de pedidos entregues.</p>

  <c:if test="${not empty notificacoes}">
    <div style="margin-top:1.5rem; display:flex; flex-direction:column; gap:0.5rem;">
      <c:forEach var="notif" items="${notificacoes}">
        <div style="background:#eff6ff; border:1px solid #bfdbfe; color:#1e40af; padding:0.85rem 1.25rem; border-radius:6px;">
          <strong>🔔 ${notif.titulo}:</strong> ${notif.mensagem}
          <span class="xsmall muted" style="display:block; margin-top:0.25rem;"><fmt:formatDate value="${notif.dataCriacao}" pattern="dd/MM/yyyy HH:mm"/></span>
        </div>
      </c:forEach>
    </div>
  </c:if>

  <div class="mt-12 stack">
    <c:if test="${empty pedidos}">
      <p class="muted">Você ainda não tem nenhum pedido.</p>
    </c:if>
    <c:forEach var="pedido" items="${pedidos}">
      <div class="card card-sm">
        <div class="between wrapflex start">
          <div>
            <div class="row gap-3">
              <h3 class="serif" style="font-size:1.125rem">Pedido #${pedido.id}</h3>
              <c:choose>
                <c:when test="${pedido.status == 'EM_PROCESSAMENTO'}"><span class="status-badge status-processamento">EM PROCESSAMENTO</span></c:when>
                <c:when test="${pedido.status == 'APROVADA'}"><span class="status-badge status-pagamento">APROVADA</span></c:when>
                <c:when test="${pedido.status == 'REPROVADA'}"><span class="status-badge status-cancelado">REPROVADA</span></c:when>
                <c:when test="${pedido.status == 'EM_TRANSPORTE' || pedido.status == 'EM_TRANSITO'}"><span class="status-badge status-transito">EM TRANSPORTE</span></c:when>
                <c:when test="${pedido.status == 'ENTREGUE'}"><span class="status-badge status-entregue">ENTREGUE</span></c:when>
                <c:when test="${pedido.status == 'EM_TROCA' || pedido.status == 'TROCA_SOLICITADA'}"><span class="status-badge status-troca">EM TROCA</span></c:when>
                <c:when test="${pedido.status == 'TROCA_AUTORIZADA'}"><span class="status-badge status-troca">TROCA AUTORIZADA</span></c:when>
                <c:when test="${pedido.status == 'TROCADO'}"><span class="status-badge status-entregue">TROCADO</span></c:when>
                <c:otherwise><span class="status-badge" style="background:var(--border);color:var(--text)">${pedido.status}</span></c:otherwise>
              </c:choose>
            </div>
            <p class="small muted mt-2">
              <c:forEach var="item" items="${pedido.itens}" varStatus="loop">
                ${item.livro.titulo} (${item.quantidade}x)${!loop.last ? ', ' : ''}
              </c:forEach>
            </p>
            <p class="xsmall muted">Realizado em <fmt:formatDate value="${pedido.dataPedido}" pattern="dd/MM/yyyy HH:mm"/></p>
          </div>
          <p class="serif" style="font-size:1.125rem">R$ <fmt:formatNumber value="${pedido.total}" pattern="#,##0.00"/></p>
        </div>
        <div class="row wrapflex gap-2" style="margin-top:1.25rem;border-top:1px solid var(--border);padding-top:1.25rem">
          <c:choose>
            <c:when test="${pedido.status == 'ENTREGUE'}">
              <a class="btn btn-leaf btn-solicitar-troca" href="${pageContext.request.contextPath}/cliente/trocas?pedidoId=${pedido.id}">Solicitar Troca de Item ou Compra</a>
            </c:when>
            <c:when test="${pedido.status == 'EM_TROCA' || pedido.status == 'TROCA_AUTORIZADA' || pedido.status == 'TROCADO' || pedido.status == 'TROCA_SOLICITADA'}">
              <a class="btn" href="${pageContext.request.contextPath}/cliente/trocas">Acompanhar Troca</a>
            </c:when>
            <c:otherwise>
              <span class="xsmall muted">Trocas disponíveis somente para pedidos entregues.</span>
            </c:otherwise>
          </c:choose>
        </div>
      </div>
    </c:forEach>
  </div>

  <p class="small muted" style="margin-top:2.5rem">
    Precisa de ajuda para escolher a próxima leitura?
    <a class="link-leaf" href="${pageContext.request.contextPath}/cliente/chatbot">Fale com nosso recomendador</a>.
  </p>
</main>

<div id="chat-fab"></div>
<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
