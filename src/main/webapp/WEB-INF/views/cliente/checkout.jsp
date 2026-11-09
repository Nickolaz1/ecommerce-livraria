<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Finalizar Pedido — Livraria Raízes</title>
<meta name="description" content="Escolha o endereço de entrega, combine cartões e cupons e confirme seu pedido." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap">
  <h1 class="page-title">Finalizar Pedido</h1>
  <p class="page-sub">Endereço, pagamento combinado e cupons — tudo em um só lugar.</p>

  <div class="two-col">
    <div>
      <section>
        <p class="small" style="font-weight:500;margin-bottom:1rem">Endereço de Entrega</p>
                <c:forEach var="end" items="${cliente.enderecos}">
          <label class="addr ${end.preferencial ? 'selected' : ''}" style="${!end.preferencial ? 'margin-top:.75rem' : 'justify-content:space-between'}">
            <span class="row start gap-3">
              <input type="radio" name="enderecoId" value="${end.id}" data-estado="${end.estado}" ${end.preferencial ? 'checked' : ''} />
              <span>
                <span class="small" style="display:block;font-weight:500">${end.fraseIdentificacao} - ${end.tipoLogradouro} ${end.logradouro}, ${end.numero}</span>
                <span class="xsmall muted">${end.bairro}, ${end.cidade}/${end.estado} - ${end.cep}</span>
              </span>
            </span>
            <c:if test="${end.preferencial}">
                <span class="status-badge status-entregue">Principal</span>
            </c:if>
          </label>
        </c:forEach>
                <button type="button" class="btn-dashed" style="margin-top:.75rem" onclick="$('#modalEndereco').css('display','flex'); $('#formEnd')[0].reset(); $('#formEnd').attr('action','${pageContext.request.contextPath}/cliente/adicionar_endereco');">+ Inserir Novo Endereço</button>
      </section>

      <section style="margin-top:2.5rem">
        <p class="small" style="font-weight:500;margin-bottom:1rem">Pagamento — Combine Cartões e Cupons</p>
                <div class="stack">
          <c:forEach var="car" items="${cliente.cartoes}">
              <div class="pay-row">
                <div class="row gap-3">
                  <div class="brandbox" style="padding: 0 15px;">${car.bandeira.nome}</div>
                  <div><p class="small" style="font-weight:500">Final **** ${car.numero.substring(car.numero.length() - 4)}</p><p class="xsmall muted">Expira em ${car.validade}</p></div>
                </div>
                <div class="row gap-4" style="align-items: center;">
                  <input type="checkbox" name="cartoesSelecionados" value="${car.id}" style="accent-color: var(--leaf);" />
                  <input type="number" class="field" name="valorCartao_${car.id}" style="width: 100px; padding: 0.25rem;" placeholder="Valor R$" step="0.01" />
                  <button type="button" class="btn-dashed" style="padding: 0.25rem 0.5rem; font-size: 0.75rem; margin: 0;" onclick="preencherValorMaximoCartao('${car.id}')">Máx</button>
                </div>
              </div>
          </c:forEach>
          <div class="row gap-2" style="margin-top: 1rem;" id="botoesAdicionarPagamento">
            <button type="button" class="btn-dashed" onclick="$('#modalCartao').css('display','flex'); $('#modalCartao form')[0].reset();">+ Adicionar Novo Cartão</button>
            <button type="button" class="btn-dashed" onclick="$('#modalCupomTroca').css('display','flex');">+ Adicionar Cupom de Troca</button>
          </div>
        </div>
      </section>

      <section style="margin-top:2.5rem">
        <p class="small" style="font-weight:500;margin-bottom:1rem">Cupom Promocional</p>
        <div class="row gap-2">
          <select class="field field-card" name="cupomPromocional" id="selectCupomPromocional">
            <option value="">Selecione um cupom promocional</option>
            <c:forEach var="cupom" items="${cupons}">
              <c:if test="${cupom.tipo == 'PROMOCIONAL' && !cupom.usado}">
                <option value="${cupom.codigo}" data-valor="${cupom.valor}" data-tipo="${cupom.tipoDesconto}">${cupom.codigo} - 
                  <c:choose>
                    <c:when test="${cupom.tipoDesconto == 'PORCENTAGEM'}"><fmt:formatNumber value="${cupom.valor}" pattern="#,##0" />%</c:when>
                    <c:otherwise>R$ <fmt:formatNumber value="${cupom.valor}" pattern="#,##0.00" /></c:otherwise>
                  </c:choose>
                </option>
              </c:if>
            </c:forEach>
          </select>
          <button type="button" id="btnAplicarCupom" class="btn btn-dark" style="padding:.5rem 1.5rem">Aplicar</button>
        </div>
      </section>
    </div>

        <div class="summary">
      <h4>Resumo da Sacola</h4>
      <c:forEach var="item" items="${sessionScope.carrinho.itens}">
          <div class="line"><span class="muted">${item.livro.titulo} (${item.quantidade}x)</span><span>R$ <fmt:formatNumber value="${item.subtotal}" pattern="#,##0.00" /></span></div>
      </c:forEach>
      <div class="line" style="border-top:1px solid var(--border);padding-top:1rem"><span class="muted">Subtotal</span><span class="cart-subtotal-val" id="summarySubtotalText" data-subtotal="${sessionScope.carrinho.subtotal}">R$ <fmt:formatNumber value="${sessionScope.carrinho.subtotal}" pattern="#,##0.00" /></span></div>
      <div class="line"><span class="muted">Frete</span><span class="frete-val" id="summaryFreteText" data-frete="${sessionScope.carrinho.frete != null ? sessionScope.carrinho.frete : 0}">A calcular</span></div>
      <div id="linhaDesconto" class="line" style="display:none; color: var(--leaf); font-weight: 500;">
        <span>Desconto Promocional</span>
        <span id="valorDescontoTexto">- R$ 0,00</span>
      </div>
      <div class="total"><span>Total</span><span class="cart-total-val" id="summaryTotalText">R$ <fmt:formatNumber value="${sessionScope.carrinho.total}" pattern="#,##0.00" /></span></div>
      <div class="xsmall muted" style="margin-top:1rem;margin-bottom:2rem;">
        <p>Valores podem ser divididos em múltiplos cartões.</p>
      </div>
      <button type="button" id="btnConfirmarCompra" class="btn btn-clay btn-lg" style="margin-top:2rem; width: 100%;">Confirmar Pagamento</button>
      <label class="xsmall muted row gap-2" style="margin-top:0.75rem; justify-content:center; cursor:pointer;">
        <input type="checkbox" id="simularReprovacaoPagamento" style="accent-color:#dc2626;" />
        <span>Simular reprovação pela operadora</span>
      </label>
    </div>
  </div>
