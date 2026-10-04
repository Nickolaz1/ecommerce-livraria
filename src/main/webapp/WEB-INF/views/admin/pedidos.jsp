<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Gestão de Pedidos — Livraria Raízes</title>
<meta name="description" content="Consulte pedidos, altere status e acompanhe entregas da livraria." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap">
  <h1 class="page-title">Gestão de Pedidos</h1>
  <p class="page-sub">Consulte todos os pedidos e altere o status de cada etapa da venda.</p>
  <div id="admin-nav"></div>

  <section class="card card-sm">
    <div class="row gap-3 wrapflex">
      <input class="field" style="flex:1;min-width:16rem" type="text" placeholder="Buscar por número do pedido ou cliente" />
      <select class="field" style="width:auto">
        <option>Todos os status</option>
        <option>EM ABERTO</option>
        <option>EM PROCESSAMENTO</option>
        <option>APROVADO PAGAMENTO</option>
        <option>REPROVADO PAGAMENTO</option>
        <option>EM TRANSPORTE</option>
        <option>ENTREGUE</option>
      </select>
      <button class="btn btn-leaf" style="padding:.625rem 1.5rem;font-size:.875rem">Filtrar</button>
    </div>
  </section>

  <section class="table-wrap">
    <table>
      <thead>
        <tr><th>Pedido</th><th>Cliente</th><th>Data</th><th>Itens</th><th>Total</th><th>Status</th><th>Alterar status</th></tr>
      </thead>
      <tbody>
        <c:forEach var="pedido" items="${pedidos}">
          <tr>
            <td style="font-weight:500">#${pedido.id}</td>
            <td>${pedido.cliente.nome}</td>
            <td class="muted"><fmt:formatDate value="${pedido.dataPedido}" pattern="dd/MM/yyyy" /></td>
            <td class="muted">${pedido.itens.size()}</td>
            <td>R$ <fmt:formatNumber value="${pedido.total}" pattern="#,##0.00" /></td>
            <td>
              <c:choose>
                <c:when test="${pedido.status == 'EM_ABERTO'}"><span class="status-badge status-aberto">Em aberto</span></c:when>
                <c:when test="${pedido.status == 'EM_PROCESSAMENTO'}"><span class="status-badge status-processamento">Em processamento</span></c:when>
                <c:when test="${pedido.status == 'APROVADO_PAGAMENTO'}"><span class="status-badge status-pagamento">Aprovado pagamento</span></c:when>
                <c:when test="${pedido.status == 'REPROVADO_PAGAMENTO'}"><span class="status-badge status-cancelado">Reprovado pagamento</span></c:when>
                <c:when test="${pedido.status == 'EM_TRANSPORTE'}"><span class="status-badge status-transito">Em transporte</span></c:when>
                <c:when test="${pedido.status == 'ENTREGUE'}"><span class="status-badge status-entregue">Entregue</span></c:when>
                <c:otherwise><span class="status-badge">${pedido.status}</span></c:otherwise>
              </c:choose>
            </td>
            <td>
              <select class="field" style="width:auto;padding:.4rem .75rem;font-size:.75rem">
                <option value="EM_ABERTO" ${pedido.status == 'EM_ABERTO' ? 'selected' : ''}>EM ABERTO</option>
                <option value="EM_PROCESSAMENTO" ${pedido.status == 'EM_PROCESSAMENTO' ? 'selected' : ''}>EM PROCESSAMENTO</option>
                <option value="APROVADO_PAGAMENTO" ${pedido.status == 'APROVADO_PAGAMENTO' ? 'selected' : ''}>APROVADO PAGAMENTO</option>
                <option value="REPROVADO_PAGAMENTO" ${pedido.status == 'REPROVADO_PAGAMENTO' ? 'selected' : ''}>REPROVADO PAGAMENTO</option>
                <option value="EM_TRANSPORTE" ${pedido.status == 'EM_TRANSPORTE' ? 'selected' : ''}>EM TRANSPORTE</option>
                <option value="ENTREGUE" ${pedido.status == 'ENTREGUE' ? 'selected' : ''}>ENTREGUE</option>
              </select>
            </td>
          </tr>
        </c:forEach>
      </tbody>
    </table>
  </section>
</main>

<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
