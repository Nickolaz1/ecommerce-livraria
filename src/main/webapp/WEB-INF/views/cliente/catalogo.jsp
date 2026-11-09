<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Catálogo — Livraria Raízes</title>
<meta name="description" content="Explore o catálogo de livros da Livraria Raízes: romances, poesia, clássicos e crônicas." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css?v=2" />
</head>
<body>
<div id="site-header"></div>

<main>
  <section class="wrap" style="padding-bottom:3rem">
    <h1 class="hero-title">Curadoria dedicada para mentes inquietas e corações literários.</h1>
  </section>

  <section class="wrap">
    <div class="section-head">
      <h3 class="serif" style="font-size:1.125rem">Destaques da Semana</h3>
      <span class="small muted">Catálogo de Livros Disponíveis</span>
    </div>

    <div class="books">
      <c:forEach var="livro" items="${livros}">
        <article class="book">
          <div class="cover">
            <img src="${pageContext.request.contextPath}/img/books/${livro.id}.jpg" 
                 onerror="this.src='${pageContext.request.contextPath}/img/book-placeholder.jpg'" 
                 alt="Capa do livro ${livro.titulo}" loading="lazy" />
          </div>
          <p class="cat">${livro.categorias[0].nome}</p>
          <h4>${livro.titulo}</h4>
          <p class="small muted">${livro.autor.nome}</p>
          <p class="xsmall muted" style="margin-top:0.25rem;">
            Estoque disponível: <strong class="estoque-val" data-livro-id="${livro.id}" style="color:var(--leaf);">${livro.quantidadeEmEstoque} un.</strong>
          </p>
          <form action="${pageContext.request.contextPath}/cliente/carrinho/adicionar" method="POST" class="between" style="margin-top:.5rem">
            <input type="hidden" name="livroId" value="${livro.id}">
            <div class="row gap-2" style="align-items: center">
                <span class="small">R$ <fmt:formatNumber value="${livro.precoVenda}" pattern="#,##0.00" /></span>
                <input type="number" name="quantidade" value="1" min="1" max="${livro.quantidadeEmEstoque}" class="field" style="width: 4rem; height: 2rem; padding: 0.25rem; text-align: center; border-radius: 4px;" />
            </div>
            <button type="submit" class="add-link" style="border:none; background:none; cursor:pointer;">Adicionar</button>
          </form>
        </article>
      </c:forEach>
    </div>
  </section>
</main>

<div id="chat-fab"></div>
<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js?v=5"></script>
</body>
</html>