</main>


<div id="modalCupomTroca" class="modal">
  <div class="modal-content" style="max-width: 600px; padding: 2rem;">
    <h3 style="margin-bottom: 1.5rem;">Adicionar Cupom de Troca</h3>
    <div class="grid" style="gap:1.25rem">
      <div>
        <label class="lbl">Selecione um cupom disponível *</label>
        <select class="field field-card" id="selectCupomTrocaModal">
          <option value="">Selecione...</option>
          <c:forEach var="cupom" items="${cupons}">
            <c:if test="${cupom.tipo == 'TROCA' && !cupom.usado}">
              <option value="${cupom.codigo}" data-valor="${cupom.valor}">
                ${cupom.codigo} - R$ <fmt:formatNumber value="${cupom.valor}" pattern="#,##0.00" />
              </option>
            </c:if>
          </c:forEach>
        </select>
      </div>
    </div>
    <div class="mt-6 row gap-3" style="justify-content:flex-end">
      <button type="button" class="btn" onclick="$('#modalCupomTroca').hide()">Cancelar</button>
      <button type="button" class="btn btn-leaf" id="btnConfirmarCupomTroca">Adicionar</button>
    </div>
  </div>
</div>

<div id="modalCartao" class="modal">
  <div class="modal-content" style="max-width: 800px; padding: 2rem;">
    <h3 style="margin-bottom: 1.5rem;">Novo Cartão</h3>
    <form action="${pageContext.request.contextPath}/cliente/adicionar_cartao" method="post">
      <input type="hidden" name="cliente_id" value="${cliente.id}" />
        <input type="hidden" name="origin" value="checkout" />
      
      <div class="grid grid-2" style="gap:1.25rem">
        <div>
          <label class="lbl">Bandeira *</label>
          <select class="field field-card" name="cartao_bandeira" required>
            <option value="" disabled selected>Selecione...</option>
            <c:forEach items="${bandeiras}" var="bandeira">
              <option value="${bandeira.nome}">${bandeira.nome}</option>
            </c:forEach>
          </select>
        </div>
        <div>
          <label class="lbl">Número do cartão *</label>
          <input class="field field-card cartao-numero" type="text" name="cartao_numero" placeholder="0000 0000 0000 0000" maxlength="19" required />
        </div>
        <div>
          <label class="lbl">Nome impresso no cartão *</label>
          <input class="field field-card" type="text" name="cartao_titular" placeholder="Nome idêntico ao cartão" required />
        </div>
        <div>
          <label class="lbl">Validade *</label>
          <input class="field field-card cartao-validade" type="text" name="cartao_validade" placeholder="MM/AA" maxlength="5" required />
        </div>
        <div>
          <label class="lbl">Código de Segurança (CVV) *</label>
          <div style="position: relative;">
            <input class="field field-card" type="password" name="cartao_cvv" maxlength="3" placeholder="123" required style="padding-right: 40px;" />
            <i class="fa-regular fa-eye toggle-password" style="position: absolute; right: 15px; top: 50%; transform: translateY(-50%); cursor: pointer; color: #888;"></i>
          </div>
        </div>
      </div>

      <div class="mt-6 row gap-3" style="justify-content:flex-end">
        <button type="button" class="btn" onclick=".modal.hide()">Cancelar</button>
        <button type="submit" class="btn btn-leaf">Salvar Cartão</button>
      </div>
    </form>
  </div>
