<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Gestão de Pedidos — Livraria Raízes</title>
<meta name="description" content="Consulte pedidos, filtre por cliente ou status e acompanhe entregas da livraria." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap">
  <h1 class="page-title">Gestão de Pedidos</h1>
  <p class="page-sub">Consulte todos os pedidos por cliente ou status e execute o próximo passo do fluxo de cada venda.</p>
  <div id="admin-nav"></div>

  <section class="card card-sm">
    <form action="${pageContext.request.contextPath}/admin/pedidos" method="GET">
      <div class="row gap-3 wrapflex" style="align-items:flex-end;">
        <div>
          <label class="lbl">Cliente</label>
          <select name="clienteId" class="field" style="width:auto; min-width:14rem;">
            <option value="">Todos os clientes</option>
            <c:forEach var="cli" items="${clientes}">
              <option value="${cli.id}" ${param.clienteId == cli.id.toString() ? 'selected' : ''}>${cli.nome}</option>
            </c:forEach>
          </select>
        </div>
        <div>
          <label class="lbl">Status do Pedido</label>
          <select name="status" class="field" style="width:auto; min-width:13rem;">
            <option value="">Todos os status</option>
            <option value="EM_PROCESSAMENTO" ${param.status == 'EM_PROCESSAMENTO' ? 'selected' : ''}>EM PROCESSAMENTO</option>
            <option value="APROVADA" ${param.status == 'APROVADA' ? 'selected' : ''}>APROVADA</option>
            <option value="REPROVADA" ${param.status == 'REPROVADA' ? 'selected' : ''}>REPROVADA</option>
            <option value="EM_TRANSPORTE" ${param.status == 'EM_TRANSPORTE' ? 'selected' : ''}>EM TRANSPORTE</option>
            <option value="ENTREGUE" ${param.status == 'ENTREGUE' ? 'selected' : ''}>ENTREGUE</option>
            <option value="EM_TROCA" ${param.status == 'EM_TROCA' ? 'selected' : ''}>EM TROCA</option>
            <option value="TROCA_AUTORIZADA" ${param.status == 'TROCA_AUTORIZADA' ? 'selected' : ''}>TROCA AUTORIZADA</option>
            <option value="TROCADO" ${param.status == 'TROCADO' ? 'selected' : ''}>TROCADO</option>
          </select>
        </div>
        <div class="row gap-2">
          <button type="submit" class="btn btn-leaf" style="padding:.625rem 1.5rem;font-size:.875rem">Filtrar</button>
          <a href="${pageContext.request.contextPath}/admin/pedidos" class="btn" style="padding:.625rem 1.5rem;font-size:.875rem">Limpar</a>
        </div>
      </div>
    </form>
  </section>

  <section class="table-wrap">
    <table>
      <thead>
        <tr><th>Pedido</th><th>Cliente</th><th>Data</th><th>Itens</th><th>Total</th><th>Status Atual</th><th>Próxima Etapa</th></tr>
      </thead>
      <tbody>
        <c:if test="${empty pedidos}">
          <tr>
            <td colspan="7" class="muted" style="text-align:center; padding:2rem;">Nenhum pedido encontrado para os filtros selecionados.</td>
          </tr>
        </c:if>
        <c:forEach var="pedido" items="${pedidos}">
          <tr>
            <td style="font-weight:500">#${pedido.id}</td>
            <td>${pedido.cliente.nome}</td>
            <td class="muted"><fmt:formatDate value="${pedido.dataPedido}" pattern="dd/MM/yyyy HH:mm" /></td>
            <td class="muted">${pedido.itens.size()} item(s)</td>
            <td>R$ <fmt:formatNumber value="${pedido.total}" pattern="#,##0.00" /></td>
            <td>
              <c:choose>
                <c:when test="${pedido.status == 'EM_PROCESSAMENTO'}"><span class="status-badge status-processamento">Em processamento</span></c:when>
                <c:when test="${pedido.status == 'APROVADA'}"><span class="status-badge status-pagamento">Aprovada</span></c:when>
                <c:when test="${pedido.status == 'REPROVADA'}"><span class="status-badge status-cancelado">Reprovada</span></c:when>
                <c:when test="${pedido.status == 'EM_TRANSPORTE' || pedido.status == 'EM_TRANSITO'}"><span class="status-badge status-transito">Em transporte</span></c:when>
                <c:when test="${pedido.status == 'ENTREGUE'}"><span class="status-badge status-entregue">Entregue</span></c:when>
                <c:when test="${pedido.status == 'EM_TROCA'}"><span class="status-badge status-troca">Em troca</span></c:when>
                <c:when test="${pedido.status == 'TROCA_AUTORIZADA'}"><span class="status-badge status-troca">Troca autorizada</span></c:when>
                <c:when test="${pedido.status == 'TROCADO'}"><span class="status-badge" style="background:#e0e7ff;color:#3730a3">Trocado</span></c:when>
                <c:otherwise><span class="status-badge">${pedido.status}</span></c:otherwise>
              </c:choose>
            </td>
            <td>
              <c:choose>
                <c:when test="${pedido.status == 'EM_PROCESSAMENTO'}">
                  <form action="${pageContext.request.contextPath}/admin/pedidos/alterar_status" method="POST" style="margin:0;">
                    <input type="hidden" name="pedidoId" value="${pedido.id}">
                    <input type="hidden" name="novoStatus" value="APROVADA">
                    <button type="submit" class="btn btn-leaf btn-sm btn-aprovar" style="padding:0.35rem 0.85rem; font-size:0.75rem;">Aprovar Pagamento →</button>
                  </form>
                </c:when>
                <c:when test="${pedido.status == 'APROVADA'}">
                  <form action="${pageContext.request.contextPath}/admin/pedidos/alterar_status" method="POST" style="margin:0;">
                    <input type="hidden" name="pedidoId" value="${pedido.id}">
                    <input type="hidden" name="novoStatus" value="EM_TRANSPORTE">
                    <button type="submit" class="btn btn-leaf btn-sm btn-despachar" style="padding:0.35rem 0.85rem; font-size:0.75rem; background:#0284c7; border-color:#0284c7;">Despachar Pedido →</button>
                  </form>
                </c:when>
                <c:when test="${pedido.status == 'EM_TRANSPORTE' || pedido.status == 'EM_TRANSITO'}">
                  <form action="${pageContext.request.contextPath}/admin/pedidos/alterar_status" method="POST" style="margin:0;">
                    <input type="hidden" name="pedidoId" value="${pedido.id}">
                    <input type="hidden" name="novoStatus" value="ENTREGUE">
                    <button type="submit" class="btn btn-leaf btn-sm btn-entregar" style="padding:0.35rem 0.85rem; font-size:0.75rem; background:#16a34a; border-color:#16a34a;">Confirmar Entrega →</button>
                  </form>
                </c:when>
                <c:when test="${pedido.status == 'EM_TROCA' || pedido.status == 'TROCA_AUTORIZADA'}">
                  <a href="${pageContext.request.contextPath}/admin/trocas" class="btn btn-sm" style="padding:0.35rem 0.85rem; font-size:0.75rem;">Gerenciar Troca →</a>
                </c:when>
                <c:when test="${pedido.status == 'ENTREGUE'}">
                  <span class="xsmall muted">✓ Entrega finalizada</span>
                </c:when>
                <c:when test="${pedido.status == 'TROCADO'}">
                  <span class="xsmall muted">✓ Ciclo de troca concluído</span>
                </c:when>
                <c:when test="${pedido.status == 'REPROVADA'}">
                  <span class="xsmall muted">✕ Pagamento reprovado</span>
                </c:when>
                <c:otherwise>
                  <span class="xsmall muted">—</span>
                </c:otherwise>
              </c:choose>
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
