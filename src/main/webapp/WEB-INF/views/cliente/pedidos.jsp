<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Meus Pedidos — Livraria Raízes</title>
<meta name="description" content="Consulte seus pedidos, confirme recebimento, cancele ou solicite troca." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap">
  <h1 class="page-title">Meus Pedidos</h1>
  <p class="page-sub">Consulte, acompanhe, confirme recebimento, cancele ou solicite troca dos seus pedidos.</p>

  <div class="mt-12 stack">
    <div class="card card-sm">
      <div class="between wrapflex start">
        <div>
          <div class="row gap-3"><h3 class="serif" style="font-size:1.125rem">Pedido #92834</h3><span class="status-badge status-transito">Em trânsito</span></div>
          <p class="small muted mt-2">A Dança das Estações, Arquitetura do Silêncio</p>
          <p class="xsmall muted">Realizado em 02/09/2026</p>
        </div>
        <p class="serif" style="font-size:1.125rem">R$ 145,80</p>
      </div>
      <div class="row wrapflex gap-2" style="margin-top:1.25rem;border-top:1px solid var(--border);padding-top:1.25rem">
        <button class="btn">Rastrear</button>
        <button class="btn btn-leaf">Confirmar Recebimento</button>
        <button class="btn btn-danger">Cancelar Pedido</button>
      </div>
    </div>

    <div class="card card-sm">
      <div class="between wrapflex start">
        <div>
          <div class="row gap-3"><h3 class="serif" style="font-size:1.125rem">Pedido #92829</h3><span class="status-badge status-entregue">Entregue</span></div>
          <p class="small muted mt-2">O Guardião da Memória</p>
          <p class="xsmall muted">Realizado em 24/08/2026</p>
        </div>
        <p class="serif" style="font-size:1.125rem">R$ 58,90</p>
      </div>
      <div class="row wrapflex gap-2" style="margin-top:1.25rem;border-top:1px solid var(--border);padding-top:1.25rem">
        <button class="btn">Consultar Pedido</button>
        <a class="btn" href="${pageContext.request.contextPath}/cliente/trocas">Solicitar Troca de Item</a>
      </div>
    </div>

    <div class="card card-sm">
      <div class="between wrapflex start">
        <div>
          <div class="row gap-3"><h3 class="serif" style="font-size:1.125rem">Pedido #92815</h3><span class="status-badge status-processamento">Em processamento</span></div>
          <p class="small muted mt-2">Maré Baixa, Cartas ao Entardecer</p>
          <p class="xsmall muted">Realizado em 10/08/2026</p>
        </div>
        <p class="serif" style="font-size:1.125rem">R$ 101,90</p>
      </div>
      <div class="row wrapflex gap-2" style="margin-top:1.25rem;border-top:1px solid var(--border);padding-top:1.25rem">
        <button class="btn">Consultar Pedido</button>
        <button class="btn btn-danger">Cancelar Pedido</button>
      </div>
    </div>

    <div class="card card-sm">
      <div class="between wrapflex start">
        <div>
          <div class="row gap-3"><h3 class="serif" style="font-size:1.125rem">Pedido #92790</h3><span class="status-badge status-troca">Troca solicitada</span></div>
          <p class="small muted mt-2">Crônicas da Cidade Cinza</p>
          <p class="xsmall muted">Realizado em 28/07/2026</p>
        </div>
        <p class="serif" style="font-size:1.125rem">R$ 45,00</p>
      </div>
      <div class="row wrapflex gap-2" style="margin-top:1.25rem;border-top:1px solid var(--border);padding-top:1.25rem">
        <a class="btn" href="${pageContext.request.contextPath}/cliente/trocas">Acompanhar Troca</a>
        <a class="btn" href="${pageContext.request.contextPath}/cliente/trocas">Informar Despacho do Item</a>
      </div>
    </div>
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
