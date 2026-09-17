<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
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
    <div class="coupon">
      <div class="between start">
        <div><p class="code">TROCA10</p><p class="xsmall muted" style="text-transform:uppercase;letter-spacing:.15em;margin-top:.25rem">Cupom de Troca</p></div>
        <span class="status-badge status-entregue">Disponível</span>
      </div>
      <p class="serif" style="font-size:1.5rem;margin-top:1.5rem">R$ 25,09</p>
      <div class="between" style="margin-top:1rem;border-top:1px solid var(--border);padding-top:1rem">
        <span class="small muted">Válido até 30/11/2026</span>
        <a class="small link-leaf" href="${pageContext.request.contextPath}/cliente/carrinho">Usar no carrinho</a>
      </div>
    </div>

    <div class="coupon">
      <div class="between start">
        <div><p class="code">BEMVINDO10</p><p class="xsmall muted" style="text-transform:uppercase;letter-spacing:.15em;margin-top:.25rem">Promocional</p></div>
        <span class="status-badge status-entregue">Disponível</span>
      </div>
      <p class="serif" style="font-size:1.5rem;margin-top:1.5rem">10% de desconto</p>
      <div class="between" style="margin-top:1rem;border-top:1px solid var(--border);padding-top:1rem">
        <span class="small muted">Válido até 31/12/2026</span>
        <a class="small link-leaf" href="${pageContext.request.contextPath}/cliente/carrinho">Usar no carrinho</a>
      </div>
    </div>

    <div class="coupon">
      <div class="between start">
        <div><p class="code">LEITORFIEL</p><p class="xsmall muted" style="text-transform:uppercase;letter-spacing:.15em;margin-top:.25rem">Promocional</p></div>
        <span class="status-badge status-entregue">Disponível</span>
      </div>
      <p class="serif" style="font-size:1.5rem;margin-top:1.5rem">R$ 15,00</p>
      <div class="between" style="margin-top:1rem;border-top:1px solid var(--border);padding-top:1rem">
        <span class="small muted">Válido até 15/10/2026</span>
        <a class="small link-leaf" href="${pageContext.request.contextPath}/cliente/carrinho">Usar no carrinho</a>
      </div>
    </div>

    <div class="coupon used">
      <div class="between start">
        <div><p class="code">TROCA03</p><p class="xsmall muted" style="text-transform:uppercase;letter-spacing:.15em;margin-top:.25rem">Cupom de Troca</p></div>
        <span class="status-badge status-cancelado">Utilizado</span>
      </div>
      <p class="serif" style="font-size:1.5rem;margin-top:1.5rem">R$ 45,00</p>
      <div class="between" style="margin-top:1rem;border-top:1px solid var(--border);padding-top:1rem">
        <span class="small muted">Utilizado em 28/07/2026</span>
      </div>
    </div>
  </div>
</main>

<div id="chat-fab"></div>
<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
