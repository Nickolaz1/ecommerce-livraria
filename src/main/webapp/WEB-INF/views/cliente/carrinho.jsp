<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Carrinho — Livraria Raízes</title>
<meta name="description" content="Revise os itens do carrinho, aplique cupons e siga para o pagamento." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap">
  <h1 class="page-title">Meu Carrinho</h1>
  <p class="page-sub">Revise seus livros antes de finalizar o pedido.</p>

  <div class="cart-grid">
    <div class="stack">
      <div class="cart-item">
        <img src="../img/book-danca-estacoes.jpg" alt="Capa do livro A Dança das Estações" loading="lazy" />
        <div style="flex:1;display:flex;flex-direction:column;justify-content:space-between">
          <div><h3 class="serif">A Dança das Estações</h3><p class="small muted">Helena P. Guimarães</p></div>
          <div class="between">
            <div class="qty"><button class="minus">−</button><span class="qty-val small" style="font-weight:500">1</span><button class="plus">+</button></div>
            <div class="row gap-4"><span class="small" style="font-weight:500">R$ 64,90</span><button class="btn" style="border:0">Remover</button></div>
          </div>
        </div>
      </div>
      <div class="cart-item">
        <img src="../img/book-arquitetura-silencio.jpg" alt="Capa do livro Arquitetura do Silêncio" loading="lazy" />
        <div style="flex:1;display:flex;flex-direction:column;justify-content:space-between">
          <div><h3 class="serif">Arquitetura do Silêncio</h3><p class="small muted">Marcus Vinícius</p></div>
          <div class="between">
            <div class="qty"><button class="minus">−</button><span class="qty-val small" style="font-weight:500">1</span><button class="plus">+</button></div>
            <div class="row gap-4"><span class="small" style="font-weight:500">R$ 82,00</span><button class="btn" style="border:0">Remover</button></div>
          </div>
        </div>
      </div>
      <div class="cart-item">
        <img src="../img/book-mare-baixa.jpg" alt="Capa do livro Maré Baixa" loading="lazy" />
        <div style="flex:1;display:flex;flex-direction:column;justify-content:space-between">
          <div><h3 class="serif">Maré Baixa</h3><p class="small muted">Tomás H. Akiyama</p></div>
          <div class="between">
            <div class="qty"><button class="minus">−</button><span class="qty-val small" style="font-weight:500">2</span><button class="plus">+</button></div>
            <div class="row gap-4"><span class="small" style="font-weight:500">R$ 52,00</span><button class="btn" style="border:0">Remover</button></div>
          </div>
        </div>
      </div>

      <div class="dashed-box">
        <p class="small" style="font-weight:500;margin-bottom:.75rem">Cupom de troca ou promocional</p>
        <div class="row gap-2">
          <input class="field field-card" type="text" placeholder="CÓDIGO DO CUPOM" />
          <button class="btn btn-dark" style="padding:.5rem 1.5rem">Aplicar</button>
        </div>
        <p class="small muted" style="margin-top:.75rem">Você também pode <a class="link-leaf" href="${pageContext.request.contextPath}/cliente/cupons">escolher um cupom disponível</a> na sua lista.</p>
      </div>
    </div>

    <aside class="summary">
      <h4>Resumo do Pedido</h4>
      <div class="line"><span class="muted">Subtotal (4 itens)</span><span>R$ 250,90</span></div>
      <div class="line"><span class="muted">Frete</span><span>R$ 19,90</span></div>
      <div class="line leaf"><span>Desconto (BEMVINDO10)</span><span>- R$ 25,09</span></div>
      <div class="total"><span>Total</span><span>R$ 245,71</span></div>
      <a class="btn btn-clay btn-lg" style="margin-top:2rem" href="${pageContext.request.contextPath}/cliente/checkout">Ir para o Pagamento</a>
      <a class="small muted" style="display:block;text-align:center;margin-top:.75rem" href="${pageContext.request.contextPath}/cliente/catalogo">Continuar comprando</a>
    </aside>
  </div>
</main>

<div id="chat-fab"></div>
<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
