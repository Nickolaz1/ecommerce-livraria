<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Painel Administrativo — Livraria Raízes</title>
<meta name="description" content="Visão geral de vendas, análise de faturamento por categoria, trocas e estoque da livraria." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
<style>
  .chart-tooltip {
    position: absolute;
    display: none;
    background: rgba(15, 23, 42, 0.9);
    color: #fff;
    padding: 0.5rem 0.75rem;
    border-radius: 6px;
    font-size: 0.75rem;
    pointer-events: none;
    z-index: 100;
    box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
  }
  .dot-point:hover {
    r: 6 !important;
    cursor: pointer;
  }
</style>
</head>
<body>
<div id="site-header"></div>

<main class="wrap">
  <h1 class="page-title">Painel Administrativo</h1>
  <p class="page-sub">Acompanhe o desempenho da livraria, analise o histórico comparativo de vendas por categoria e gerencie pedidos, clientes, trocas e cupons.</p>
  <div id="admin-nav"></div>

  <section class="grid grid-4" style="margin-bottom:2rem;">
    <div class="kpi">
      <p class="lbl">Vendas no período</p>
      <p class="val" id="kpiVendasPeriodo">${not empty kpiVendasPeriodo ? kpiVendasPeriodo : 0}</p>
      <p class="xsmall muted mt-2" id="kpiVendasSub">Pedidos entregues no período filtrado</p>
    </div>
    <div class="kpi">
      <p class="lbl">Faturamento Entregue</p>
      <p class="val" id="kpiFaturamentoEntregue">R$ <fmt:formatNumber value="${not empty kpiFaturamentoEntregue ? kpiFaturamentoEntregue : 0}" pattern="#,##0.00"/></p>
      <p class="xsmall muted mt-2" id="kpiTicketMedio">Ticket médio R$ <fmt:formatNumber value="${not empty kpiTicketMedio ? kpiTicketMedio : 0}" pattern="#,##0.00"/></p>
    </div>
    <div class="kpi">
      <p class="lbl">Trocas em aberto</p>
      <p class="val" id="kpiTrocasAberto">${not empty kpiTrocasAberto ? kpiTrocasAberto : 0}</p>
      <p class="xsmall muted mt-2" id="kpiTrocasSub">${not empty kpiTrocasAguardando ? kpiTrocasAguardando : 0} aguardando recebimento</p>
    </div>
    <div class="kpi">
      <p class="lbl">Cupons ativos</p>
      <p class="val" id="kpiCuponsAtivos">${not empty kpiCuponsAtivos ? kpiCuponsAtivos : 0}</p>
      <p class="xsmall muted mt-2" id="kpiCuponsSub">${not empty kpiCuponsPromo ? kpiCuponsPromo : 0} promocionais · ${not empty kpiCuponsTroca ? kpiCuponsTroca : 0} de troca</p>
    </div>
  </section>

  <section class="card card-sm">
    <form id="formFiltroAnalise" onsubmit="return false;">
      <div class="row gap-4 wrapflex" style="align-items:flex-end;">
        <div>
          <label class="lbl">Data Início</label>
          <input type="date" id="filtroDataInicio" class="field" value="2026-01-01" style="width:auto;" />
        </div>
        <div>
          <label class="lbl">Data Fim</label>
          <input type="date" id="filtroDataFim" class="field" value="2026-10-31" style="width:auto;" />
        </div>
        <div>
          <button type="button" id="btnFiltrarGrafico" class="btn btn-leaf" style="padding:.625rem 1.5rem;font-size:.875rem">Filtrar</button>
        </div>
        <span id="tempoMs" style="display:none;">0 ms</span>
      </div>

      <div style="margin-top:1.25rem; border-top:1px solid var(--border); padding-top:1rem;">
        <label class="lbl" style="margin-bottom:0.5rem;">Categorias para Comparação:</label>
        <div class="row gap-4 wrapflex">
          <c:forEach var="cat" items="${categorias}">
            <label class="row gap-2" style="cursor:pointer; font-size:0.875rem;">
              <input type="checkbox" name="categorias" class="categoria-checkbox" value="${cat.id}" checked style="accent-color:var(--leaf);" />
              <span>${cat.nome}</span>
            </label>
          </c:forEach>
        </div>
      </div>
    </form>
  </section>

  <section class="card section" id="sales-chart" style="position:relative; margin-top:1.5rem;">
    <div class="between wrapflex" style="margin-bottom:1.5rem;">
      <h3 class="serif" style="font-size:1.25rem;">Evolução Mensal do Faturamento em Reais (R$)</h3>
      <span class="xsmall muted">Exibindo vendas concluídas com status <strong>ENTREGUE</strong></span>
    </div>

    <div id="chartTooltip" class="chart-tooltip"></div>
    <div id="graficoVendasContainer" style="width:100%; min-height:340px; display:flex; align-items:center; justify-content:center;">
      <p class="muted">Carregando dados da análise...</p>
    </div>

    <div id="graficoLegendaContainer" class="row gap-6 wrapflex" style="margin-top:1.5rem; justify-content:center; border-top:1px solid var(--border); padding-top:1.25rem;"></div>
  </section>

  <section class="section grid grid-2">
    <div class="card">
      <div class="between">
        <h2 class="serif" style="font-size:1.25rem">Últimos pedidos</h2>
        <a href="${pageContext.request.contextPath}/admin/pedidos" class="small link-leaf">Ver todos</a>
      </div>
      <div class="stack mt-6">
        <c:choose>
          <c:when test="${not empty ultimosPedidos}">
            <c:forEach var="ped" items="${ultimosPedidos}" begin="0" end="4">
              <div class="panel between">
                <div>
                  <p class="small" style="font-weight:500">#${ped.id}</p>
                  <p class="xsmall muted">${not empty ped.cliente.nome ? ped.cliente.nome : 'Cliente'}</p>
                </div>
                <span class="small muted">R$ <fmt:formatNumber value="${ped.total}" pattern="#,##0.00"/></span>
                <span class="status-badge ${ped.status == 'ENTREGUE' ? 'status-entregue' : (ped.status == 'EM_TRANSPORTE' ? 'status-transito' : 'status-processamento')}">${ped.status}</span>
              </div>
            </c:forEach>
          </c:when>
          <c:otherwise>
            <p class="small muted">Nenhum pedido recente.</p>
          </c:otherwise>
        </c:choose>
      </div>
    </div>

    <div class="card">
      <h2 class="serif" style="font-size:1.25rem">Estoque em destaque</h2>
      <div class="stack mt-6">
        <c:choose>
          <c:when test="${not empty livrosDestaque}">
            <c:forEach var="liv" items="${livrosDestaque}" begin="0" end="5">
              <div class="panel between">
                <span class="serif">${liv.titulo}</span>
                <span class="small muted">${liv.quantidadeEmEstoque} un.</span>
              </div>
            </c:forEach>
          </c:when>
          <c:otherwise>
            <p class="small muted">Nenhum livro cadastrado.</p>
          </c:otherwise>
        </c:choose>
      </div>
    </div>
  </section>
