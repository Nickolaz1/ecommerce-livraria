<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Gestão de Trocas — Livraria Raízes</title>
<meta name="description" content="Aceite ou negue trocas, confirme o recebimento do item e gere cupons." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap">
  <h1 class="page-title">Gestão de Trocas</h1>
  <p class="page-sub">Acompanhe cada solicitação da abertura até a geração do cupom de troca.</p>
  <div id="admin-nav"></div>

  <section class="card">
    <div class="between wrapflex start">
      <div>
        <p class="serif" style="font-size:1.125rem">A Dança das Estações</p>
        <p class="xsmall muted">Troca #TR-1051 · Pedido #92834 · Nickolas Souza</p>
        <p class="xsmall muted mt-2">Motivo: Produto com defeito</p>
      </div>
      <span class="status-badge status-aberto">Troca solicitada</span>
    </div>
    <ol class="steps">
      <li class="done"><span class="bar"></span><span class="txt">TROCA SOLICITADA</span></li>
      <li><span class="bar"></span><span class="txt">TROCA ACEITA / NEGADA</span></li>
      <li><span class="bar"></span><span class="txt">ITEM ENVIADO PELO CLIENTE</span></li>
      <li><span class="bar"></span><span class="txt">ITEM RECEBIDO</span></li>
      <li><span class="bar"></span><span class="txt">TROCA PROCESSADA (CUPOM GERADO)</span></li>
    </ol>
    <div class="row gap-2 mt-6 wrapflex"><button class="btn">Aceitar Troca</button><button class="btn">Negar Troca</button></div>
  </section>

  <section class="card section">
    <div class="between wrapflex start">
      <div>
        <p class="serif" style="font-size:1.125rem">O Guardião da Memória</p>
        <p class="xsmall muted">Troca #TR-1042 · Pedido #92829 · Marina Lopes</p>
        <p class="xsmall muted mt-2">Motivo: Item errado recebido</p>
      </div>
      <span class="status-badge status-troca">Troca aceita — aguardando envio</span>
    </div>
    <ol class="steps">
      <li class="done"><span class="bar"></span><span class="txt">TROCA SOLICITADA</span></li>
      <li class="done"><span class="bar"></span><span class="txt">TROCA ACEITA / NEGADA</span></li>
      <li><span class="bar"></span><span class="txt">ITEM ENVIADO PELO CLIENTE</span></li>
      <li><span class="bar"></span><span class="txt">ITEM RECEBIDO</span></li>
      <li><span class="bar"></span><span class="txt">TROCA PROCESSADA (CUPOM GERADO)</span></li>
    </ol>
    <div class="row gap-2 mt-6 wrapflex"><button class="btn">Confirmar Recebimento do Item</button></div>
  </section>

  <section class="card section">
    <div class="between wrapflex start">
      <div>
        <p class="serif" style="font-size:1.125rem">Crônicas da Cidade Cinza</p>
        <p class="xsmall muted">Troca #TR-1030 · Pedido #92790 · Júlia Ferrari</p>
        <p class="xsmall muted mt-2">Motivo: Arrependimento (até 7 dias)</p>
      </div>
      <span class="status-badge status-processamento">Item recebido</span>
    </div>
    <ol class="steps">
      <li class="done"><span class="bar"></span><span class="txt">TROCA SOLICITADA</span></li>
      <li class="done"><span class="bar"></span><span class="txt">TROCA ACEITA / NEGADA</span></li>
      <li class="done"><span class="bar"></span><span class="txt">ITEM ENVIADO PELO CLIENTE</span></li>
      <li class="done"><span class="bar"></span><span class="txt">ITEM RECEBIDO</span></li>
      <li><span class="bar"></span><span class="txt">TROCA PROCESSADA (CUPOM GERADO)</span></li>
    </ol>
    <div class="row gap-2 mt-6 wrapflex"><button class="btn">Gerar Cupom de Troca</button><button class="btn">Confirmar Reentrada no Estoque</button></div>
  </section>

  <section class="card section">
    <div class="between wrapflex start">
      <div>
        <p class="serif" style="font-size:1.125rem">Maré Baixa</p>
        <p class="xsmall muted">Troca #TR-0987 · Pedido #92710 · Caio Bertoldo</p>
        <p class="xsmall muted mt-2">Motivo: Produto com defeito</p>
      </div>
      <span class="status-badge status-entregue">Troca processada</span>
    </div>
    <ol class="steps">
      <li class="done"><span class="bar"></span><span class="txt">TROCA SOLICITADA</span></li>
      <li class="done"><span class="bar"></span><span class="txt">TROCA ACEITA / NEGADA</span></li>
      <li class="done"><span class="bar"></span><span class="txt">ITEM ENVIADO PELO CLIENTE</span></li>
      <li class="done"><span class="bar"></span><span class="txt">ITEM RECEBIDO</span></li>
      <li class="done"><span class="bar"></span><span class="txt">TROCA PROCESSADA (CUPOM GERADO)</span></li>
    </ol>
    <div class="row gap-2 mt-6 wrapflex"><button class="btn">Ver Cupom CUP-0987 (R$ 52,00)</button></div>
  </section>
</main>

<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
