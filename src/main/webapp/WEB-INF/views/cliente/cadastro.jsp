<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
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
          <input class="field field-card" type="text" id="nome" name="nome" placeholder="Seu nome completo" required />
        </div>
        <div>
          <label class="lbl" for="email">E-mail *</label>
          <input class="field field-card" type="email" id="email" name="email" placeholder="exemplo@email.com" required />
        </div>
        <div>
          <label class="lbl" for="cpf">CPF *</label>
          <input class="field field-card" type="text" id="cpf" name="cpf" placeholder="000.000.000-00" required / maxlength="14">
        </div>
        <div>
          <label class="lbl" for="telefone">Telefone / WhatsApp *</label>
          <input class="field field-card" type="tel" id="telefone" name="telefone" placeholder="(00) 00000-0000" required / maxlength="15">
        </div>
        <div>
          <label class="lbl" for="nascimento">Data de nascimento *</label>
          <input class="field field-card" type="date" id="nascimento" name="nascimento" required />
        </div>
        <div>
          <label class="lbl" for="genero">Gênero</label>
          <select class="field field-card" id="genero" name="genero" required>
            <option value="" disabled selected>Selecione uma opção</option>
            <option value="Feminino">Feminino</option>
            <option value="Masculino">Masculino</option>
            <option value="NaoInformar">Prefiro não informar</option>
          </select>
        </div>
        <div>
          <label class="lbl" for="senha">Senha *</label>
          <div style="position: relative;">
            <input class="field field-card" type="password" id="senha" name="senha" placeholder="Mínimo 8 caracteres" required style="padding-right: 40px;" />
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
        <div class="endereco-item mt-6" style="padding-bottom: 20px; border-bottom: 1px solid #ddd; margin-bottom: 20px;">
          <div style="text-align: right; margin-bottom: 15px;"><a class="btn-remove-endereco" style="color: #a93226; text-decoration: underline; cursor: pointer; font-size: 0.9rem; display: none;">Remover endereço</a></div>
          
          <div class="grid grid-3" style="gap:1.25rem">
            <div>
              <label class="lbl">Tipo Residência *</label>
              <select class="field field-card" name="tipo_residencia" required>
                <option value="" disabled selected>Selecione</option>
                <option value="Casa">Casa</option>
                <option value="Apartamento">Apartamento</option>
                <option value="Sobrado">Sobrado</option>
                <option value="Chalé">Chalé</option>
                <option value="Outro">Outro</option>
              </select>
            </div>
            <div>
              <label class="lbl">Tipo Logradouro *</label>
              <select class="field field-card" name="tipo_logradouro" required>
                <option value="" disabled selected>Selecione</option>
                <option value="Rua">Rua</option>
                <option value="Avenida">Avenida</option>
                <option value="Estrada">Estrada</option>
                <option value="Praça">Praça</option>
                <option value="Viela">Viela</option>
                <option value="Rodovia">Rodovia</option>
              </select>
            </div>
            <div>
              <label class="lbl">CEP *</label>
              <input class="field field-card cep-input" type="text" name="cep" placeholder="00000-000" required maxlength="9">
            </div>
          </div>

          <div class="grid grid-3 mt-4" style="gap:1.25rem">
            <div style="grid-column: span 2;">
              <label class="lbl">Logradouro *</label>
              <input class="field field-card logradouro-input" type="text" name="logradouro" placeholder="Ex: das Palmeiras" required />
            </div>
            <div>
              <label class="lbl">Número *</label>
              <input class="field field-card numero-input" type="text" name="numero" placeholder="123" required />
            </div>
          </div>

          <div class="grid grid-3 mt-4" style="gap:1.25rem">
            <div>
              <label class="lbl">Complemento</label>
              <input class="field field-card" type="text" name="complemento" placeholder="Apto, Bloco, etc." />
            </div>
            <div>
              <label class="lbl">Bairro *</label>
              <input class="field field-card bairro-input" type="text" name="bairro" placeholder="Bairro" required />
            </div>
            <div>
              <label class="lbl">Cidade *</label>
              <input class="field field-card cidade-input" type="text" name="cidade" placeholder="Cidade" required />
            </div>
          </div>

          <div class="grid grid-2 mt-4" style="gap:1.25rem">
            <div>
              <label class="lbl">Estado *</label>
              <select class="field field-card estado-input" name="estado" required>
                <option value="" disabled selected>Selecione a UF</option>
                <option value="AC">Acre (AC)</option>
                <option value="AL">Alagoas (AL)</option>
                <option value="AP">Amapá (AP)</option>
                <option value="AM">Amazonas (AM)</option>
                <option value="BA">Bahia (BA)</option>
                <option value="CE">Ceará (CE)</option>
                <option value="DF">Distrito Federal (DF)</option>
                <option value="ES">Espírito Santo (ES)</option>
                <option value="GO">Goiás (GO)</option>
                <option value="MA">Maranhão (MA)</option>
                <option value="MT">Mato Grosso (MT)</option>
                <option value="MS">Mato Grosso do Sul (MS)</option>
                <option value="MG">Minas Gerais (MG)</option>
                <option value="PA">Pará (PA)</option>
                <option value="PB">Paraíba (PB)</option>
                <option value="PR">Paraná (PR)</option>
                <option value="PE">Pernambuco (PE)</option>
                <option value="PI">Piauí (PI)</option>
                <option value="RJ">Rio de Janeiro (RJ)</option>
                <option value="RN">Rio Grande do Norte (RN)</option>
                <option value="RS">Rio Grande do Sul (RS)</option>
                <option value="RO">Rondônia (RO)</option>
                <option value="RR">Roraima (RR)</option>
                <option value="SC">Santa Catarina (SC)</option>
                <option value="SP">São Paulo (SP)</option>
                <option value="SE">Sergipe (SE)</option>
                <option value="TO">Tocantins (TO)</option>
              </select>
            </div>
          </div>
        </div>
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
        <div class="cartao-item mt-6" style="padding-bottom: 20px; border-bottom: 1px solid #ddd; margin-bottom: 20px;">
          <div style="text-align: right; margin-bottom: 15px;">
            <a class="btn-remove-cartao" style="color: #a93226; text-decoration: underline; cursor: pointer; font-size: 0.9rem; display: none;">Remover cartão</a>
          </div>
          <div class="grid grid-2" style="gap:1.25rem">
            <div>
              <label class="lbl">Bandeira *</label>
              <select class="field field-card" name="cartao_bandeira" required>
                <option value="">Selecione...</option>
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
        </div>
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
  
  $('#telefone').on('input', function(e) {
      let v = e.target.value.replace(/\D/g, "");
      v = v.replace(/^(\d{2})(\d)/g, "($1) $2");
      v = v.replace(/(\d)(\d{4})$/, "$1-$2");
      e.target.value = v;
  });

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
          if ($('.cartao-item').length > 1 && $('.cartao-item:first').find('.badge-principal').length === 0) {
              $('.cartao-item:first').prepend('<div class="badge-principal" style="background-color: #f1c40f; color: #333; padding: 5px 10px; border-radius: 4px; display: inline-block; margin-bottom: 15px; font-size: 0.85rem; font-weight: bold;">⭐ Cartão Principal</div>');
          }
      }
  });

  $(document).on('click', '.btn-remove-cartao', function() {
      $(this).closest('.cartao-item').remove();
      $('#btn-add-cartao').show();
      if ($('.cartao-item').length === 1) {
          $('.cartao-item:first').find('.badge-principal').remove();
      }
  });

  $(document).on('blur', '.cep-input', function() {
      var $item = $(this).closest('.endereco-item');
      var cep = $(this).val().replace(/\D/g, '');
      if (cep.length === 8) {
          $.getJSON("https://viacep.com.br/ws/" + cep + "/json/?callback=?", function(dados) {
              if (!("erro" in dados)) {
                  $item.find(".logradouro-input").val(dados.logradouro);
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
          if ($('.endereco-item').length > 1 && $('.endereco-item:first').find('.badge-principal').length === 0) {
              $('.endereco-item:first').prepend('<div class="badge-principal" style="background-color: #f1c40f; color: #333; padding: 5px 10px; border-radius: 4px; display: inline-block; margin-bottom: 15px; font-size: 0.85rem; font-weight: bold;">⭐ Endereço Principal</div>');
          }
      }
  });

  $(document).on('click', '.btn-remove-endereco', function() {
      $(this).closest('.endereco-item').remove();
      $('#btn-add-endereco').show();
      if ($('.endereco-item').length === 1) {
          $('.endereco-item:first').find('.badge-principal').remove();
      }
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
});
</script>


</body>
</html>