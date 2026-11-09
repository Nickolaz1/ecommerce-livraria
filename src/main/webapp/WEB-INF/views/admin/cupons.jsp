<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Gestão de Cupons — Livraria Raízes</title>
<meta name="description" content="Consulte todos os cupons promocionais e de troca dos clientes." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap">
  <h1 class="page-title">Gestão de Cupons</h1>
  <p class="page-sub">Consulte todos os cupons promocionais e de troca emitidos no sistema e filtre por cliente, tipo ou status de utilização.</p>
  <div id="admin-nav"></div>

  <section class="card card-sm">
    <form action="${pageContext.request.contextPath}/admin/cupons" method="GET">
      <div class="row gap-3 wrapflex" style="align-items:flex-end;">
        <div>
          <label class="lbl">Cliente</label>
          <select name="clienteId" class="field" style="width:auto; min-width:15rem;">
            <option value="">Todos os clientes</option>
            <option value="-1" ${param.clienteId == '-1' ? 'selected' : ''}>Uso Geral (Sem cliente específico)</option>
            <c:forEach var="cli" items="${clientes}">
              <option value="${cli.id}" ${param.clienteId == cli.id.toString() ? 'selected' : ''}>${cli.nome}</option>
            </c:forEach>
          </select>
        </div>
        <div>
          <label class="lbl">Tipo de Cupom</label>
          <select name="tipo" class="field" style="width:auto; min-width:12rem;">
            <option value="">Todos os tipos</option>
            <option value="TROCA" ${param.tipo == 'TROCA' ? 'selected' : ''}>Cupom de Troca</option>
            <option value="PROMOCIONAL" ${param.tipo == 'PROMOCIONAL' ? 'selected' : ''}>Promocional</option>
          </select>
        </div>
        <div>
          <label class="lbl">Status</label>
          <select name="status" class="field" style="width:auto; min-width:11rem;">
            <option value="">Todos os status</option>
            <option value="DISPONIVEL" ${param.status == 'DISPONIVEL' ? 'selected' : ''}>Disponível</option>
            <option value="UTILIZADO" ${param.status == 'UTILIZADO' ? 'selected' : ''}>Utilizado</option>
          </select>
        </div>
        <div class="row gap-2">
          <button type="submit" class="btn btn-leaf" style="padding:.625rem 1.5rem;font-size:.875rem">Filtrar</button>
          <a href="${pageContext.request.contextPath}/admin/cupons" class="btn" style="padding:.625rem 1.5rem;font-size:.875rem">Limpar</a>
        </div>
      </div>
    </form>
  </section>

  <section class="table-wrap">
    <table>
      <thead>
        <tr>
          <th>ID</th>
          <th>Código</th>
          <th>Tipo</th>
          <th>Cliente Vinculado</th>
          <th>Valor / Desconto</th>
          <th>Validade</th>
          <th>Status</th>
        </tr>
      </thead>
      <tbody>
        <c:if test="${empty cupons}">
          <tr>
            <td colspan="7" class="muted" style="text-align:center; padding:2rem;">Nenhum cupom encontrado para os filtros selecionados.</td>
          </tr>
        </c:if>
        <c:forEach var="cupom" items="${cupons}">
          <tr>
            <td class="muted">#${cupom.id}</td>
            <td>
              <span style="font-family:ui-monospace,monospace; font-weight:700; letter-spacing:.08em; color:var(--leaf); background:var(--secondary); padding:0.25rem 0.6rem; border-radius:4px;">
                ${cupom.codigo}
              </span>
            </td>
            <td>
              <c:choose>
                <c:when test="${cupom.tipo == 'PROMOCIONAL'}">
                  <span class="status-badge status-pagamento">Promocional</span>
                </c:when>
                <c:otherwise>
                  <span class="status-badge status-troca">Troca</span>
                </c:otherwise>
              </c:choose>
            </td>
            <td>
              <c:choose>
                <c:when test="${not empty cupom.cliente && not empty cupom.cliente.nome}">
                  <span style="font-weight:500;">${cupom.cliente.nome}</span>
                  <c:if test="${not empty cupom.cliente.email}">
                    <span class="xsmall muted" style="display:block;">${cupom.cliente.email}</span>
                  </c:if>
                </c:when>
                <c:otherwise>
                  <span class="muted">Uso Geral (Todos os clientes)</span>
                </c:otherwise>
              </c:choose>
            </td>
            <td class="serif" style="font-weight:500;">
              <c:choose>
                <c:when test="${cupom.tipoDesconto == 'PORCENTAGEM'}">
                  <fmt:formatNumber value="${cupom.valor}" pattern="#,##0" />% de desconto
                </c:when>
                <c:otherwise>
                  R$ <fmt:formatNumber value="${cupom.valor}" pattern="#,##0.00" />
                </c:otherwise>
              </c:choose>
            </td>
            <td class="muted"><fmt:formatDate value="${cupom.validade}" pattern="dd/MM/yyyy" /></td>
            <td>
              <c:choose>
                <c:when test="${cupom.usado}">
                  <span class="status-badge status-cancelado">Utilizado</span>
                </c:when>
                <c:otherwise>
                  <span class="status-badge status-entregue">Disponível</span>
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
