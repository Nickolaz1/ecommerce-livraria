<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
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
        <tr>
          <td style="font-weight:500">#92834</td><td>Nickolas Souza</td><td class="muted">02/09/2026</td><td class="muted">2</td><td>R$ 145,80</td>
          <td><span class="status-badge status-transito">Em transporte</span></td>
          <td><select class="field" style="width:auto;padding:.4rem .75rem;font-size:.75rem">
            <option>EM ABERTO</option><option>EM PROCESSAMENTO</option><option>APROVADO PAGAMENTO</option><option>REPROVADO PAGAMENTO</option><option selected>EM TRANSPORTE</option><option>ENTREGUE</option>
          </select></td>
        </tr>
        <tr>
          <td style="font-weight:500">#92829</td><td>Marina Lopes</td><td class="muted">24/08/2026</td><td class="muted">1</td><td>R$ 58,90</td>
          <td><span class="status-badge status-entregue">Entregue</span></td>
          <td><select class="field" style="width:auto;padding:.4rem .75rem;font-size:.75rem">
            <option>EM ABERTO</option><option>EM PROCESSAMENTO</option><option>APROVADO PAGAMENTO</option><option>REPROVADO PAGAMENTO</option><option>EM TRANSPORTE</option><option selected>ENTREGUE</option>
          </select></td>
        </tr>
        <tr>
          <td style="font-weight:500">#92815</td><td>Caio Bertoldo</td><td class="muted">10/08/2026</td><td class="muted">2</td><td>R$ 101,90</td>
          <td><span class="status-badge status-processamento">Em processamento</span></td>
          <td><select class="field" style="width:auto;padding:.4rem .75rem;font-size:.75rem">
            <option>EM ABERTO</option><option selected>EM PROCESSAMENTO</option><option>APROVADO PAGAMENTO</option><option>REPROVADO PAGAMENTO</option><option>EM TRANSPORTE</option><option>ENTREGUE</option>
          </select></td>
        </tr>
        <tr>
          <td style="font-weight:500">#92790</td><td>Júlia Ferrari</td><td class="muted">01/08/2026</td><td class="muted">3</td><td>R$ 189,70</td>
          <td><span class="status-badge status-pagamento">Aprovado pagamento</span></td>
          <td><select class="field" style="width:auto;padding:.4rem .75rem;font-size:.75rem">
            <option>EM ABERTO</option><option>EM PROCESSAMENTO</option><option selected>APROVADO PAGAMENTO</option><option>REPROVADO PAGAMENTO</option><option>EM TRANSPORTE</option><option>ENTREGUE</option>
          </select></td>
        </tr>
        <tr>
          <td style="font-weight:500">#92766</td><td>Diego Antunes</td><td class="muted">22/07/2026</td><td class="muted">1</td><td>R$ 45,00</td>
          <td><span class="status-badge status-cancelado">Reprovado pagamento</span></td>
          <td><select class="field" style="width:auto;padding:.4rem .75rem;font-size:.75rem">
            <option>EM ABERTO</option><option>EM PROCESSAMENTO</option><option>APROVADO PAGAMENTO</option><option selected>REPROVADO PAGAMENTO</option><option>EM TRANSPORTE</option><option>ENTREGUE</option>
          </select></td>
        </tr>
      </tbody>
    </table>
  </section>
</main>

<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
