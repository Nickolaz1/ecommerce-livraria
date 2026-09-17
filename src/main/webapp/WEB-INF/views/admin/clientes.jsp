<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Consulta de Clientes — Livraria Raízes</title>
<meta name="description" content="Consulte e edite cadastros de clientes, endereços e cartões." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap">
  <h1 class="page-title">Consulta de Clientes</h1>
  <p class="page-sub">Pesquise clientes, veja o histórico de compras e edite os dados cadastrais.</p>
  <div id="admin-nav"></div>

  <section class="card card-sm">
    <div class="row gap-3 wrapflex">
      <input class="field" style="flex:1;min-width:16rem" type="text" placeholder="Buscar por nome, e-mail ou CPF" />
      <select class="field" style="width:auto"><option>Todos os rankings</option><option>Ouro</option><option>Prata</option><option>Bronze</option></select>
      <button class="btn btn-leaf" style="padding:.625rem 1.5rem;font-size:.875rem">Buscar</button>
    </div>
  </section>

  <section class="table-wrap section">
    <table>
      <thead>
        <tr><th>Cliente</th><th>E-mail</th><th>CPF</th><th>Ranking</th><th>Pedidos</th><th>Total gasto</th><th>Ações</th></tr>
      </thead>
      <tbody>
        <c:forEach var="cliente" items="${clientes}">
          <tr>
            <td class="serif">${cliente.nome}</td>
            <td class="muted">${cliente.email}</td>
            <td class="muted">${cliente.cpf}</td>
            <td><span class="status-badge status-aberto"><c:choose><c:when test="${cliente.ranking == 0}">Novo</c:when><c:otherwise>Ouro</c:otherwise></c:choose></span></td>
            <td>0</td>
            <td>R$ 0,00</td>
            <td>
              <div class="row gap-2">
                <button class="btn">Ver histórico</button>
                <button class="btn">Editar cadastro</button>
                <form action="${pageContext.request.contextPath}/cliente/excluir" method="POST" style="display:inline;">
                    <input type="hidden" name="id" value="${cliente.id}" />
                    <button class="btn btn-leaf" type="submit">Inativar</button>
                </form>
              </div>
            </td>
          </tr>
        </c:forEach>
      </tbody>
    </table>
  </section>

  <section class="card section">
    <h2 class="serif" style="font-size:1.25rem">Cadastro selecionado — Nickolas Souza</h2>
    <div class="grid grid-3 mt-6" style="gap:1.5rem">
      <div>
        <p class="lbl" style="text-transform:uppercase;letter-spacing:.12em">Dados pessoais</p>
        <p class="small mt-2">Nickolas Souza</p>
        <p class="small muted">Masculino · 12/04/1999</p>
        <p class="small muted">(41) 99999-0000</p>
      </div>
      <div>
        <p class="lbl" style="text-transform:uppercase;letter-spacing:.12em">Endereços</p>
        <p class="small mt-2">Entrega — Rua das Araucárias, 210</p>
        <p class="small muted">Cobrança — Av. Sete de Setembro, 1400</p>
      </div>
      <div>
        <p class="lbl" style="text-transform:uppercase;letter-spacing:.12em">Cartões</p>
        <p class="small mt-2">Visa ···· 4021 (preferencial)</p>
        <p class="small muted">Master ···· 7788</p>
      </div>
    </div>
  </section>
</main>

<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
