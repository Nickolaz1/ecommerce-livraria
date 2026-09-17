<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Painel Administrativo — Livraria Raízes</title>
<meta name="description" content="Visão geral de vendas, trocas e estoque da livraria." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap">
  <h1 class="page-title">Painel Administrativo</h1>
  <p class="page-sub">Acompanhe o desempenho da livraria e gerencie pedidos, clientes e trocas.</p>
  <div id="admin-nav"></div>

  <section class="grid grid-4">
    <div class="kpi"><p class="lbl">Vendas no mês</p><p class="val">145</p><p class="xsmall muted mt-2">+24,8% vs. mês anterior</p></div>
    <div class="kpi"><p class="lbl">Faturamento</p><p class="val">R$ 8.942,50</p><p class="xsmall muted mt-2">Ticket médio R$ 61,67</p></div>
    <div class="kpi"><p class="lbl">Trocas em aberto</p><p class="val">7</p><p class="xsmall muted mt-2">3 aguardando envio</p></div>
    <div class="kpi"><p class="lbl">Cupons ativos</p><p class="val">12</p><p class="xsmall muted mt-2">R$ 640,00 em promocionais</p></div>
  </section>

  <section class="section" id="sales-chart"></section>

  <section class="section grid grid-2">
    <div class="card">
      <h2 class="serif" style="font-size:1.25rem">Últimos pedidos</h2>
      <div class="stack mt-6">
        <div class="panel between">
          <div><p class="small" style="font-weight:500">#92834</p><p class="xsmall muted">Nickolas Souza</p></div>
          <span class="small muted">R$ 145,80</span>
          <span class="status-badge status-transito">Em trânsito</span>
        </div>
        <div class="panel between">
          <div><p class="small" style="font-weight:500">#92829</p><p class="xsmall muted">Marina Lopes</p></div>
          <span class="small muted">R$ 58,90</span>
          <span class="status-badge status-entregue">Entregue</span>
        </div>
        <div class="panel between">
          <div><p class="small" style="font-weight:500">#92815</p><p class="xsmall muted">Caio Bertoldo</p></div>
          <span class="small muted">R$ 101,90</span>
          <span class="status-badge status-processamento">Em processamento</span>
        </div>
      </div>
    </div>

    <div class="card">
      <h2 class="serif" style="font-size:1.25rem">Estoque em destaque</h2>
      <div class="stack mt-6">
        <div class="panel between"><span class="serif">A Dança das Estações</span><span class="small muted">34 un.</span></div>
        <div class="panel between"><span class="serif">Arquitetura do Silêncio</span><span class="small muted">12 un.</span></div>
        <div class="panel between"><span class="serif">Maré Baixa</span><span class="small muted">6 un. — repor</span></div>
        <div class="panel between"><span class="serif">Cartas ao Entardecer</span><span class="small muted">21 un.</span></div>
      </div>
    </div>
  </section>
</main>

<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
