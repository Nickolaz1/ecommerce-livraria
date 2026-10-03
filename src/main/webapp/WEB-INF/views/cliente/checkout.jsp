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
                  <div class="brandbox">${car.bandeira.nome}</div>
                  <div><p class="small" style="font-weight:500">Final **** ${car.numero.substring(car.numero.length() - 4)}</p><p class="xsmall muted">Expira em ${car.validade}</p></div>
                </div>
                <div class="row gap-4">
                  <input type="checkbox" name="cartoesSelecionados" value="${car.id}" style="accent-color: var(--leaf);" />
                  <input type="number" class="field" name="valorCartao_${car.id}" style="width: 100px; padding: 0.25rem;" placeholder="Valor R$" step="0.01" />
                </div>
              </div>
          </c:forEach>
          <button class="btn-dashed">+ Adicionar Novo Cartão</button>
        </div>
      </section>

      <section style="margin-top:2.5rem">
        <p class="small" style="font-weight:500;margin-bottom:1rem">Cupom Promocional</p>
        <div class="row gap-2">
          <input class="field field-card" type="text" placeholder="CÓDIGO DO CUPOM" />
          <button class="btn btn-dark" style="padding:.5rem 1.5rem">Aplicar</button>
        </div>
      </section>
    </div>

        <div class="summary">
      <h4>Resumo da Sacola</h4>
      <c:forEach var="item" items="${sessionScope.carrinho.itens}">
          <div class="line"><span class="muted">${item.livro.titulo} (${item.quantidade}x)</span><span>R$ <fmt:formatNumber value="${item.subtotal}" pattern="#,##0.00" /></span></div>
      </c:forEach>
      <div class="line" style="border-top:1px solid var(--border);padding-top:1rem"><span class="muted">Subtotal</span><span>R$ <fmt:formatNumber value="${sessionScope.carrinho.total}" pattern="#,##0.00" /></span></div>
      <div class="line"><span class="muted">Frete</span><span class="frete-val">A calcular</span></div>
      <div class="total"><span>Total</span><span>R$ <fmt:formatNumber value="${sessionScope.carrinho.total}" pattern="#,##0.00" /></span></div>
      <div class="xsmall muted" style="margin-top:1rem;margin-bottom:2rem;">
        <p>Valores podem ser divididos em múltiplos cartões.</p>
      </div>
      <a class="btn btn-clay btn-lg" style="margin-top:2rem" href="${pageContext.request.contextPath}/cliente/pedidos">Confirmar Pagamento</a>
    </div>
  </div>
</main>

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
<script src="${pageContext.request.contextPath}/js/app.js?v=6"></script>
</body>
</html>
