<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Minhas Trocas — Livraria Raízes</title>
<meta name="description" content="Solicite a troca de um item e informe o despacho do produto devolvido." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap-md">
  <h1 class="page-title">Trocas e Devoluções</h1>
  <p class="page-sub">Solicite a troca de um item e acompanhe cada etapa do processo.</p>

  <section class="card mt-12">
    <h2 class="serif" style="font-size:1.25rem">Solicitar Troca de um Item</h2>
    <div class="row start gap-6 mt-6 wrapflex">
      <img src="../img/book-cidade-cinza.jpg" alt="Capa do livro Crônicas da Cidade Cinza" loading="lazy"
           style="width:8rem;border-radius:var(--radius);border:1px solid var(--border);object-fit:cover" />
      <div style="flex:1;min-width:16rem">
        <p class="serif">Crônicas da Cidade Cinza</p>
        <p class="small muted">Pedido #92790 · Entregue em 01/08/2026</p>
        <div class="mt-4">
          <label class="lbl">Motivo da troca</label>
          <select class="field">
            <option>Produto com defeito</option>
            <option>Item errado recebido</option>
            <option>Arrependimento (até 7 dias)</option>
            <option>Outro motivo</option>
          </select>
        </div>
        <div class="mt-4">
          <label class="lbl">Descrição</label>
          <textarea class="field" rows="3" placeholder="Descreva o problema encontrado..."></textarea>
        </div>
        <button class="btn btn-clay mt-4" style="padding:.625rem 1.5rem;font-size:.875rem">Enviar Solicitação de Troca</button>
      </div>
    </div>
  </section>

  <section class="card section">
    <h2 class="serif" style="font-size:1.25rem">Acompanhar Trocas</h2>
    <div class="stack mt-6">
      <div class="panel">
        <div class="between wrapflex">
          <div>
            <p class="serif">O Guardião da Memória</p>
            <p class="xsmall muted">Troca #TR-1042 · Pedido #92829</p>
          </div>
          <span class="status-badge status-troca">Troca Aceita — Aguardando Envio</span>
        </div>
        <div style="margin-top:1rem;background:var(--muted);border-radius:var(--radius);padding:1rem">
          <p class="small" style="font-weight:500">Informar Despacho do Item</p>
          <div class="row gap-2 mt-2 wrapflex">
            <input class="field field-card" style="flex:1;min-width:14rem" type="text" placeholder="Código de rastreio da devolução" />
            <button class="btn btn-leaf">Confirmar Despacho</button>
          </div>
        </div>
      </div>

      <div class="panel between wrapflex" style="opacity:.7">
        <div>
          <p class="serif">Maré Baixa</p>
          <p class="xsmall muted">Troca #TR-0987 · Pedido #92710</p>
        </div>
        <span class="status-badge status-entregue">Troca Processada</span>
      </div>
    </div>
  </section>
</main>

<div id="chat-fab"></div>
<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
