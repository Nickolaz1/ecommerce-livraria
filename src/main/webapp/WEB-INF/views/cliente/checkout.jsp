<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Finalizar Pedido — Livraria Raízes</title>
<meta name="description" content="Escolha o endereço de entrega, combine cartões e cupons e confirme seu pedido." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap">
  <h1 class="page-title">Finalizar Pedido</h1>
  <p class="page-sub">Endereço, pagamento combinado e cupons — tudo em um só lugar.</p>

  <div class="two-col">
    <div>
      <section>
        <p class="small" style="font-weight:500;margin-bottom:1rem">Endereço de Entrega</p>
        <label class="addr selected" style="justify-content:space-between">
          <span class="row start gap-3">
            <input type="radio" name="endereco" checked />
            <span>
              <span class="small" style="display:block;font-weight:500">Casa — Rua das Palmeiras, 123</span>
              <span class="xsmall muted">Vila Madalena, São Paulo/SP — 05435-000</span>
            </span>
          </span>
          <span class="status-badge status-entregue">Principal</span>
        </label>
        <label class="addr" style="margin-top:.75rem">
          <input type="radio" name="endereco" />
          <span>
            <span class="small" style="display:block;font-weight:500">Trabalho — Av. Paulista, 1000, conj. 42</span>
            <span class="xsmall muted">Bela Vista, São Paulo/SP — 01310-100</span>
          </span>
        </label>
        <button class="btn-dashed" style="margin-top:.75rem">+ Inserir Novo Endereço</button>
      </section>

      <section style="margin-top:2.5rem">
        <p class="small" style="font-weight:500;margin-bottom:1rem">Pagamento — Combine Cartões e Cupons</p>
        <div class="stack">
          <div class="pay-row">
            <div class="row gap-3">
              <div class="brandbox">VISA</div>
              <div><p class="small" style="font-weight:500">Final **** 4421</p><p class="xsmall muted">Expira em 12/28</p></div>
            </div>
            <div class="row gap-4"><span class="small muted">R$ 150,00</span><span style="width:1rem;height:1rem;border-radius:999px;background:var(--leaf)"></span></div>
          </div>
          <div class="pay-row">
            <div class="row gap-3">
              <div class="brandbox">ELO</div>
              <div><p class="small" style="font-weight:500">Final **** 8890</p><p class="xsmall muted">Expira em 06/27</p></div>
            </div>
            <div class="row gap-4"><span class="small muted">R$ 70,62</span><span style="width:1rem;height:1rem;border-radius:999px;background:var(--leaf)"></span></div>
          </div>
          <div class="pay-row">
            <div class="row gap-3">
              <div class="brandbox">VALE</div>
              <div><p class="small" style="font-weight:500">Cupom de Troca TROCA10</p><p class="xsmall muted">Saldo disponível: R$ 25,09</p></div>
            </div>
            <div class="row gap-4"><span class="small leaf">- R$ 25,09</span><span style="width:1rem;height:1rem;border-radius:999px;background:var(--leaf)"></span></div>
          </div>
          <button class="btn-dashed">+ Adicionar Novo Cartão</button>
        </div>
      </section>

      <section style="margin-top:2.5rem">
        <p class="small" style="font-weight:500;margin-bottom:1rem">Cupom Promocional</p>
        <div class="row gap-2">
          <input class="field field-card" type="text" placeholder="CÓDIGO DO CUPOM" />
          <button class="btn btn-dark" style="padding:.5rem 1.5rem">Aplicar</button>
        </div>
      </section>
    </div>

    <div class="summary">
      <h4>Resumo da Sacola</h4>
      <div class="line"><span class="muted">Arquitetura do Silêncio</span><span>R$ 82,00</span></div>
      <div class="line"><span class="muted">A Dança das Estações</span><span>R$ 64,90</span></div>
      <div class="line"><span class="muted">Maré Baixa (2x)</span><span>R$ 104,00</span></div>
      <div class="line" style="border-top:1px solid var(--border);padding-top:1rem"><span class="muted">Subtotal</span><span>R$ 250,90</span></div>
      <div class="line"><span class="muted">Frete</span><span>R$ 19,90</span></div>
      <div class="line leaf"><span>Cupom de troca (TROCA10)</span><span>- R$ 25,09</span></div>
      <div class="total"><span>Total</span><span>R$ 245,71</span></div>
      <div class="xsmall muted" style="margin-top:1rem">
        <p>• VISA **** 4421: R$ 150,00</p>
        <p>• ELO **** 8890: R$ 70,62</p>
        <p>• Cupom de troca: R$ 25,09</p>
      </div>
      <a class="btn btn-clay btn-lg" style="margin-top:2rem" href="${pageContext.request.contextPath}/cliente/pedidos">Confirmar Pagamento</a>
    </div>
  </div>
</main>

<div id="chat-fab"></div>
<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
