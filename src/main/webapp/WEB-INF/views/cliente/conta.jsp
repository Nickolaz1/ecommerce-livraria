<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Minha Conta — Livraria Raízes</title>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="../css/estilo.css" />
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<style>
  .modal { display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.5); z-index: 1000; align-items: center; justify-content: center; }
  .modal-content { background: #fff; padding: 2rem; border-radius: 8px; width: 90%; max-width: 600px; max-height: 90vh; overflow-y: auto; }
</style>
</head>
<body>
<div id="site-header"></div>
<main class="wrap-md">
  <div class="between wrapflex" style="align-items:flex-end">
    <div>
      <h1 class="page-title">Minha Conta</h1>
      <p class="page-sub">Cadastre, altere, consulte e inative seus dados, preferências literárias, endereços e cartões.</p>
    </div>
    <div style="display:flex; gap: 10px; align-items: center; flex-wrap: wrap;">
      <form id="formSelecionarCliente" action="${pageContext.request.contextPath}/cliente/selecionar_ativo" method="post" style="display:flex; align-items:center; gap: 6px;">
        <label for="selectClienteAtivo" class="small muted" style="white-space:nowrap;">Cliente ativo:</label>
        <select id="selectClienteAtivo" name="clienteId" class="field field-card" style="width:auto; min-width:210px; padding: 0.45rem 0.75rem; font-size:0.8rem;" onchange="this.form.submit()">
          <c:forEach var="cli" items="${todosClientes}">
            <option value="${cli.id}" ${cli.id == cliente.id ? 'selected' : ''}>#${cli.id} — ${cli.nome}</option>
          </c:forEach>
        </select>
      </form>
      <button class="btn btn-warning" onclick="$('#modalSenha').css('display','flex')">Alterar Senha</button>
      <button class="btn btn-danger">Inativar Conta</button>
    </div>
  </div>

  <c:if test="${param.trocaCliente == 'ok'}">
    <div style="background-color: #d1fae5; color: #065f46; padding: 12px 16px; margin-top: 16px; border-radius: 6px; font-size: 0.875rem;">
      Cliente ativo alterado para <strong>${cliente.nome}</strong>. Todos os pedidos, preferências, cupons, trocas e o chatbot agora refletem este perfil.
    </div>
  </c:if>
  <c:if test="${param.prefSalva == 'ok'}">
    <div style="background-color: #d1fae5; color: #065f46; padding: 12px 16px; margin-top: 16px; border-radius: 6px; font-size: 0.875rem;">
      Preferências salvas com sucesso!
    </div>
  </c:if>

  <c:if test="${param.erro == 'true'}">
    <div style="background-color: #f8d7da; color: #721c24; padding: 15px; margin-top: 20px; border-radius: 5px;">
        ${param.msg != null ? param.msg : 'Ocorreu um erro ao atualizar os dados. Verifique as informações.'}
    </div>
  </c:if>

  <form class="section" action="${pageContext.request.contextPath}/cliente/alterar_dados" method="post">
    <input type="hidden" name="id" value="${cliente.id}" />
    <section class="card section mt-12">
      <h2 class="serif" style="font-size:1.25rem">Dados Pessoais</h2>
      <div class="grid grid-2 mt-6" style="gap:1.25rem">
        <div><label class="lbl">Nome completo</label><input class="field field-card" type="text" name="nome" value="${cliente.nome}" required /></div>
        <div><label class="lbl">E-mail</label><input class="field field-card" type="email" name="email" value="${cliente.email}" required /></div>
        <div><label class="lbl">CPF</label><input id="cpf" class="field field-card" type="text" value="${cliente.cpfFormatado}" disabled /></div>
        <div style="display:flex; gap:0.5rem">
          <div style="flex:1"><label class="lbl">Telefone</label><select id="tipo_telefone" name="tipo_telefone" class="field field-card"><option value="Celular" ${cliente.tipoTelefone == 'Celular'?'selected':''}>Celular</option><option value="Fixo" ${cliente.tipoTelefone == 'Fixo'?'selected':''}>Fixo</option></select></div>
          <div style="width:70px"><label class="lbl">DDD</label><input class="field field-card" type="text" name="ddd" value="${cliente.ddd}" required maxlength="3" /></div>
          <div style="flex:2"><label class="lbl">Número</label><input id="telefone" class="field field-card" type="text" name="numero_telefone" value="${cliente.numeroTelefone}" required maxlength="10" /></div>
        </div>
        <div><label class="lbl">Data de nascimento</label><input class="field field-card" type="date" name="nascimento" value="<fmt:formatDate value='${cliente.dataNascimento}' pattern='yyyy-MM-dd' />" required /></div>
        <div><label class="lbl">Gênero</label><select class="field field-card" name="genero"><option value="Feminino" ${cliente.genero == 'Feminino'?'selected':''}>Feminino</option><option value="Masculino" ${cliente.genero == 'Masculino'?'selected':''}>Masculino</option><option value="Nao Informar" ${cliente.genero == 'Nao Informar'?'selected':''}>Nao Informar</option></select></div>
      </div>
      <div class="row gap-3 mt-6" style="justify-content:flex-end">
        <button type="submit" class="btn btn-leaf">Salvar Alterações</button>
      </div>
    </section>
  </form>

  <!-- Preferências -->
  <form id="formPreferencias" class="section" action="${pageContext.request.contextPath}/cliente/salvar_preferencias" method="post">
    <input type="hidden" name="clienteId" value="${cliente.id}" />
    <section class="card section">
      <h2 class="serif" style="font-size:1.25rem">Preferências</h2>

      <div class="mt-6">
        <label class="lbl">Categorias Favoritas</label>
        <div class="pref-chips mt-2">
          <c:forEach var="cat" items="${todasCategorias}">
            <label class="pref-chip">
              <input type="checkbox" name="categoriasIds" value="${cat.id}" ${preferencias.possuiCategoria(cat.id) ? 'checked' : ''} />
              <span>${cat.nome}</span>
            </label>
          </c:forEach>
        </div>
      </div>

      <div class="grid grid-2 mt-6" style="gap:1.25rem">
        <div>
          <label class="lbl" for="autoresFavoritos">Autores Favoritos</label>
          <input id="autoresFavoritos" class="field field-card" type="text" name="autores_favoritos" value="${preferencias.autoresFavoritos}" placeholder="Ex.: Isaac Asimov, J.R.R. Tolkien, Agatha Christie" />
        </div>
        <div>
          <label class="lbl" for="estiloLeitura">Estilo / Ritmo de Leitura</label>
          <input id="estiloLeitura" class="field field-card" type="text" name="estilo_leitura" value="${preferencias.estiloLeitura}" placeholder="Ex.: Técnico e reflexivo, Épico e envolvente, Leve e rápido" />
        </div>
      </div>

      <div class="mt-4">
        <label class="lbl" for="temasInteresse">Temas e Assuntos de Interesse</label>
        <input id="temasInteresse" class="field field-card" type="text" name="temas_interesse" value="${preferencias.temasInteresse}" placeholder="Ex.: Inteligência artificial, mundos mágicos, investigação criminal, engenharia de software" />
      </div>

      <div class="row gap-3 mt-6" style="justify-content:flex-end">
        <button id="btnSalvarPreferencias" type="submit" class="btn btn-leaf">Salvar Preferências</button>
      </div>
    </section>
  </form>

  <!-- Endereços -->
  <section class="card section">
    <div class="between">
      <h2 class="serif" style="font-size:1.25rem">Endereços</h2>
      <span class="small link-leaf" style="cursor:pointer" onclick="$('#modalEndereco').css('display','flex'); $('#formEnd')[0].reset(); $('#formEnd').attr('action','${pageContext.request.contextPath}/cliente/adicionar_endereco');">Novo Endereço</span>
    </div>
    <div class="grid grid-2 mt-6">
      <c:forEach var="end" items="${cliente.enderecos}">
        <div class="panel">
          <div class="between start">
            <p class="small" style="font-weight:500">${end.fraseIdentificacao}</p>
            <span class="status-badge" style="background:#eee">${end.tipoEndereco}</span>
          </div>
          <p class="small muted mt-2">${end.tipoLogradouro} ${end.logradouro}, ${end.numero} ${end.complemento}<br />${end.bairro}, ${end.cidade}/${end.estado} — ${end.cep}</p>
          <div class="row gap-3 mt-4 small">
            <c:choose>
              <c:when test="${end.preferencial}">
                <span style="color: #f59e0b; font-weight: 700;">⭐ Principal</span>
              </c:when>
              <c:otherwise>
                <a href="${pageContext.request.contextPath}/cliente/tornar_principal_endereco?id=${end.id}&cid=${cliente.id}" style="color: #3b82f6; text-decoration: none; font-weight: 500;">Tornar Principal</a>
              </c:otherwise>
            </c:choose>
            <span class="muted" style="cursor:pointer" onclick="window.location.href='${pageContext.request.contextPath}/cliente/excluir_endereco?id=${end.id}&cid=${cliente.id}'">Excluir</span>
          </div>
        </div>
      </c:forEach>
    </div>
  </section>

  <!-- Cartões -->
  <section class="card section">
    <div class="between">
      <h2 class="serif" style="font-size:1.25rem">Cartões</h2>
      <span class="small link-leaf" style="cursor:pointer" onclick="$('#modalCartao').css('display','flex')">Novo Cartão</span>
    </div>
    <div class="grid grid-2 mt-6">
      <c:forEach var="car" items="${cliente.cartoes}">
        <div class="panel between" style="flex-wrap: wrap; gap: 15px;">
          <div class="row gap-3" style="flex-wrap: wrap; flex: 1;">
            <div class="brandbox" style="white-space: nowrap; padding: 0 15px; text-align: center;">${car.bandeira.nome}</div>
            <div style="min-width: 120px;"><p class="small" style="font-weight:500;">Final **** ${car.numero.substring(car.numero.length() - 4)}</p><p class="xsmall muted">Expira em ${car.validade}</p></div>
          </div>
          <div class="row gap-3 small" style="align-items: center">
            <c:choose>
              <c:when test="${car.preferencial}">
                <span style="color: #f59e0b; font-weight: 700;">⭐ Principal</span>
              </c:when>
              <c:otherwise>
                <a href="${pageContext.request.contextPath}/cliente/tornar_principal_cartao?id=${car.id}&cid=${cliente.id}" style="color: #3b82f6; text-decoration: none; font-weight: 500;">Tornar Principal</a>
              </c:otherwise>
            </c:choose>
            <span class="muted" style="cursor:pointer" onclick="window.location.href='${pageContext.request.contextPath}/cliente/excluir_cartao?id=${car.id}&cid=${cliente.id}'">Excluir</span>
          </div>
        </div>
      </c:forEach>
    </div>
  </section>
</main>

<!-- Modals -->
<div id="modalSenha" class="modal">
  <div class="modal-content">
    <h3>Alterar Senha</h3>
    <form action="${pageContext.request.contextPath}/cliente/alterar_senha" method="post">
      <input type="hidden" name="id" value="${cliente.id}" />
      <div class="mt-4"><label class="lbl">Senha Atual</label><div style="position: relative;"><input type="password" name="senha_atual" class="field field-card" required style="padding-right: 40px;" /><i class="fa-regular fa-eye toggle-password" style="position: absolute; right: 15px; top: 50%; transform: translateY(-50%); cursor: pointer; color: #888;"></i></div></div>
      <div class="mt-4"><label class="lbl">Nova Senha</label><div style="position: relative;"><input type="password" name="nova_senha" class="field field-card" required pattern="(?=.*[a-z])(?=.*[A-Z])(?=.*[^a-zA-Z0-9]).{8,}" title="A senha deve conter no mínimo 8 caracteres, uma letra maiúscula, uma minúscula e um caractere especial" style="padding-right: 40px;" /><i class="fa-regular fa-eye toggle-password" style="position: absolute; right: 15px; top: 50%; transform: translateY(-50%); cursor: pointer; color: #888;"></i></div></div>
      <div class="mt-4"><label class="lbl">Confirmar Nova Senha</label><div style="position: relative;"><input type="password" name="confirma_senha" class="field field-card" required pattern="(?=.*[a-z])(?=.*[A-Z])(?=.*[^a-zA-Z0-9]).{8,}" style="padding-right: 40px;" /><i class="fa-regular fa-eye toggle-password" style="position: absolute; right: 15px; top: 50%; transform: translateY(-50%); cursor: pointer; color: #888;"></i></div></div>
      <div class="mt-6 row gap-3" style="justify-content:flex-end">
        <button type="button" class="btn" onclick="$('.modal').hide()">Cancelar</button>
        <button type="submit" class="btn btn-leaf">Alterar Senha</button>
      </div>
    </form>
  </div>
</div>

<div id="modalEndereco" class="modal">
  <div class="modal-content" style="max-width: 800px; padding: 2rem;">
    <h3 style="margin-bottom: 1.5rem;">Endereço</h3>
    <form id="formEnd" action="${pageContext.request.contextPath}/cliente/adicionar_endereco" method="post">
      <input type="hidden" name="cliente_id" value="${cliente.id}" />
      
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

<div id="modalCartao" class="modal">
  <div class="modal-content" style="max-width: 800px; padding: 2rem;">
    <h3 style="margin-bottom: 1.5rem;">Novo Cartão</h3>
    <form action="${pageContext.request.contextPath}/cliente/adicionar_cartao" method="post">
      <input type="hidden" name="cliente_id" value="${cliente.id}" />
      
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
        <button type="button" class="btn" onclick="$('.modal').hide()">Cancelar</button>
        <button type="submit" class="btn btn-leaf">Salvar Cartão</button>
      </div>
    </form>
  </div>
</div>

<div id="chat-fab"></div>
<script src="../js/app.js?v=7"></script>

<script>
$(document).ready(function() {

  function applyMasks() {
      let cpf = $('#cpf').val().replace(/\D/g, "");
      if (cpf.length === 11) {
          cpf = cpf.replace(/(\d{3})(\d{3})(\d{3})(\d{2})/, "$1.$2.$3-$4");
          $('#cpf').val(cpf);
      }

      formatPhone();
  }
  
  function formatPhone() {
      let tipo = $('#tipo_telefone').val();
      let input = $('#telefone');
      let v = input.val().replace(/\D/g, "");
      
      if (tipo === 'Celular') {
          input.attr('maxlength', '10');
          v = v.substring(0, 9);
          v = v.replace(/(\d{5})(\d)/, "$1-$2");
      } else if (tipo === 'Fixo') {
          input.attr('maxlength', '9');
          v = v.substring(0, 8);
          v = v.replace(/(\d{4})(\d)/, "$1-$2");
      } else {
          input.attr('maxlength', '10');
      }
      
      input.val(v);
  }

  applyMasks();

  $('#telefone').on('input', function() {
      formatPhone();
  });
  
  $('#tipo_telefone').on('change', function() {
      formatPhone();
  });

  $(document).on('input', '.cep-input', function(e) {
      let v = e.target.value.replace(/\D/g, "");
      v = v.replace(/^(\d{5})(\d)/, "$1-$2");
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

  $(document).on('blur', '.cep-input', function() {
      var $form = $(this).closest('form');
      var cep = $(this).val().replace(/\D/g, '');
      if (cep.length === 8) {
          $.getJSON("https://viacep.com.br/ws/" + cep + "/json/?callback=?", function(dados) {
              if (!("erro" in dados)) {
                  var logradouroCompleto = dados.logradouro || "";
                  var tipoEncontrado = "";
                  var nomeLogradouro = logradouroCompleto;

                  var primeiraPalavra = logradouroCompleto.split(" ")[0];
                  if (primeiraPalavra) {
                      $form.find("select[name='tipo_logradouro'] option").each(function() {
                          if (this.value && primeiraPalavra.toLowerCase() === this.value.toLowerCase()) {
                              tipoEncontrado = this.value;
                              nomeLogradouro = logradouroCompleto.substring(primeiraPalavra.length).trim();
                              return false;
                          }
                      });
                  }

                  if (tipoEncontrado) {
                      $form.find("select[name='tipo_logradouro']").val(tipoEncontrado);
                  }

                  $form.find(".logradouro-input").val(nomeLogradouro);
                  $form.find(".bairro-input").val(dados.bairro);
                  $form.find(".cidade-input").val(dados.localidade);
                  $form.find(".estado-input").val(dados.uf);
                  $form.find(".numero-input").focus();
              }
          });
      }
  });

  });
</script>
</body>
</html>
