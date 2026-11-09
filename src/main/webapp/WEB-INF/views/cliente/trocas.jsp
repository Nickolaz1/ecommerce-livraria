<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Minhas Trocas — Livraria Raízes</title>
<meta name="description" content="Solicite a troca de um item e acompanhe o processo de autorização e emissão de cupons." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap-md">
  <h1 class="page-title">Trocas e Devoluções</h1>
  <p class="page-sub">Solicite a troca de um item ou compra inteira e acompanhe cada etapa do processo.</p>

  <c:if test="${not empty erro_troca_bloqueada}">
    <div id="alertaBloqueioTroca" style="background:#fee2e2; border:1px solid #f87171; color:#991b1b; padding:1rem; border-radius:6px; margin-top:1.5rem; font-weight:500;">
      ⚠️ ${erro_troca_bloqueada}
    </div>
  </c:if>

  <c:if test="${not empty sessionScope.erro_troca}">
    <div id="alertaErroTroca" style="background:#fee2e2; border:1px solid #f87171; color:#991b1b; padding:1rem; border-radius:6px; margin-top:1.5rem; font-weight:500;">
      ⚠️ ${sessionScope.erro_troca}
      <c:remove var="erro_troca" scope="session"/>
    </div>
  </c:if>

  <c:if test="${not empty notificacoes}">
    <div style="margin-top:1.5rem; display:flex; flex-direction:column; gap:0.5rem;">
      <c:forEach var="notif" items="${notificacoes}">
        <div style="background:#eff6ff; border:1px solid #bfdbfe; color:#1e40af; padding:0.85rem 1.25rem; border-radius:6px;">
          <strong>🔔 ${notif.titulo}:</strong> ${notif.mensagem}
          <span class="xsmall muted" style="display:block; margin-top:0.25rem;"><fmt:formatDate value="${notif.dataCriacao}" pattern="dd/MM/yyyy HH:mm"/></span>
        </div>
      </c:forEach>
    </div>
  </c:if>

  <section class="card mt-12">
    <h2 class="serif" style="font-size:1.25rem">Solicitar Troca de um Item ou Pedido</h2>
    <p class="small muted mt-2">Selecione abaixo um pedido entregue para iniciar a solicitação de troca ou devolução.</p>

    <form action="${pageContext.request.contextPath}/cliente/trocas/solicitar" method="POST" style="margin-top:1.5rem;" id="formSolicitarTroca">
      <div class="grid grid-2" style="gap:1.25rem;">
        <div>
          <label class="lbl">Selecione o Pedido Entregue *</label>
          <select name="pedidoId" id="selectPedidoTroca" class="field" required>
            <c:if test="${empty pedidos}">
              <option value="">Nenhum pedido entregue disponível para troca</option>
            </c:if>
            <c:forEach var="ped" items="${pedidos}">
              <option value="${ped.id}" data-status="${ped.status}" ${pedidoSelecionado != null && pedidoSelecionado.id == ped.id ? 'selected' : ''}>
                Pedido #${ped.id} — Entregue — R$ <fmt:formatNumber value="${ped.total}" pattern="#,##0.00"/>
              </option>
            </c:forEach>
          </select>
        </div>

        <div>
          <label class="lbl">Tipo da Troca *</label>
          <select name="tipo" id="selectTipoTroca" class="field" required>
            <option value="ITEM">Apenas um item do pedido</option>
            <option value="COMPRA_INTEIRA">Compra inteira (todos os itens)</option>
          </select>
        </div>
      </div>

      <c:if test="${pedidoSelecionado != null}">
        <div id="cardDadosPedidoSelecionado" style="margin-top:1.25rem; background:#f8fafc; border:1px solid var(--border); border-radius:6px; padding:1rem;">
          <div class="between wrapflex">
            <div>
              <span class="xsmall muted" style="text-transform:uppercase; letter-spacing:.08em;">Dados do Pedido Carregado</span>
              <h4 class="serif" style="font-size:1rem; margin-top:0.2rem;">Pedido #${pedidoSelecionado.id} — <span style="color:var(--leaf);">Status: ${pedidoSelecionado.status}</span></h4>
            </div>
            <div style="text-align:right;">
              <span class="xsmall muted">Realizado em <fmt:formatDate value="${pedidoSelecionado.dataPedido}" pattern="dd/MM/yyyy HH:mm"/></span>
              <p class="small" style="font-weight:600;">Total: R$ <fmt:formatNumber value="${pedidoSelecionado.total}" pattern="#,##0.00"/></p>
            </div>
          </div>
          <div style="margin-top:0.75rem; border-top:1px solid var(--border); padding-top:0.75rem;">
            <span class="xsmall muted" style="display:block; margin-bottom:0.35rem;">Itens deste pedido:</span>
            <c:forEach var="itPed" items="${pedidoSelecionado.itens}">
              <div class="between small" style="padding:0.2rem 0;">
                <span>• <strong>${itPed.livro.titulo}</strong> (Qtd comprada: ${itPed.quantidade})</span>
                <span>R$ <fmt:formatNumber value="${itPed.precoUnitario}" pattern="#,##0.00"/> / un.</span>
              </div>
            </c:forEach>
          </div>
        </div>
      </c:if>

      <div class="grid grid-2 mt-4" id="divItemEspecifico" style="gap:1.25rem;">
        <div>
          <label class="lbl">Livro do Pedido a ser Trocado *</label>
          <select name="livroId" id="inputLivroIdTroca" class="field">
            <c:if test="${pedidoSelecionado != null}">
              <c:forEach var="itPed" items="${pedidoSelecionado.itens}">
                <option value="${itPed.livro.id}" data-max="${itPed.quantidade}">
                  ${itPed.livro.titulo} — R$ <fmt:formatNumber value="${itPed.precoUnitario}" pattern="#,##0.00"/> (Máx: ${itPed.quantidade} un.)
                </option>
              </c:forEach>
            </c:if>
          </select>
        </div>
        <div>
          <label class="lbl">Quantidade a Trocar *</label>
          <input type="number" name="quantidade" id="inputQuantidadeTroca" class="field" value="1" min="1" max="${pedidoSelecionado != null && not empty pedidoSelecionado.itens ? pedidoSelecionado.itens[0].quantidade : 1}" />
        </div>
      </div>

      <div class="mt-4">
        <label class="lbl">Motivo da troca *</label>
        <select name="motivo" class="field" required>
          <option value="Produto com defeito">Produto com defeito</option>
          <option value="Item errado recebido">Item errado recebido</option>
          <option value="Arrependimento (até 7 dias)">Arrependimento (até 7 dias)</option>
          <option value="Outro motivo">Outro motivo</option>
        </select>
      </div>

      <div class="mt-4">
        <label class="lbl">Descrição do problema</label>
        <textarea name="descricao" class="field" rows="3" placeholder="Descreva os detalhes da solicitação de troca..."></textarea>
      </div>

      <button type="submit" id="btnEnviarTroca" class="btn btn-clay mt-4" style="padding:.625rem 1.5rem;font-size:.875rem">Enviar Solicitação de Troca</button>
    </form>
  </section>

  <section class="card section">
    <h2 class="serif" style="font-size:1.25rem">Acompanhar Minhas Trocas</h2>
    <div class="stack mt-6">
      <c:if test="${empty trocas}">
        <p class="muted">Nenhuma solicitação de troca aberta até o momento.</p>
      </c:if>

      <c:forEach var="tr" items="${trocas}">
        <div class="panel" style="margin-bottom:1rem;">
          <div class="between wrapflex">
            <div>
              <p class="serif" style="font-size:1.1rem; font-weight:600;">
                <c:forEach var="it" items="${tr.itens}" varStatus="loop">
                  ${it.livro.titulo} (${it.quantidade}x)${!loop.last ? ', ' : ''}
                </c:forEach>
              </p>
              <p class="xsmall muted">Troca #TR-${tr.id} · Pedido #${tr.pedidoId} · Tipo: ${tr.tipo == 'COMPRA_INTEIRA' ? 'Compra Inteira' : 'Item Individual'} · Total: R$ <fmt:formatNumber value="${tr.valorTotal}" pattern="#,##0.00"/></p>
              <p class="xsmall muted">Motivo: ${tr.motivo} <c:if test="${not empty tr.descricao}">— ${tr.descricao}</c:if></p>
            </div>
            <div>
              <c:choose>
                <c:when test="${tr.status == 'EM_TROCA'}">
                  <span class="status-badge status-aberto">EM TROCA</span>
                </c:when>
                <c:when test="${tr.status == 'TROCA_AUTORIZADA'}">
                  <span class="status-badge status-troca">TROCA AUTORIZADA</span>
                </c:when>
                <c:when test="${tr.status == 'TROCADO'}">
                  <span class="status-badge status-entregue">TROCADO</span>
                </c:when>
                <c:otherwise>
                  <span class="status-badge">${tr.status}</span>
                </c:otherwise>
              </c:choose>
            </div>
          </div>

          <c:if test="${tr.status == 'TROCA_AUTORIZADA'}">
            <div style="margin-top:1rem;background:#f0fdf4;border-radius:var(--radius);padding:1rem;border:1px solid #bbf7d0;">
              <p class="small" style="font-weight:600; color:#166534;">✓ Troca Autorizada pelo Administrador!</p>
              <p class="xsmall" style="color:#166534; margin-top:0.25rem;">Por favor, envie o item de volta. Assim que o item for recebido pela livraria, seu cupom de troca será disponibilizado automaticamente.</p>
            </div>
          </c:if>

          <c:if test="${tr.status == 'TROCADO' && tr.cupomGerado != null}">
            <div style="margin-top:1rem;background:#eff6ff;border-radius:var(--radius);padding:1rem;border:1px solid #bfdbfe;">
              <p class="small" style="font-weight:600; color:#1e40af;">🎉 Troca Concluída! Cupom de Troca Gerado:</p>
              <p class="small" style="color:#1e40af; margin-top:0.25rem;">
                Código: <strong style="font-size:1.1rem">${tr.cupomGerado.codigo}</strong> no valor de <strong>R$ <fmt:formatNumber value="${tr.valorTotal}" pattern="#,##0.00"/></strong>.
                <a href="${pageContext.request.contextPath}/cliente/cupons" class="link-leaf" style="margin-left:0.5rem">Ver meus cupons</a>
              </p>
            </div>
          </c:if>
        </div>
      </c:forEach>
    </div>
  </section>
