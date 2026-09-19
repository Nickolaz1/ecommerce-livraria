<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!doctype html>
<html lang="pt-BR">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Cadastro — Livraria Raízes</title>
  <meta name="description" content="Cadastre-se na Livraria Raízes e tenha acesso a ofertas exclusivas." />
  <link rel="preconnect" href="https://fonts.googleapis.com" />
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap-md">
  <form id="form-cadastro" action="${pageContext.request.contextPath}/cliente/salvar" method="POST">
    <div class="between wrapflex" style="align-items:flex-end">
      <div>
        <h1 class="page-title">Criar Conta</h1>
        <p class="page-sub">Preencha seus dados para começar a comprar na Livraria Raízes.</p>
      </div>
      <div class="small muted">
        Já tem uma conta? <a href="${pageContext.request.contextPath}/cliente/catalogo" class="link-leaf">Entrar</a>
      </div>
    </div>

    <c:if test="${not empty erro}">
      <div style="background-color: #f8d7da; color: #721c24; padding: 15px; border-radius: 4px; margin-top: 20px; border: 1px solid #f5c6cb;">
        <strong>Atenção!</strong> ${erro}
      </div>
    </c:if>

    <!-- Dados Pessoais e Acesso -->
    <section class="card section mt-12">
      <h2 class="serif" style="font-size:1.25rem">Dados Pessoais e Acesso</h2>
      
      <div class="grid grid-2 mt-6" style="gap:1.25rem">
        <div>
          <label class="lbl" for="nome">Nome completo *</label>
          <input class="field field-card" type="text" id="nome" name="nome" placeholder="Seu nome completo" required value="${clienteRetorno.nome}" />
        </div>
        <div>
          <label class="lbl" for="email">E-mail *</label>
          <input class="field field-card" type="email" id="email" name="email" placeholder="exemplo@email.com" required value="${clienteRetorno.email}" />
        </div>
        <div>
          <label class="lbl" for="cpf">CPF *</label>
          <input class="field field-card" type="text" id="cpf" name="cpf" placeholder="000.000.000-00" required maxlength="14" value="${clienteRetorno.cpf}" />
        </div>
        <div style="grid-column: span 1;">
          <div style="display: flex; gap: 0.5rem;">
            <div style="flex: 1;">
              <label class="lbl">Tipo *</label>
              <select id="tipo_telefone" class="field field-card" name="tipo_telefone" required>
                <option value="" disabled ${empty clienteRetorno.tipoTelefone ? 'selected' : ''}>Tipo</option>
                <option value="Celular" ${clienteRetorno.tipoTelefone == 'Celular' ? 'selected' : ''}>Celular</option>
                <option value="Fixo" ${clienteRetorno.tipoTelefone == 'Fixo' ? 'selected' : ''}>Fixo</option>
              </select>
            </div>
            <div style="width: 60px;">
              <label class="lbl">DDD *</label>
              <input class="field field-card" type="text" name="ddd" placeholder="DDD" required maxlength="3" value="${clienteRetorno.ddd}" />
            </div>
            <div style="flex: 2;">
              <label class="lbl">Número *</label>
              <input id="telefone" class="field field-card" type="tel" name="numero_telefone" placeholder="00000-0000" required maxlength="10" value="${clienteRetorno.numeroTelefone}" />
            </div>
          </div>
        </div>
        <div>
          <label class="lbl" for="nascimento">Data de nascimento *</label>
          <input class="field field-card" type="date" id="nascimento" name="nascimento" required value="<fmt:formatDate value="${clienteRetorno.dataNascimento}" pattern="yyyy-MM-dd" />" />
        </div>
        <div>
          <label class="lbl" for="genero">Gênero</label>
          <select class="field field-card" id="genero" name="genero" required>
            <option value="" disabled ${empty clienteRetorno.genero ? 'selected' : ''}>Selecione uma opção</option>
            <option value="Feminino" ${clienteRetorno.genero == 'Feminino' ? 'selected' : ''}>Feminino</option>
            <option value="Masculino" ${clienteRetorno.genero == 'Masculino' ? 'selected' : ''}>Masculino</option>
            <option value="Nao Informar" ${clienteRetorno.genero == 'Nao Informar' ? 'selected' : ''}>Prefiro não informar</option>
          </select>
        </div>
        <div>
          <label class="lbl" for="senha">Senha *</label>
          <div style="position: relative;">
            <input class="field field-card" type="password" id="senha" name="senha" placeholder="Mínimo 8 caracteres" required pattern="(?=.*[a-z])(?=.*[A-Z])(?=.*[^a-zA-Z0-9]).{8,}" title="A senha deve conter no mínimo 8 caracteres, uma letra maiúscula, uma minúscula e um caractere especial" style="padding-right: 40px;" />
            <i class="fa-regular fa-eye toggle-password" style="position: absolute; right: 15px; top: 50%; transform: translateY(-50%); cursor: pointer; color: #888;"></i>
          </div>
        </div>
        <div>
          <label class="lbl" for="confirma_senha">Confirmar senha *</label>
          <div style="position: relative;">
            <input class="field field-card" type="password" id="confirma_senha" name="confirma_senha" placeholder="Repita sua senha" required style="padding-right: 40px;" />
            <i class="fa-regular fa-eye toggle-password" style="position: absolute; right: 15px; top: 50%; transform: translateY(-50%); cursor: pointer; color: #888;"></i>
          </div>
        </div>
      </div>
    </section>

    <!-- Endereços (Até 5) -->
    <section class="card section" id="enderecos-section">
      <div class="between">
        <h2 class="serif" style="font-size:1.25rem">Endereços</h2>
        <span class="small muted">Até 5 endereços</span>
      </div>

            <div id="enderecos-container">
        <c:set var="hasEnds" value="${not empty clienteRetorno.enderecos}" />
        <c:set var="loopEnds" value="${hasEnds ? clienteRetorno.enderecos : [null]}" />
        
        <c:forEach var="end" items="${loopEnds}" varStatus="status">
          <div class="endereco-item mt-6" style="padding-bottom: 20px; border-bottom: 1px solid #ddd; margin-bottom: 20px;">
            <div style="text-align: right; margin-bottom: 15px;"><a class="btn-remove-endereco" style="color: #a93226; text-decoration: underline; cursor: pointer; font-size: 0.9rem; display: ${status.first && !hasEnds ? 'none' : 'inline'};">Remover endereço</a></div>
            
            <c:if test="${status.first}">
              <span class="badge-principal" style="color: #f59e0b; font-weight: 700; display: none; margin-bottom: 10px;">⭐ Principal</span>
            </c:if>

            <div class="grid grid-2" style="gap:1.25rem; margin-bottom: 1.25rem;">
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
                <label class="lbl">CEP *</label>
                <input class="field field-card cep-input" type="text" name="cep" placeholder="00000-000" required maxlength="9" value="${end.cep}">
              </div>
            </div>

            <div class="grid grid-3 mt-4" style="gap:1.25rem">
              <div style="grid-column: span 2;">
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
                <label class="lbl">Complemento</label>
                <input class="field field-card" type="text" name="complemento" placeholder="Apto, Bloco, etc." value="${end.complemento}" />
              </div>
              <div>
                <label class="lbl">Bairro *</label>
                <input class="field field-card bairro-input" type="text" name="bairro" placeholder="Bairro" required value="${end.bairro}" />
              </div>
              <div>
                <label class="lbl">Cidade *</label>
                <input class="field field-card cidade-input" type="text" name="cidade" placeholder="Cidade" required value="${end.cidade}" />
              </div>
            </div>

            <div class="grid grid-2 mt-4" style="gap:1.25rem">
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
                <input class="field field-card" type="text" name="pais" value="${not empty end.pais ? end.pais : 'Brasil'}" required />
              </div>
            </div>
            <div class="grid mt-4" style="gap:1.25rem">
              <div>
                <label class="lbl">Observações</label>
                <input class="field field-card" type="text" name="observacoes" placeholder="Informações adicionais para entrega" value="${end.observacoes}" />
              </div>
            </div>
          </div>
        </c:forEach>
      </div>
      <div style="text-align: right; margin-top: 10px;">
        <button type="button" class="btn btn-leaf" id="btn-add-endereco">+ Adicionar Novo Endereço</button>
      </div>
    </section>

    <!-- Cartões de Crédito (Mín. 1) -->
    <section class="card section">
      <div class="between">
        <h2 class="serif" style="font-size:1.25rem">Cartões de Crédito</h2>
        <span class="small muted">Até 5 cartões</span>
      </div>

            <div id="cartoes-container">
        <c:set var="hasCartoes" value="${not empty clienteRetorno.cartoes}" />
        <c:set var="loopCartoes" value="${hasCartoes ? clienteRetorno.cartoes : [null]}" />
        
        <c:forEach var="cartao" items="${loopCartoes}" varStatus="status">
          <div class="cartao-item mt-6" style="padding-bottom: 20px; border-bottom: 1px solid #ddd; margin-bottom: 20px;">
            <div style="text-align: right; margin-bottom: 15px;">
              <a class="btn-remove-cartao" style="color: #a93226; text-decoration: underline; cursor: pointer; font-size: 0.9rem; display: ${status.first && !hasCartoes ? 'none' : 'inline'};">Remover cartão</a>
            </div>
            <c:if test="${status.first}">
              <span class="badge-principal" style="color: #f59e0b; font-weight: 700; display: none; margin-bottom: 10px;">⭐ Principal</span>
            </c:if>
            <div class="grid grid-2" style="gap:1.25rem">
              <div>
                <label class="lbl">Bandeira *</label>
                <select class="field field-card" name="cartao_bandeira" required>
                  <option value="">Selecione...</option>
                  <c:forEach items="${bandeiras}" var="bandeira">
                    <option value="${bandeira.nome}" ${cartao.bandeira.nome == bandeira.nome ? 'selected' : ''}>${bandeira.nome}</option>
                  </c:forEach>
                </select>
              </div>
              <div>
                <label class="lbl">Número do cartão *</label>
                <input class="field field-card cartao-numero" type="text" name="cartao_numero" placeholder="0000 0000 0000 0000" maxlength="19" required value="${cartao.numero}" />
              </div>
              <div>
                <label class="lbl">Nome impresso no cartão *</label>
                <input class="field field-card" type="text" name="cartao_titular" placeholder="Nome idêntico ao cartão" required value="${cartao.nomeImpresso}" />
              </div>
              <div>
                <label class="lbl">Validade *</label>
                <input class="field field-card cartao-validade" type="text" name="cartao_validade" placeholder="MM/AA" maxlength="5" required value="${cartao.validade}" />
              </div>
              <div>
                <label class="lbl">Código de Segurança (CVV) *</label>
                <div style="position: relative;">
                  <input class="field field-card" type="password" name="cartao_cvv" maxlength="3" placeholder="123" required style="padding-right: 40px;" value="${cartao.cvv}" />
                  <i class="fa-regular fa-eye toggle-password" style="position: absolute; right: 15px; top: 50%; transform: translateY(-50%); cursor: pointer; color: #888;"></i>
                </div>
              </div>
            </div>
          </div>
        </c:forEach>
      </div>
      <div style="text-align: right; margin-top: 10px;">
        <button type="button" class="btn btn-leaf" id="btn-add-cartao">+ Adicionar Novo Cartão</button>
      </div>
    </section>

    <!-- Ações de Envio -->
    <div class="row gap-3 mt-8" style="justify-content:flex-end">
      <a href="/" class="btn" style="text-align:center">Cancelar</a>
      <button type="submit" class="btn btn-leaf">Criar Minha Conta</button>
    </div>
  </form>