</main>

<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
<script>
$(function() {
  function formatMoney(num) {
    return "R$ " + Number(num || 0).toLocaleString("pt-BR", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  }

  function carregarDadosGrafico() {
    var dataInicio = $('#filtroDataInicio').val();
    var dataFim = $('#filtroDataFim').val();
    var cats = [];
    $('.categoria-checkbox:checked').each(function() {
      cats.push($(this).val());
    });

    var startReq = performance.now();

    $.ajax({
      url: "${pageContext.request.contextPath}/admin/analise",
      type: "GET",
      data: {
        format: "json",
        dataInicio: dataInicio,
        dataFim: dataFim,
        categorias: cats
      },
      traditional: true,
      success: function(resp) {
        var endReq = performance.now();
        var clientMs = Math.round(endReq - startReq);
        $('#tempoMs').text((resp.tempoRespostaMs || clientMs) + " ms");

        // Atualiza dinamicamente os 4 cards KPI do Dashboard
        if (typeof resp.qtdPedidosPeriodo !== 'undefined') {
          $('#kpiVendasPeriodo').text(resp.qtdPedidosPeriodo);
        }
        if (typeof resp.faturamentoPeriodo !== 'undefined') {
          $('#kpiFaturamentoEntregue').text(formatMoney(resp.faturamentoPeriodo));
        }
        if (typeof resp.ticketMedio !== 'undefined') {
          $('#kpiTicketMedio').text("Ticket médio " + formatMoney(resp.ticketMedio));
        }
        if (typeof resp.trocasEmAberto !== 'undefined') {
          $('#kpiTrocasAberto').text(resp.trocasEmAberto);
          $('#kpiTrocasSub').text((resp.trocasAguardandoEnvio || 0) + " aguardando recebimento");
        }
        if (typeof resp.cuponsAtivos !== 'undefined') {
          $('#kpiCuponsAtivos').text(resp.cuponsAtivos);
          $('#kpiCuponsSub').text((resp.cuponsPromocionais || 0) + " promocionais · " + (resp.cuponsTroca || 0) + " de troca");
        }

        renderizarGrafico(resp);
      },
      error: function(xhr) {
        $('#graficoVendasContainer').html('<p class="muted" style="color:#b91c1c;">Erro ao consultar histórico de vendas.</p>');
      }
    });
  }

  function renderizarGrafico(data) {
    var periodos = data.periodos || [];
    var series = data.series || [];

    if (periodos.length === 0 || series.length === 0) {
      $('#graficoVendasContainer').html('<p class="muted" style="padding:2rem;">Nenhuma venda entregue encontrada para o período e categorias selecionadas.</p>');
      $('#graficoLegendaContainer').empty();
      return;
    }

    var maxVal = 0;
    series.forEach(function(s) {
      s.valores.forEach(function(v) {
        if (v > maxVal) maxVal = v;
      });
    });
    if (maxVal === 0) maxVal = 100;
    maxVal = Math.ceil(maxVal * 1.15 / 50) * 50;

    var W = 960, H = 340, PAD_LEFT = 95, PAD_RIGHT = 40, PAD_TOP = 25, PAD_BOTTOM = 45;
    var innerW = W - PAD_LEFT - PAD_RIGHT;
    var innerH = H - PAD_TOP - PAD_BOTTOM;

    function px(index, total) {
      if (total <= 1) return PAD_LEFT + innerW / 2;
      return PAD_LEFT + (index / (total - 1)) * innerW;
    }

    function py(val) {
      return PAD_TOP + innerH - (val / maxVal) * innerH;
    }

    var svg = '<svg id="svgGraficoVendas" viewBox="0 0 ' + W + ' ' + H + '" style="width:100%; height:auto; overflow:visible;">';

    var steps = 5;
    for (var i = 0; i <= steps; i++) {
      var gridVal = (maxVal / steps) * i;
      var y = py(gridVal);
      svg += '<line x1="' + PAD_LEFT + '" x2="' + (W - PAD_RIGHT) + '" y1="' + y + '" y2="' + y + '" stroke="var(--border)" stroke-dasharray="3 4"/>';
      svg += '<text x="' + (PAD_LEFT - 10) + '" y="' + (y + 4) + '" text-anchor="end" font-size="11" fill="var(--muted-foreground)">' + formatMoney(gridVal) + '</text>';
    }

    periodos.forEach(function(p, i) {
      var x = px(i, periodos.length);
      var parts = p.split('-');
      var label = parts.length === 2 ? parts[1] + '/' + parts[0].substring(2) : p;
      svg += '<text x="' + x + '" y="' + (H - 12) + '" text-anchor="middle" font-size="11" fill="var(--foreground)" font-weight="500">' + label + '</text>';
      svg += '<line x1="' + x + '" x2="' + x + '" y1="' + (H - PAD_BOTTOM) + '" y2="' + (H - PAD_BOTTOM + 5) + '" stroke="var(--border)"/>';
    });

    series.forEach(function(s) {
      var points = [];
      s.valores.forEach(function(val, idx) {
        points.push(px(idx, periodos.length) + ',' + py(val));
      });

      svg += '<polyline points="' + points.join(' ') + '" fill="none" stroke="' + s.cor + '" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" />';

      s.valores.forEach(function(val, idx) {
        var cx = px(idx, periodos.length);
        var cy = py(val);
        svg += '<circle class="dot-point" cx="' + cx + '" cy="' + cy + '" r="4.5" fill="' + s.cor + '" stroke="#ffffff" stroke-width="2" ' +
               'data-categoria="' + s.nome + '" data-periodo="' + periodos[idx] + '" data-valor="' + formatMoney(val) + '" />';
      });
    });

    svg += '</svg>';
    $('#graficoVendasContainer').html(svg);

    var legendaHtml = '';
    series.forEach(function(s) {
      legendaHtml += '<div class="row gap-2" style="align-items:center; font-size:0.875rem;">' +
                     '<span style="display:inline-block; width:14px; height:14px; background:' + s.cor + '; border-radius:3px;"></span>' +
                     '<span style="font-weight:500;">' + s.nome + '</span>' +
                     '</div>';
    });
    $('#graficoLegendaContainer').html(legendaHtml);

    $('.dot-point').on('mouseenter', function(e) {
      var cat = $(this).data('categoria');
      var per = $(this).data('periodo');
      var val = $(this).data('valor');

      var tip = '<strong>' + cat + '</strong><br>' +
                'Mês: ' + per + '<br>' +
                'Total: <span style="color:#4ade80; font-weight:700;">' + val + '</span>';

      $('#chartTooltip').html(tip).stop(true, true).fadeIn(100);
    }).on('mousemove', function(e) {
      var containerOffset = $('#graficoVendasContainer').offset();
      $('#chartTooltip').css({
        left: (e.pageX - containerOffset.left + 15) + 'px',
        top: (e.pageY - containerOffset.top - 35) + 'px'
      });
    }).on('mouseleave', function() {
      $('#chartTooltip').stop(true, true).fadeOut(100);
    });
  }

  $('#btnFiltrarGrafico').on('click', carregarDadosGrafico);
  $('.categoria-checkbox').on('change', carregarDadosGrafico);
  $('#filtroDataInicio, #filtroDataFim').on('change', carregarDadosGrafico);

  carregarDadosGrafico();
});
</script>
</body>
</html>
