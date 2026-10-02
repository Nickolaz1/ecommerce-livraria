<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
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
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css?v=2" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap">
  <h1 class="page-title">Meu Carrinho</h1>
  <p class="page-sub">Revise seus livros antes de finalizar o pedido.</p>

  <c:if test="${not empty sessionScope.erro_carrinho}">
    <div style="background:#ffcccc; color:#cc0000; padding:1rem; border-radius:4px; margin-bottom:1rem;">
       ${sessionScope.erro_carrinho}
       <c:remove var="erro_carrinho" scope="session"/>
    </div>
  </c:if>

  <div class="cart-grid">
    <div class="stack">
      <c:choose>
        <c:when test="${empty sessionScope.carrinho.itens}">
            <div style="padding: 2rem; text-align: center; border: 1px dashed #ccc; border-radius: 8px;">
                <p class="muted">Nenhum item adicionado ao carrinho</p>
                <a href="${pageContext.request.contextPath}/cliente/catalogo" class="btn btn-dark" style="margin-top: 1rem; display: inline-block;">Ver Catálogo</a>
            </div>
        </c:when>
        <c:otherwise>
          <c:forEach var="item" items="${sessionScope.carrinho.itens}">
            <div class="cart-item">
              <img src="${pageContext.request.contextPath}/img/books/${item.livro.id}.jpg" 
                   onerror="this.src='${pageContext.request.contextPath}/img/book-placeholder.jpg'" 
                   alt="Capa do livro ${item.livro.titulo}" loading="lazy" />
              <div style="flex:1;display:flex;flex-direction:column;justify-content:space-between">
                <div>
                  <h3 class="serif">${item.livro.titulo}</h3>
                  <p class="small muted">${item.livro.autor.nome}</p>
                </div>
                <div class="between">
                  <form action="${pageContext.request.contextPath}/cliente/carrinho/atualizar" method="POST" style="margin:0;">
                    <input type="hidden" name="livroId" value="${item.livro.id}">
                    <input type="number" name="quantidade" value="${item.quantidade}" min="1" max="${item.livro.quantidadeEmEstoque}" class="field" style="width: 4rem; height: 2rem; padding: 0.25rem; text-align: center; border-radius: 4px;" onchange="this.form.submit()" />
                  </form>
                  <form action="${pageContext.request.contextPath}/cliente/carrinho/remover" method="POST" class="row gap-4">
                    <input type="hidden" name="livroId" value="${item.livro.id}">
                    <span class="small item-subtotal-val" style="font-weight:500">R$ <fmt:formatNumber value="${item.subtotal}" pattern="#,##0.00" /></span>
                    <button type="submit" class="btn" style="border:0; background:none; color:#a00; cursor:pointer;">Remover</button>
                  </form>
                </div>
              </div>
            </div>
          </c:forEach>
        </c:otherwise>
      </c:choose>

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
      <c:choose>
          <c:when test="${empty sessionScope.carrinho.itens}">
              <div class="line"><span class="muted">Subtotal (0 itens)</span><span>R$ 0,00</span></div>
              <div class="line"><span class="muted">Frete</span><span>R$ 0,00</span></div>
              <div class="total"><span>Total</span><span>R$ 0,00</span></div>
              <button class="btn btn-clay btn-lg" style="margin-top:2rem; opacity: 0.5; cursor: not-allowed;" disabled>Ir para o Pagamento</button>
          </c:when>
          <c:otherwise>
              <div class="line"><span class="muted">Subtotal</span><span class="cart-total-val">R$ <fmt:formatNumber value="${sessionScope.carrinho.total}" pattern="#,##0.00" /></span></div>
              <div class="line"><span class="muted">Frete</span><span>A calcular</span></div>
              <div class="total"><span>Total</span><span class="cart-total-val">R$ <fmt:formatNumber value="${sessionScope.carrinho.total}" pattern="#,##0.00" /></span></div>
              <a class="btn btn-clay btn-lg" style="margin-top:2rem" href="${pageContext.request.contextPath}/cliente/checkout">Ir para o Pagamento</a>
          </c:otherwise>
      </c:choose>
      <a class="small muted" style="display:block;text-align:center;margin-top:.75rem" href="${pageContext.request.contextPath}/cliente/catalogo">Continuar comprando</a>
    </aside>
  </div>
</main>

<div id="chat-fab"></div>
<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js?v=5"></script>
</body>
</html>