</main>

<div id="chat-fab"></div>
<div id="site-footer"></div>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>

<script>
$(document).ready(function() {
  $('#cpf').on('input', function(e) {
      let v = e.target.value.replace(/\D/g, "");
      v = v.replace(/(\d{3})(\d)/, "$1.$2");
      v = v.replace(/(\d{3})(\d)/, "$1.$2");
      v = v.replace(/(\d{3})(\d{1,2})$/, "$1-$2");
      e.target.value = v;
  });
  
  $(document).on('input', '.cep-input', function(e) {
      let v = e.target.value.replace(/\D/g, "");
      v = v.replace(/^(\d{5})(\d)/, "$1-$2");
      e.target.value = v;
  });
  

  function formatPhone() {
      let tipo = $('#tipo_telefone').val();
      let input = $('#telefone');
      let v = input.val().replace(/\D/g, "");
      
      if (tipo === 'Celular') {
          input.attr('maxlength', '10');
          v = v.substring(0, 9);
          if (v.length > 5) v = v.replace(/(\d{5})(\d)/, "$1-$2");
      } else if (tipo === 'Fixo') {
          input.attr('maxlength', '9');
          v = v.substring(0, 8);
          if (v.length > 4) v = v.replace(/(\d{4})(\d)/, "$1-$2");
      } else {
          input.attr('maxlength', '10');
      }
      
      input.val(v);
  }

  $('#telefone').on('input', function() { formatPhone(); });
  $('#tipo_telefone').on('change', function() { formatPhone(); });
  formatPhone();


  $(document).on('input', '.cartao-numero', function(e) {
      let v = e.target.value.replace(/\D/g, "");
      v = v.replace(/(\d{4})(?=\d)/g, "$1 ");
      e.target.value = v;
  });

  $(document).on('input', '.cartao-validade', function(e) {
      let v = e.target.value.replace(/\D/g, "");
      v = v.replace(/^(\d{2})(\d)/, "$1/$2");
      e.target.value = v;
  });

  var maxCartoes = 5;
  $('#btn-add-cartao').click(function() {
      var num = $('.cartao-item').length;
      if (num < maxCartoes) {
          var $clone = $('.cartao-item:first').clone();
          $clone.find('input').val('');
          $clone.find('select').prop('selectedIndex', 0);
          $clone.find('.btn-remove-cartao').show();
          $clone.find('.badge-principal').remove();
          $('#cartoes-container').append($clone);
          if (num + 1 >= maxCartoes) {
              $(this).hide();
          }
          updateBadges();
      }
  });

  $(document).on('click', '.btn-remove-cartao', function() {
      $(this).closest('.cartao-item').remove();
      $('#btn-add-cartao').show();
      updateBadges();
  });

  $(document).on('blur', '.cep-input', function() {
      var $item = $(this).closest('.endereco-item');
      var cep = $(this).val().replace(/\D/g, '');
      if (cep.length === 8) {
          $.getJSON("https://viacep.com.br/ws/" + cep + "/json/?callback=?", function(dados) {
              if (!("erro" in dados)) {
                  var logradouroCompleto = dados.logradouro || "";
                  var tipoEncontrado = "";
                  var nomeLogradouro = logradouroCompleto;

                  var primeiraPalavra = logradouroCompleto.split(" ")[0];
                  if (primeiraPalavra) {
                      $item.find("select[name='tipo_logradouro'] option").each(function() {
                          if (this.value && primeiraPalavra.toLowerCase() === this.value.toLowerCase()) {
                              tipoEncontrado = this.value;
                              nomeLogradouro = logradouroCompleto.substring(primeiraPalavra.length).trim();
                              return false;
                          }
                      });
                  }

                  if (tipoEncontrado) {
                      $item.find("select[name='tipo_logradouro']").val(tipoEncontrado);
                  }

                  $item.find(".logradouro-input").val(nomeLogradouro);
                  $item.find(".bairro-input").val(dados.bairro);
                  $item.find(".cidade-input").val(dados.localidade);
                  $item.find(".estado-input").val(dados.uf);
                  $item.find(".numero-input").focus();
              }
          });
      }
  });

  var maxEnderecos = 5;
  $('#btn-add-endereco').click(function() {
      var num = $('.endereco-item').length;
      if (num < maxEnderecos) {
          var $clone = $('.endereco-item:first').clone();
          $clone.find('input').val('');
          $clone.find('select').prop('selectedIndex', 0);
          $clone.find('.btn-remove-endereco').show();
          $clone.find('.badge-principal').remove();
          $('#enderecos-container').append($clone);
          if (num + 1 >= maxEnderecos) {
              $(this).hide();
          }
          updateBadges();
      }
  });

  $(document).on('click', '.btn-remove-endereco', function() {
      $(this).closest('.endereco-item').remove();
      $('#btn-add-endereco').show();
      updateBadges();
  });

  $(document).on('click', '.toggle-password', function() {
      var input = $(this).siblings('input');
      if (input.attr('type') === 'password') {
          input.attr('type', 'text');
          $(this).removeClass('fa-eye').addClass('fa-eye-slash');
      } else {
          input.attr('type', 'password');
          $(this).removeClass('fa-eye-slash').addClass('fa-eye');
      }
  });

  function updateBadges() {
      if ($('.endereco-item').length > 1) {
          $('.endereco-item:first').find('.badge-principal').css('display', 'block');
      } else {
          $('.endereco-item:first').find('.badge-principal').css('display', 'none');
      }
      
      if ($('.cartao-item').length > 1) {
          $('.cartao-item:first').find('.badge-principal').css('display', 'block');
      } else {
          $('.cartao-item:first').find('.badge-principal').css('display', 'none');
      }
  }
  updateBadges();
});
</script>


</body>
</html>