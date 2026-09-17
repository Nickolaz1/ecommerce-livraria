<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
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
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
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
      <span class="small muted">Mostrando 24 de 482 livros</span>
    </div>

    <div class="books">
      <article class="book">
        <div class="cover"><img src="../img/book-danca-estacoes.jpg" alt="Capa do livro A Dança das Estações" loading="lazy" /></div>
        <p class="cat">Romance</p>
        <h4>A Dança das Estações</h4>
        <p class="small muted">Helena P. Guimarães</p>
        <div class="between" style="margin-top:.5rem"><span class="small">R$ 64,90</span><a class="add-link" href="${pageContext.request.contextPath}/cliente/carrinho">Adicionar</a></div>
      </article>
      <article class="book">
        <div class="cover"><img src="../img/book-arquitetura-silencio.jpg" alt="Capa do livro Arquitetura do Silêncio" loading="lazy" /></div>
        <p class="cat">Arquitetura</p>
        <h4>Arquitetura do Silêncio</h4>
        <p class="small muted">Marcus Vinícius</p>
        <div class="between" style="margin-top:.5rem"><span class="small">R$ 82,00</span><a class="add-link" href="${pageContext.request.contextPath}/cliente/carrinho">Adicionar</a></div>
      </article>
      <article class="book">
        <div class="cover"><img src="../img/book-guardiao-memoria.jpg" alt="Capa do livro O Guardião da Memória" loading="lazy" /></div>
        <p class="cat">Clássicos</p>
        <h4>O Guardião da Memória</h4>
        <p class="small muted">Ana Luiza Santos</p>
        <div class="between" style="margin-top:.5rem"><span class="small">R$ 58,90</span><a class="add-link" href="${pageContext.request.contextPath}/cliente/carrinho">Adicionar</a></div>
      </article>
      <article class="book">
        <div class="cover"><img src="../img/book-cidade-cinza.jpg" alt="Capa do livro Crônicas da Cidade Cinza" loading="lazy" /></div>
        <p class="cat">Crônicas</p>
        <h4>Crônicas da Cidade Cinza</h4>
        <p class="small muted">Rafael Mendonça</p>
        <div class="between" style="margin-top:.5rem"><span class="small">R$ 45,00</span><a class="add-link" href="${pageContext.request.contextPath}/cliente/carrinho">Adicionar</a></div>
      </article>
      <article class="book">
        <div class="cover"><img src="../img/book-mare-baixa.jpg" alt="Capa do livro Maré Baixa" loading="lazy" /></div>
        <p class="cat">Poesia</p>
        <h4>Maré Baixa</h4>
        <p class="small muted">Tomás H. Akiyama</p>
        <div class="between" style="margin-top:.5rem"><span class="small">R$ 52,00</span><a class="add-link" href="${pageContext.request.contextPath}/cliente/carrinho">Adicionar</a></div>
      </article>
      <article class="book">
        <div class="cover"><img src="../img/book-cartas-entardecer.jpg" alt="Capa do livro Cartas ao Entardecer" loading="lazy" /></div>
        <p class="cat">Poesia</p>
        <h4>Cartas ao Entardecer</h4>
        <p class="small muted">Dalton P. Choma</p>
        <div class="between" style="margin-top:.5rem"><span class="small">R$ 49,90</span><a class="add-link" href="${pageContext.request.contextPath}/cliente/carrinho">Adicionar</a></div>
      </article>
    </div>
  </section>
</main>

<div id="chat-fab"></div>
<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