</div>

<div id="modalEndereco" class="modal">
  <div class="modal-content" style="max-width: 800px; padding: 2rem;">
    <h3 style="margin-bottom: 1.5rem;">Endereço</h3>
    <form id="formEnd" action="${pageContext.request.contextPath}/cliente/adicionar_endereco" method="post">
      <input type="hidden" name="cliente_id" value="${cliente.id}" />
        <input type="hidden" name="origin" value="checkout" />
      
      <div class="grid grid-3" style="gap:1.25rem; margin-bottom: 1.25rem;">       
        <div>
          <label class="lbl">CEP *</label>
          <input class="field field-card cep-input" type="text" name="cep" placeholder="00000-000" required maxlength="9" value="${end.cep}">
        </div>
        <div>
          <label class="lbl">Frase de Identificação *</label>
          <input class="field field-card" type="text" name="frase_identificacao" placeholder="Ex: Casa, Trabalho, Praia" required maxlength="100" value="${end.fraseIdentificacao}" />
        </div>
        <div>
          <label class="lbl">Tipo de Endereço *</label>
          <select class="field field-card" name="tipo_endereco" required>
            <option value="Entrega" ${end.tipoEndereco == 'Entrega' ? 'selected' : ''}>Entrega</option>
            <option value="Cobrança" ${end.tipoEndereco == 'Cobrança' ? 'selected' : ''}>Cobrança</option>
            <option value="Ambos" ${empty end.tipoEndereco || end.tipoEndereco == 'Ambos' ? 'selected' : ''}>Ambos</option>
          </select>
        </div>
      </div>

      <div class="grid grid-3" style="gap:1.25rem">
        <div>
          <label class="lbl">Tipo Logradouro *</label>
          <select class="field field-card" name="tipo_logradouro" required>
            <option value="" disabled ${empty end.tipoLogradouro ? 'selected' : ''}>Selecione</option>
            <option value="Rua" ${end.tipoLogradouro == 'Rua' ? 'selected' : ''}>Rua</option>
            <option value="Avenida" ${end.tipoLogradouro == 'Avenida' ? 'selected' : ''}>Avenida</option>
            <option value="Estrada" ${end.tipoLogradouro == 'Estrada' ? 'selected' : ''}>Estrada</option>
            <option value="Praça" ${end.tipoLogradouro == 'Praça' ? 'selected' : ''}>Praça</option>
            <option value="Viela" ${end.tipoLogradouro == 'Viela' ? 'selected' : ''}>Viela</option>
            <option value="Rodovia" ${end.tipoLogradouro == 'Rodovia' ? 'selected' : ''}>Rodovia</option>
          </select>
        </div>
        <div>
          <label class="lbl">Logradouro *</label>
          <input class="field field-card logradouro-input" type="text" name="logradouro" placeholder="Ex: das Palmeiras" required value="${end.logradouro}" />
        </div>      
        <div>
          <label class="lbl">Número *</label>
          <input class="field field-card numero-input" type="text" name="numero" placeholder="123" required value="${end.numero}" />
        </div>
      </div>

      <div class="grid grid-3 mt-4" style="gap:1.25rem">
        <div>
          <label class="lbl">Tipo Residência *</label>
          <select class="field field-card" name="tipo_residencia" required>
            <option value="" disabled ${empty end.tipoResidencia ? 'selected' : ''}>Selecione</option>
            <option value="Casa" ${end.tipoResidencia == 'Casa' ? 'selected' : ''}>Casa</option>
            <option value="Apartamento" ${end.tipoResidencia == 'Apartamento' ? 'selected' : ''}>Apartamento</option>
            <option value="Sobrado" ${end.tipoResidencia == 'Sobrado' ? 'selected' : ''}>Sobrado</option>
            <option value="Chalé" ${end.tipoResidencia == 'Chalé' ? 'selected' : ''}>Chalé</option>
            <option value="Outro" ${end.tipoResidencia == 'Outro' ? 'selected' : ''}>Outro</option>
          </select>
        </div>
        <div>
          <label class="lbl">Complemento</label>
          <input class="field field-card" type="text" name="complemento" placeholder="Apto, Bloco, etc." value="${end.complemento}" />
        </div>
        <div>
          <label class="lbl">Bairro *</label>
          <input class="field field-card bairro-input" type="text" name="bairro" placeholder="Bairro" required value="${end.bairro}" />
        </div>
      </div>

      <div class="grid grid-3 mt-4" style="gap:1.25rem"> 
        <div>
          <label class="lbl">Cidade *</label>
          <input class="field field-card cidade-input" type="text" name="cidade" placeholder="Cidade" required value="${end.cidade}" />
        </div>
        <div>
          <label class="lbl">Estado *</label>
          <select class="field field-card estado-input" name="estado" required>
            <option value="" disabled ${empty end.estado ? 'selected' : ''}>Selecione a UF</option>
            <option value="AC" ${end.estado == 'AC' ? 'selected' : ''}>Acre (AC)</option>
            <option value="AL" ${end.estado == 'AL' ? 'selected' : ''}>Alagoas (AL)</option>
            <option value="AP" ${end.estado == 'AP' ? 'selected' : ''}>Amapá (AP)</option>
            <option value="AM" ${end.estado == 'AM' ? 'selected' : ''}>Amazonas (AM)</option>
            <option value="BA" ${end.estado == 'BA' ? 'selected' : ''}>Bahia (BA)</option>
            <option value="CE" ${end.estado == 'CE' ? 'selected' : ''}>Ceará (CE)</option>
            <option value="DF" ${end.estado == 'DF' ? 'selected' : ''}>Distrito Federal (DF)</option>
            <option value="ES" ${end.estado == 'ES' ? 'selected' : ''}>Espírito Santo (ES)</option>
            <option value="GO" ${end.estado == 'GO' ? 'selected' : ''}>Goiás (GO)</option>
            <option value="MA" ${end.estado == 'MA' ? 'selected' : ''}>Maranhão (MA)</option>
            <option value="MT" ${end.estado == 'MT' ? 'selected' : ''}>Mato Grosso (MT)</option>
            <option value="MS" ${end.estado == 'MS' ? 'selected' : ''}>Mato Grosso do Sul (MS)</option>
            <option value="MG" ${end.estado == 'MG' ? 'selected' : ''}>Minas Gerais (MG)</option>
            <option value="PA" ${end.estado == 'PA' ? 'selected' : ''}>Pará (PA)</option>
            <option value="PB" ${end.estado == 'PB' ? 'selected' : ''}>Paraíba (PB)</option>
            <option value="PR" ${end.estado == 'PR' ? 'selected' : ''}>Paraná (PR)</option>
            <option value="PE" ${end.estado == 'PE' ? 'selected' : ''}>Pernambuco (PE)</option>
            <option value="PI" ${end.estado == 'PI' ? 'selected' : ''}>Piauí (PI)</option>
            <option value="RJ" ${end.estado == 'RJ' ? 'selected' : ''}>Rio de Janeiro (RJ)</option>
            <option value="RN" ${end.estado == 'RN' ? 'selected' : ''}>Rio Grande do Norte (RN)</option>
            <option value="RS" ${end.estado == 'RS' ? 'selected' : ''}>Rio Grande do Sul (RS)</option>
            <option value="RO" ${end.estado == 'RO' ? 'selected' : ''}>Rondônia (RO)</option>
            <option value="RR" ${end.estado == 'RR' ? 'selected' : ''}>Roraima (RR)</option>
            <option value="SC" ${end.estado == 'SC' ? 'selected' : ''}>Santa Catarina (SC)</option>
            <option value="SP" ${end.estado == 'SP' ? 'selected' : ''}>São Paulo (SP)</option>
            <option value="SE" ${end.estado == 'SE' ? 'selected' : ''}>Sergipe (SE)</option>
            <option value="TO" ${end.estado == 'TO' ? 'selected' : ''}>Tocantins (TO)</option>
          </select>
        </div>
        <div>
          <label class="lbl">País *</label>
          <select class="field field-card" name="pais" required>
            <option value="Brasil" ${end.pais == 'Brasil' || empty end.pais ? 'selected' : ''}>Brasil</option>
            <option value="Paraguai" ${end.pais == 'Paraguai' ? 'selected' : ''}>Paraguai</option>
            <option value="Argentina" ${end.pais == 'Argentina' ? 'selected' : ''}>Argentina</option>
          </select>
        </div>
      </div>

      <div class="grid mt-4" style="gap:1.25rem">
        <div>
          <label class="lbl">Observações</label>
          <input class="field field-card" type="text" name="observacoes" placeholder="Informações adicionais para entrega" value="${end.observacoes}" />
        </div>
      </div>

      <div class="mt-6 row gap-3" style="justify-content:flex-end">
        <button type="button" class="btn" onclick="$('.modal').hide()">Cancelar</button>
        <button type="submit" class="btn btn-leaf">Salvar Endereço</button>
      </div>
    </form>
  </div>