</main>

<div id="chat-fab"></div>
<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
<script>
  // Mapa de itens por pedido entregue para atualizar os dados na tela instantaneamente sem recarregar
  var mapaPedidosEntregues = {
    <c:forEach var="ped" items="${pedidos}" varStatus="pLoop">
      "${ped.id}": {
        id: "${ped.id}",
        status: "${ped.status}",
        data: "<fmt:formatDate value='${ped.dataPedido}' pattern='dd/MM/yyyy HH:mm'/>",
        total: "<fmt:formatNumber value='${ped.total}' pattern='#,##0.00'/>",
        itens: [
          <c:forEach var="it" items="${ped.itens}" varStatus="iLoop">
            {
              livroId: "${it.livro.id}",
              titulo: "${it.livro.titulo}",
              quantidade: ${it.quantidade},
              preco: "<fmt:formatNumber value='${it.precoUnitario}' pattern='#,##0.00'/>"
            }${!iLoop.last ? ',' : ''}
          </c:forEach>
        ]
      }${!pLoop.last ? ',' : ''}
    </c:forEach>
  };

  $(function() {
    $('#selectTipoTroca').on('change', function() {
      if ($(this).val() === 'COMPRA_INTEIRA') {
        $('#divItemEspecifico').hide();
      } else {
        $('#divItemEspecifico').show();
      }
    });

    $('#selectPedidoTroca').on('change', function() {
      var pid = $(this).val();
      var dados = mapaPedidosEntregues[pid];
      if (!dados) return;

      // Atualiza opções de livros do pedido selecionado
      var $selLivro = $('#inputLivroIdTroca');
      $selLivro.empty();
      var itensHtml = '';
      dados.itens.forEach(function(it) {
        $selLivro.append(
          $('<option></option>')
            .val(it.livroId)
            .attr('data-max', it.quantidade)
            .text(it.titulo + ' — R$ ' + it.preco + ' (Máx: ' + it.quantidade + ' un.)')
        );
        itensHtml += '<div class="between small" style="padding:0.2rem 0;">' +
                     '<span>• <strong>' + it.titulo + '</strong> (Qtd comprada: ' + it.quantidade + ')</span>' +
                     '<span>R$ ' + it.preco + ' / un.</span></div>';
      });

      if (dados.itens.length > 0) {
        $('#inputQuantidadeTroca').attr('max', dados.itens[0].quantidade).val(1);
      }

      if ($('#cardDadosPedidoSelecionado').length) {
        $('#cardDadosPedidoSelecionado h4').html('Pedido #' + dados.id + ' — <span style="color:var(--leaf);">Status: ' + dados.status + '</span>');
        $('#cardDadosPedidoSelecionado').find('div[style*="border-top"]').html(
          '<span class="xsmall muted" style="display:block; margin-bottom:0.35rem;">Itens deste pedido:</span>' + itensHtml
        );
      }
    });

    $('#inputLivroIdTroca').on('change', function() {
      var maxQtd = $(this).find('option:selected').data('max') || 1;
      $('#inputQuantidadeTroca').attr('max', maxQtd).val(1);
    });
  });
</script>
</body>
</html>
