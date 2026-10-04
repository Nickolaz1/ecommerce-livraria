<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Meus Cupons — Livraria Raízes</title>
<meta name="description" content="Consulte seus cupons promocionais e cupons de troca disponíveis." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap-md">
  <h1 class="page-title">Meus Cupons</h1>
  <p class="page-sub">Cupons promocionais e cupons gerados a partir de trocas aprovadas.</p>

  <div class="grid grid-2 mt-12" style="gap:1.5rem">
        <c:forEach var="cupom" items="${cupons}">
      <div class="coupon ${cupom.usado ? 'used' : ''}">
        <div class="between start">
          <div><p class="code">${cupom.codigo}</p><p class="xsmall muted" style="text-transform:uppercase;letter-spacing:.15em;margin-top:.25rem">${cupom.tipo}</p></div>
          <span class="status-badge ${cupom.usado ? 'status-cancelado' : 'status-entregue'}">${cupom.usado ? 'Utilizado' : 'Disponível'}</span>
        </div>
        <p class="serif" style="font-size:1.5rem;margin-top:1.5rem">
          <c:choose>
            <c:when test="${cupom.tipoDesconto == 'PORCENTAGEM'}">
              <fmt:formatNumber value="${cupom.valor}" pattern="#,##0" />% de desconto
            </c:when>
            <c:otherwise>
              R$ <fmt:formatNumber value="${cupom.valor}" pattern="#,##0.00" />
            </c:otherwise>
          </c:choose>
        </p>
        <div class="between" style="margin-top:1rem;border-top:1px solid var(--border);padding-top:1rem">
          <c:choose>
            <c:when test="${cupom.usado}">
              <span class="small muted">Utilizado</span>
            </c:when>
            <c:otherwise>
              <span class="small muted">Válido até <fmt:formatDate value="${cupom.validade}" pattern="dd/MM/yyyy" /></span>
              <a class="small link-leaf" href="${pageContext.request.contextPath}/cliente/carrinho">Usar no carrinho</a>
            </c:otherwise>
          </c:choose>
        </div>
      </div>
    </c:forEach>
  </div>
</main>

<div id="chat-fab"></div>
<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>