</div>


<div id="chat-fab"></div>
<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
window.recalcularResumoCheckout = function(novoFreteNum) {
    var subtotal = parseFloat($('#summarySubtotalText').attr('data-subtotal')) || 0;
    
    var frete = 0;
    if (novoFreteNum !== undefined && !isNaN(novoFreteNum)) {
        frete = parseFloat(novoFreteNum);
        $('#summaryFreteText').attr('data-frete', frete);
    } else {
        frete = parseFloat($('#summaryFreteText').attr('data-frete')) || 0;
    }
    
    var option = $('#selectCupomPromocional').find('option:selected');
    var cupomCodigo = option.val();
    var desconto = 0;
    
    if (cupomCodigo && $('#linhaDesconto').is(':visible')) {
        var valor = parseFloat(option.data('valor')) || 0;
        var tipo = option.data('tipo');
        
        if (tipo === 'PORCENTAGEM') {
            desconto = subtotal * (valor / 100);
        } else {
            desconto = valor;
        }
        if (desconto > subtotal) {
            desconto = subtotal;
        }
        $('#valorDescontoTexto').text('- R$ ' + desconto.toLocaleString('pt-BR', {minimumFractionDigits: 2, maximumFractionDigits: 2}));
    } else {
        $('#linhaDesconto').hide();
    }
    
    var valorLivroAbatido = Math.max(0, subtotal - desconto);
    var totalComFrete = valorLivroAbatido + frete;
    
    $('#summaryTotalText').text('R$ ' + totalComFrete.toLocaleString('pt-BR', {minimumFractionDigits: 2, maximumFractionDigits: 2}));
};
</script>
<script src="${pageContext.request.contextPath}/js/app.js?v=7"></script>

