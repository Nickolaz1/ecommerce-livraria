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
    <div style="background:#fee2e2; color:#991b1b; border:1px solid #fecaca; padding:1rem 1.25rem; border-radius:0.75rem; margin-top:2rem; margin-bottom:1.5rem;">
       ${sessionScope.erro_carrinho}
       <c:remove var="erro_carrinho" scope="session"/>
    </div>
  </c:if>

  <c:if test="${not empty sessionScope.carrinho.itensExpirados}">
    <div id="alertaExpiracaoBloqueio" class="card card-sm" style="background:#fffbeb; color:#92400e; border:1px solid #fde68a; padding:1.5rem; border-radius:0.75rem; margin-top:2rem; margin-bottom:1.5rem;">
       <h4 class="serif" style="margin:0 0 0.5rem 0; font-size:1.05rem; font-weight:600; color:#78350f;">Atenção: Itens removidos por expiração da reserva</h4>
       <p class="small" style="margin:0; line-height:1.5; color:#92400e;">
          Os livros abaixo foram removidos do seu carrinho ativo porque o tempo de reserva temporária expirou. 
          A finalização da compra foi pausada. Para prosseguir com o pedido, readicione os itens desejados ao carrinho.
       </p>
       
       <div style="margin-top:1.25rem; display:flex; flex-direction:column; gap:0.75rem;">
         <c:forEach var="exp" items="${sessionScope.carrinho.itensExpirados}">
           <div class="between wrapflex" style="background:var(--card); padding:0.85rem 1.25rem; border-radius:var(--radius); border:1px solid var(--border); color:var(--foreground);">
             <div>
               <strong class="serif">${exp.livro.titulo}</strong>
               <span class="small muted" style="margin-left:0.5rem">(${exp.quantidade}x — R$ <fmt:formatNumber value="${exp.subtotal}" pattern="#,##0.00"/>)</span>
             </div>
             <form action="${pageContext.request.contextPath}/cliente/carrinho/readicionar" method="POST" style="margin:0;">
               <input type="hidden" name="livroId" value="${exp.livro.id}">
               <button type="submit" class="btn btn-leaf" style="padding:0.45rem 1rem; font-size:0.8rem;">+ Readicionar ao Carrinho</button>
             </form>
           </div>
         </c:forEach>
       </div>
    </div>
  </c:if>

  <c:if test="${not empty sessionScope.carrinho.itens}">
    <div class="card card-sm between wrapflex" style="margin-top:2rem; margin-bottom:1.5rem; padding:1.25rem 1.5rem; background:var(--card); border:1px solid var(--border);">
      <div class="row gap-3">
        <span style="display:inline-grid; place-items:center; width:2.25rem; height:2.25rem; border-radius:999px; background:var(--secondary); color:var(--leaf); font-size:1rem;">🔒</span>
        <div>
          <p class="small" style="font-weight:600; color:var(--foreground);">Reserva temporária de estoque ativa</p>
          <p class="xsmall muted" style="margin-top:0.15rem;">Seus exemplares estão reservados enquanto você conclui o pedido.</p>
        </div>
      </div>
      <a href="${pageContext.request.contextPath}/cliente/carrinho/expirar" id="btnSimularExpiracao" class="btn" style="padding:0.5rem 1rem; font-size:0.75rem; background:var(--secondary); border-color:var(--border); color:var(--foreground);">
        Simular expiração do bloqueio
      </a>
    </div>
  </c:if>

  <div class="cart-grid" style="margin-top:2rem;">
    <div class="stack">
      <c:choose>
        <c:when test="${empty sessionScope.carrinho.itens}">
            <div style="padding: 2.5rem; text-align: center; border: 1px dashed var(--border); border-radius: 0.75rem; background: var(--card);">
                <p class="muted">Nenhum item ativo no carrinho.</p>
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

    </div>

    <aside class="summary">
      <h4>Resumo do Pedido</h4>
      <c:choose>
          <c:when test="${empty sessionScope.carrinho.itens}">
              <div class="line"><span class="muted">Subtotal (0 itens)</span><span>R$ 0,00</span></div>
              <div class="line"><span class="muted">Frete</span><span>R$ 0,00</span></div>
              <div class="total"><span>Total</span><span>R$ 0,00</span></div>
              <button class="btn btn-clay btn-lg" id="btnPagamentoDesabilitado" style="margin-top:2rem; opacity: 0.5; cursor: not-allowed;" disabled>Ir para o Pagamento</button>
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
<script src="${pageContext.request.contextPath}/js/app.js?v=6"></script>
</body>
</html>
