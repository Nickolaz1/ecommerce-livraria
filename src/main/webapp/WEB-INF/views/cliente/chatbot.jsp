<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Recomendador de Leitura — Livraria Raízes</title>
<meta name="description" content="Converse com nosso chatbot e receba recomendações de livros personalizadas." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap-sm">
  <div style="text-align:center;margin-bottom:2rem">
    <h1 class="serif" style="font-size:1.875rem">Recomendador de Leitura</h1>
    <p class="small muted mt-2">Conte o que você gosta e eu encontro o livro certo para você.</p>
  </div>

  <div class="chat-box">
    <div class="msg">
      <div class="av">R</div>
      <div class="bubble">Olá, Ricardo! Sou o recomendador da Livraria Raízes. Que tipo de história você procura hoje?</div>
    </div>
    <div class="msg me">
      <div class="bubble">Quero algo leve, com poesia, para ler no fim do dia.</div>
    </div>
    <div class="msg">
      <div class="av">R</div>
      <div class="bubble">
        Ótima escolha! Com base no seu histórico, estas três obras combinam com o seu momento:
        <div class="grid grid-3 mt-4" style="gap:.75rem">
          <div>
            <img src="../img/book-mare-baixa.jpg" alt="Capa do livro Maré Baixa" loading="lazy" style="border-radius:.375rem;border:1px solid var(--border)" />
            <p class="small mt-2" style="font-weight:500">Maré Baixa</p><p class="xsmall muted">R$ 52,00</p>
          </div>
          <div>
            <img src="../img/book-cartas-entardecer.jpg" alt="Capa do livro Cartas ao Entardecer" loading="lazy" style="border-radius:.375rem;border:1px solid var(--border)" />
            <p class="small mt-2" style="font-weight:500">Cartas ao Entardecer</p><p class="xsmall muted">R$ 49,90</p>
          </div>
          <div>
            <img src="../img/book-danca-estacoes.jpg" alt="Capa do livro A Dança das Estações" loading="lazy" style="border-radius:.375rem;border:1px solid var(--border)" />
            <p class="small mt-2" style="font-weight:500">A Dança das Estações</p><p class="xsmall muted">R$ 64,90</p>
          </div>
        </div>
      </div>
    </div>
  </div>

  <div class="chat-input">
    <input type="text" placeholder="Escreva sua mensagem..." />
    <button class="btn btn-leaf chat-send">Enviar</button>
  </div>
</main>

<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