<script>
$(document).ready(function() {
  $('input[name^="valorCartao_"]').on('input focus', function() {
      const id = $(this).attr('name').split('_')[1];
      if ($(this).val() !== '') {
          $('input[name="cartoesSelecionados"][value="'+id+'"]').prop('checked', true);
      } else {
          $('input[name="cartoesSelecionados"][value="'+id+'"]').prop('checked', false);
      }
  });

  $('#btnAplicarCupom').click(function() {
    const option = $('#selectCupomPromocional').find('option:selected');
    if (!option.val()) {
      $('#linhaDesconto').hide();
      window.recalcularResumoCheckout();
      return;
    }
    $('#linhaDesconto').show();
    window.recalcularResumoCheckout();
  });

  $('#btnConfirmarCupomTroca').click(function() {
    const option = $('#selectCupomTrocaModal').find('option:selected');
    const codigo = option.val();
    if(!codigo) return;
    const valor = parseFloat(option.data('valor'));
    
    if ($('#row_cupom_' + codigo).length > 0) {
        alert('Este cupom já foi adicionado!');
        return;
    }
    
    const formattedValue = valor.toLocaleString('pt-BR', {minimumFractionDigits: 2, maximumFractionDigits: 2});
    const html = `
      <div class="pay-row" id="row_cupom_` + codigo + `">
        <div class="row gap-3">
          <div class="brandbox" style="background-color: var(--leaf); color: white; padding: 0 15px;">Cupom</div>
          <div>
            <p class="small" style="font-weight:500">` + codigo + `</p>
            <p class="xsmall muted">Saldo: R$ ` + formattedValue + `</p>
          </div>
        </div>
        <div class="row gap-4">
          <input type="checkbox" name="cuponsTrocaSelecionados" value="` + codigo + `" style="accent-color: var(--leaf);" checked />
          <input type="number" class="field" name="valorCupomTroca_` + codigo + `" style="width: 100px; padding: 0.25rem;" value="` + valor.toFixed(2) + `" step="0.01" max="` + valor.toFixed(2) + `" />
        </div>
      </div>
    `;
    
    $('#botoesAdicionarPagamento').before(html);
    $('#modalCupomTroca').hide();
    $('#selectCupomTrocaModal').val('');
  });

  $('#btnConfirmarCompra').click(function(e) {
    e.preventDefault();
    
    const textTotal = $('#summaryTotalText').text().replace('R$ ', '').replace(/\./g, '').replace(',', '.');
    const totalAPagar = parseFloat(textTotal);
    
    let somaCartoes = 0;
    let cartoesMenorQue10 = false;
    $('input[name="cartoesSelecionados"]:checked').each(function() {
        const id = $(this).val();
        let val = parseFloat($('input[name="valorCartao_' + id + '"]').val());
        if (isNaN(val)) val = 0;
        somaCartoes += val;
        if (val < 10) cartoesMenorQue10 = true;
    });
    
    let somaCupons = 0;
    let todosCuponsEsgotados = true;
    let valoresCupons = [];
    $('input[name="cuponsTrocaSelecionados"]:checked').each(function() {
        const id = $(this).val();
        const inputValor = $('input[name="valorCupomTroca_' + id + '"]');
        let val = parseFloat(inputValor.val());
        if (isNaN(val)) val = 0;
        let max = parseFloat(inputValor.attr('max'));
        
        somaCupons += val;
        valoresCupons.push(val);
        
        if (val < max && val < totalAPagar) todosCuponsEsgotados = false;
    });
    
    const somaTotal = somaCartoes + somaCupons;
    
    if (somaTotal < totalAPagar - 0.01) {
        alert("ERRO: O valor distribuído nos pagamentos (R$ " + somaTotal.toFixed(2).replace('.',',') + ") é inferior ao total da compra (R$ " + totalAPagar.toFixed(2).replace('.',',') + ").");
        return;
    }
    
    if (somaTotal > totalAPagar + 0.01) {
        if (somaCartoes > 0) {
             alert("ERRO: O valor distribuído (R$ " + somaTotal.toFixed(2).replace('.',',') + ") não pode ultrapassar o total da compra (R$ " + totalAPagar.toFixed(2).replace('.',',') + ") quando cartões de crédito são utilizados.");
             return;
        } else {
             let menorCupom = Math.min(...valoresCupons);
             if (somaCupons - menorCupom >= totalAPagar - 0.01) {
                 alert("ERRO: Você aplicou cupons de troca desnecessários. Há cupons na sua seleção que se fossem removidos não fariam falta para cobrir o total desta compra.");
                 return;
             }
             
             let diferenca = somaTotal - totalAPagar;
             alert("Sucesso! Como o valor dos cupons de troca superou a compra, um novo cupom de troca no valor de R$ " + diferenca.toFixed(2).replace('.',',') + " será gerado para você como troco!");
        }
    }
    
    const temCupomPromocional = $('#linhaDesconto').is(':visible') && $('#selectCupomPromocional').val() !== '';

    if (cartoesMenorQue10) {
        if (somaCupons === 0 && !temCupomPromocional) {
            alert("O valor mínimo para pagamento em cartão de crédito é R$ 10,00 por cartão.");
            return;
        } else if (somaCupons > 0 && !todosCuponsEsgotados) {
            alert("Ao combinar cupons e cartões, é obrigatório utilizar o valor máximo do cupom de troca antes de permitir um valor no cartão inferior a R$ 10,00.");
            return;
        }
    }
    
    const enderecoId = $('input[name="enderecoId"]:checked').val();
    if (!enderecoId) {
        alert("Por favor, selecione um endereço de entrega.");
        return;
    }

    var postData = {
        enderecoId: enderecoId,
        cupomPromocional: $('#selectCupomPromocional').val()
    };
    var cartoesArr = [];
    $('input[name="cartoesSelecionados"]:checked').each(function() {
        var cid = $(this).val();
        cartoesArr.push(cid);
        postData['valorCartao_' + cid] = $('input[name="valorCartao_' + cid + '"]').val();
    });
    if (cartoesArr.length > 0) {
        postData['cartoesSelecionados'] = cartoesArr;
    }

    var cuponsArr = [];
    $('input[name="cuponsTrocaSelecionados"]:checked').each(function() {
        var ccod = $(this).val();
        cuponsArr.push(ccod);
    });
    if (cuponsArr.length > 0) {
        postData['cuponsTrocaSelecionados'] = cuponsArr;
    }

    if ($('#simularReprovacaoPagamento').is(':checked') || window.simularReprovacao === true) {
        postData['reprovarPagamento'] = 'true';
    }

    $.ajax({
        url: "${pageContext.request.contextPath}/cliente/checkout",
        type: "POST",
        data: postData,
        traditional: true,
        success: function(resp) {
            var data = resp;
            if (typeof resp === 'string') {
                try {
                    data = JSON.parse(resp);
                } catch(e) {}
            }
            if (data && data.status === "REPROVADA") {
                alert(data.mensagem || "Compra reprovada pela operadora de cartão de crédito.");
            }
            window.location.href = "${pageContext.request.contextPath}/cliente/pedidos";
        },
        error: function(xhr) {
            alert("Erro ao finalizar pedido: " + xhr.responseText);
        }
    });
  });
});

function preencherValorMaximoCartao(id) {
    const textTotal = $('#summaryTotalText').text().replace('R$ ', '').replace(/\./g, '').replace(',', '.');
    const totalAPagar = parseFloat(textTotal);
    
    let somaOutrosCartoes = 0;
    $('input[name="cartoesSelecionados"]:checked').each(function() {
        const outroId = $(this).val();
        if (outroId != id) {
            let val = parseFloat($('input[name="valorCartao_' + outroId + '"]').val());
            if (!isNaN(val)) somaOutrosCartoes += val;
        }
    });
    
    let somaCupons = 0;
    $('input[name="cuponsTrocaSelecionados"]:checked').each(function() {
        const outroId = $(this).val();
        let val = parseFloat($('input[name="valorCupomTroca_' + outroId + '"]').val());
        if (!isNaN(val)) somaCupons += val;
    });
    
    const temCupomPromocional = $('#linhaDesconto').is(':visible') && $('#selectCupomPromocional').val() !== '';
    let restante = totalAPagar - somaOutrosCartoes - somaCupons;
    
    if (restante <= 0) {
        restante = 0;
        alert("O valor total já foi distribuído nos outros meios de pagamento.");
    } else if (restante < 10 && somaCupons === 0 && !temCupomPromocional) {
        alert("O valor restante a pagar é menor que R$ 10,00 e nenhum cupom foi aplicado. Por regra, o valor mínimo em cartão é R$ 10,00.");
        restante = 0;
    }
    
    if (restante > 0) {
        $('input[name="cartoesSelecionados"][value="'+id+'"]').prop('checked', true);
        $('input[name="valorCartao_'+id+'"]').val(restante.toFixed(2));
    } else {
        $('input[name="cartoesSelecionados"][value="'+id+'"]').prop('checked', false);
        $('input[name="valorCartao_'+id+'"]').val('');
    }
}
</script>



</body>
</html>

