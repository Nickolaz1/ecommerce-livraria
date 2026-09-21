<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Consulta de Clientes — Livraria Raízes</title>
<meta name="description" content="Consulte e edite cadastros de clientes, endereços e cartões." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap">
  <h1 class="page-title">Consulta de Clientes</h1>
  <p class="page-sub">Pesquise clientes, veja o histórico de compras e edite os dados cadastrais.</p>
  <div id="admin-nav"></div>

  <section class="card card-sm">
    <form action="${pageContext.request.contextPath}/admin/clientes" method="GET">
      <div class="row gap-3 wrapflex">
        <input class="field" style="flex:1;min-width:16rem" type="text" name="busca" placeholder="Buscar por nome, e-mail ou CPF" value="${param.busca}" />
        <select name="ranking" class="field" style="width:auto">
          <option value="Todos" ${param.ranking == 'Todos' ? 'selected' : ''}>Todos os rankings</option>
          <option value="3" ${param.ranking == '3' ? 'selected' : ''}>Ouro</option>
          <option value="2" ${param.ranking == '2' ? 'selected' : ''}>Prata</option>
          <option value="1" ${param.ranking == '1' ? 'selected' : ''}>Bronze</option>
          <option value="0" ${param.ranking == '0' ? 'selected' : ''}>Novo</option>
        </select>
        <button type="submit" class="btn btn-leaf" style="padding:.625rem 1.5rem;font-size:.875rem">Buscar</button>
        <a href="${pageContext.request.contextPath}/admin/clientes" class="btn" style="padding:.625rem 1.5rem;font-size:.875rem">Limpar</a>
      </div>
    </form>
  </section>

  <section class="table-wrap section">
    <table>
      <thead>
        <tr><th>Cliente</th><th>E-mail</th><th>CPF</th><th>Ranking</th><th>Pedidos</th><th>Total gasto</th><th>Ações</th></tr>
      </thead>
      <tbody>
        <c:forEach var="cliente" items="${clientes}">
          <tr>
            <td class="serif">${cliente.nome}</td>
            <td class="muted">${cliente.email}</td>
            <td class="muted">${cliente.cpf}</td>
            <td>
                 <c:choose>
                    <c:when test="${cliente.ranking == 3}"><span class="status-badge" style="background:#fef08a;color:#854d0e">Ouro</span></c:when>
                    <c:when test="${cliente.ranking == 2}"><span class="status-badge" style="background:#e5e7eb;color:#374151">Prata</span></c:when>
                    <c:when test="${cliente.ranking == 1}"><span class="status-badge" style="background:#fed7aa;color:#9a3412">Bronze</span></c:when>
                    <c:otherwise><span class="status-badge" style="background:#bfdbfe;color:#1e3a8a">Novo</span></c:otherwise>
                 </c:choose>
               </td>
            <td>0</td>
            <td>R$ 0,00</td>
            <td>
              <div class="row gap-2">
                <a href="${pageContext.request.contextPath}/admin/clientes?clienteId=${cliente.id}&busca=${param.busca}&ranking=${param.ranking}" class="btn">Selecionar</a>
                <a href="${pageContext.request.contextPath}/admin/clientes?editId=${cliente.id}&busca=${param.busca}&ranking=${param.ranking}&clienteId=${param.clienteId}" class="btn">Editar</a>
                <c:choose>
                    <c:when test="${cliente.ativo}">
                        <form action="${pageContext.request.contextPath}/cliente/excluir" method="POST" style="display:inline;">
                            <input type="hidden" name="id" value="${cliente.id}" />
                            <button class="btn" style="background:#dc2626;color:#fff" type="submit">Inativar</button>
                        </form>
                    </c:when>
                    <c:otherwise>
                        <span class="status-badge" style="background:#fca5a5;color:#991b1b">Inativo</span>
                    </c:otherwise>
                </c:choose>
              </div>
            </td>
          </tr>
        </c:forEach>
      </tbody>
    </table>
  </section>

  <c:if test="${not empty clienteSelecionado}">
  <section class="card section mt-8">
    <div class="between" style="border-bottom: 1px solid #e2e8f0; padding-bottom: 1rem; margin-bottom: 1.5rem;">
      <h2 class="serif" style="font-size:1.5rem; color: var(--foreground);">Cadastro selecionado &mdash; ${clienteSelecionado.nome}</h2>
      <button class="btn" onclick="$('#modalHistorico').css('display','flex')">
        <i class="fa-solid fa-clock-rotate-left"></i> Ver Histórico
      </button>
    </div>
    
    <div class="grid grid-3" style="gap:1.5rem">
      
      <!-- Box 1: Dados Pessoais -->
      <div style="background: #f8fafc; padding: 1.5rem; border-radius: 12px; border: 1px solid #e2e8f0; box-shadow: 0 1px 3px rgba(0,0,0,0.05);">
        <div style="display:flex; align-items:center; gap: 8px; margin-bottom: 1.25rem; border-bottom: 1px solid #e2e8f0; padding-bottom: 0.5rem;">
          <i class="fa-solid fa-user" style="color: #64748b; font-size: 1.1rem;"></i>
          <p class="lbl" style="text-transform:uppercase; letter-spacing:.12em; margin:0; font-weight: 700; color: #475569;">Dados Pessoais</p>
        </div>
        <p class="small" style="font-weight: 600; font-size: 1rem; margin-bottom: 0.5rem; color: #334155;">${clienteSelecionado.nome}</p>
        <p class="small muted mt-1"><i class="fa-solid fa-id-card" style="width:20px; text-align:center;"></i> ${clienteSelecionado.cpf}</p>
        <p class="small muted mt-1"><i class="fa-solid fa-envelope" style="width:20px; text-align:center;"></i> ${clienteSelecionado.email}</p>
        <p class="small muted mt-1"><i class="fa-solid fa-cake-candles" style="width:20px; text-align:center;"></i> ${clienteSelecionado.genero} &mdash; <fmt:formatDate value="${clienteSelecionado.dataNascimento}" pattern="dd/MM/yyyy"/></p>
        <p class="small muted mt-1"><i class="fa-solid fa-phone" style="width:20px; text-align:center;"></i> (${clienteSelecionado.ddd}) ${clienteSelecionado.numeroTelefone} <span style="font-size: 0.8em; opacity: 0.7;">(${clienteSelecionado.tipoTelefone})</span></p>
      </div>

      <!-- Box 2: Endereços -->
      <div style="background: #f8fafc; padding: 1.5rem; border-radius: 12px; border: 1px solid #e2e8f0; box-shadow: 0 1px 3px rgba(0,0,0,0.05);">
        <div style="display:flex; align-items:center; gap: 8px; margin-bottom: 1.25rem; border-bottom: 1px solid #e2e8f0; padding-bottom: 0.5rem;">
          <i class="fa-solid fa-map-location-dot" style="color: #64748b; font-size: 1.1rem;"></i>
          <p class="lbl" style="text-transform:uppercase; letter-spacing:.12em; margin:0; font-weight: 700; color: #475569;">Endereços</p>
        </div>
        
        <div style="display: flex; flex-direction: column; gap: 1rem;">
            <c:forEach var="end" items="${clienteSelecionado.enderecos}">
              <div style="padding-left: 10px; border-left: 3px solid ${end.preferencial ? '#f59e0b' : '#cbd5e1'};">
                 <p class="small" style="font-weight: 600; color: ${end.preferencial ? '#f59e0b' : '#475569'};">
                    ${end.tipoEndereco} ${end.preferencial ? ' <i class="fa-solid fa-star" title="Preferencial"></i>' : ''}
                 </p>
                 <p class="small muted mt-1">${end.logradouro}, ${end.numero}
                   <c:if test="${not empty end.complemento}">
                     - ${end.complemento}
                   </c:if>
                 </p>
                 <p class="small muted">${end.bairro}, ${end.cidade} - ${end.estado}</p>
                 <p class="small muted">CEP: ${end.cep}</p>
              </div>
            </c:forEach>
            <c:if test="${empty clienteSelecionado.enderecos}">
              <p class="small muted" style="font-style: italic;">Nenhum endereço cadastrado</p>
            </c:if>
        </div>
      </div>

      <!-- Box 3: Cartões -->
      <div style="background: #f8fafc; padding: 1.5rem; border-radius: 12px; border: 1px solid #e2e8f0; box-shadow: 0 1px 3px rgba(0,0,0,0.05);">
        <div style="display:flex; align-items:center; gap: 8px; margin-bottom: 1.25rem; border-bottom: 1px solid #e2e8f0; padding-bottom: 0.5rem;">
          <i class="fa-solid fa-credit-card" style="color: #64748b; font-size: 1.1rem;"></i>
          <p class="lbl" style="text-transform:uppercase; letter-spacing:.12em; margin:0; font-weight: 700; color: #475569;">Cartões</p>
        </div>
        
        <div style="display: flex; flex-direction: column; gap: 1rem;">
            <c:forEach var="car" items="${clienteSelecionado.cartoes}">
              <div style="padding-left: 10px; border-left: 3px solid ${car.preferencial ? '#f59e0b' : '#cbd5e1'};">
                 <p class="small" style="font-weight: 600; color: ${car.preferencial ? '#f59e0b' : '#475569'};">
                    <i class="fa-regular fa-credit-card" style="margin-right: 4px;"></i> ${car.bandeira.nome} ${car.preferencial ? ' <i class="fa-solid fa-star" title="Preferencial"></i>' : ''}
                 </p>
                 <p class="small muted mt-1">Terminado em <strong>${car.numero.substring(car.numero.length() - 4)}</strong></p>
                 <p class="small muted">Validade: ${car.validade}</p>
                 <p class="small muted" style="text-transform: uppercase;">${car.nomeImpresso}</p>
              </div>
            </c:forEach>
            <c:if test="${empty clienteSelecionado.cartoes}">
              <p class="small muted" style="font-style: italic;">Nenhum cartão cadastrado</p>
            </c:if>
        </div>
      </div>

    </div>
  </section>
</c:if>
</main>

<!-- Modal Histórico -->
<div id="modalHistorico" class="modal">
  <div class="modal-content" style="max-width: 800px;">
    <div class="between">
        <h3>Histórico de Compras - ${clienteSelecionado.nome}</h3>
        <button type="button" class="btn" onclick="$('#modalHistorico').hide()">Fechar</button>
    </div>
    <div class="mt-6">
        <p class="small muted">Funcionalidade de Compras/Devoluções não implementada na Etapa Atual.</p>
        <table class="mt-4" style="width: 100%; border-collapse: collapse;">
            <thead>
                <tr style="border-bottom: 1px solid #ddd; text-align: left;">
                    <th style="padding: 10px;">Data</th>
                    <th style="padding: 10px;">Pedido #</th>
                    <th style="padding: 10px;">Valor</th>
                    <th style="padding: 10px;">Status</th>
                </tr>
            </thead>
            <tbody>
                <!-- Mock Data -->
                <tr style="border-bottom: 1px solid #ddd;">
                    <td style="padding: 10px;">10/08/2026</td>
                    <td style="padding: 10px;">100234</td>
                    <td style="padding: 10px;">R$ 150,00</td>
                    <td style="padding: 10px;"><span class="status-badge" style="background:#bbf7d0;color:#166534">Entregue</span></td>
                </tr>
                <tr style="border-bottom: 1px solid #ddd;">
                    <td style="padding: 10px;">02/09/2026</td>
                    <td style="padding: 10px;">100456</td>
                    <td style="padding: 10px;">R$ 80,00</td>
                    <td style="padding: 10px;"><span class="status-badge" style="background:#fed7aa;color:#9a3412">Em Troca</span></td>
                </tr>
            </tbody>
        </table>
    </div>
  </div>
</div>

<!-- Modal Editar Cliente -->
<c:if test="${not empty clienteEditando}">
<div id="modalEditar" class="modal" style="display:flex;">
  <div class="modal-content" style="max-width: 800px;">
    <h3>Editar Cliente #${clienteEditando.id}</h3>
    <c:if test="${param.erro == 'true'}">
      <div style="background: #fee2e2; color: #991b1b; padding: 1rem; border-radius: 8px; margin-top: 1rem;">
          <strong>Erro na operação:</strong> ${param.msg}
      </div>
    </c:if>
    <form action="${pageContext.request.contextPath}/admin/clientes/alterar" method="post" class="mt-4">
      <input type="hidden" name="id" value="${clienteEditando.id}" />

      <div class="grid grid-2" style="gap:1rem">
        <div>
          <label class="lbl">Status da Conta</label>
          <select name="ativo" class="field field-card">
            <option value="true" ${clienteEditando.ativo ? 'selected' : ''}>Ativa</option>
            <option value="false" ${!clienteEditando.ativo ? 'selected' : ''}>Inativa (Bloqueada)</option>
          </select>
        </div>
        <div>
          <label class="lbl">Nível de Ranking</label>
          <select name="ranking" class="field field-card">
            <option value="0" ${clienteEditando.ranking == 0 ? 'selected' : ''}>Novo (0)</option>
            <option value="1" ${clienteEditando.ranking == 1 ? 'selected' : ''}>Bronze (1)</option>
            <option value="2" ${clienteEditando.ranking == 2 ? 'selected' : ''}>Prata (2)</option>
            <option value="3" ${clienteEditando.ranking == 3 ? 'selected' : ''}>Ouro (3)</option>
          </select>
        </div>
      </div>

      <div class="grid grid-2 mt-4" style="gap:1rem">
        <div style="grid-column: span 2">
          <label class="lbl">Nome Completo</label>
          <input class="field field-card" type="text" name="nome" value="${clienteEditando.nome}" required />
        </div>
        <div>
          <label class="lbl">E-mail</label>
          <input class="field field-card" type="email" name="email" value="${clienteEditando.email}" required />
        </div>
        <div>
          <label class="lbl">CPF</label>
          <input class="field field-card" type="text" id="cpfEdit" name="cpf" value="${clienteEditando.cpf}" required maxlength="14" />
        </div>
        <div>
          <label class="lbl">Data de nascimento</label>
          <input class="field field-card" type="date" name="nascimento" value="<fmt:formatDate value='${clienteEditando.dataNascimento}' pattern='yyyy-MM-dd' />" required />
        </div>
        <div>
          <label class="lbl">Gênero</label>
          <select class="field field-card" name="genero">
            <option value="Feminino" ${clienteEditando.genero == 'Feminino' ? 'selected' : ''}>Feminino</option>
            <option value="Masculino" ${clienteEditando.genero == 'Masculino' ? 'selected' : ''}>Masculino</option>
            <option value="Nao Informar" ${clienteEditando.genero == 'Nao Informar' ? 'selected' : ''}>Prefiro não informar</option>
          </select>
        </div>
      </div>

      <div class="mt-4" style="display: flex; gap: 10px;">
        <select class="field field-card" id="tipo_telefoneEdit" name="tipo_telefone" required style="width: 30%;">
          <option value="Celular" ${clienteEditando.tipoTelefone == 'Celular' ? 'selected' : ''}>Celular</option>
          <option value="Fixo" ${clienteEditando.tipoTelefone == 'Fixo' ? 'selected' : ''}>Fixo</option>
        </select>
        <input class="field field-card" type="text" name="ddd" required maxlength="3" style="width: 20%;" value="${clienteEditando.ddd}" />
        <input class="field field-card" type="tel" id="telefoneEdit" name="numero_telefone" required style="flex: 1;" value="${clienteEditando.numeroTelefone}" />
      </div>

      <div class="mt-6 row gap-3" style="justify-content:flex-end">
        <a href="${pageContext.request.contextPath}/admin/clientes?clienteId=${param.clienteId}&busca=${param.busca}&ranking=${param.ranking}" class="btn">Cancelar</a>
        <button type="button" class="btn btn-warning" onclick="$('#modalSenhaAdmin').css('display','flex')">Alterar Senha</button>
        <button type="submit" class="btn btn-leaf">Salvar Modificações</button>
      </div>
    </form>

    <!-- Endereços (Admin) -->
    <section class="card section mt-8" style="background: #f9fafb;">
      <div class="between">
        <h2 class="serif" style="font-size:1.25rem">Endereços Registrados</h2>
        <span class="small link-leaf" style="cursor:pointer" onclick="$('#modalEndereco').css('display','flex'); $('#formEnd')[0].reset(); $('#formEnd').attr('action','${pageContext.request.contextPath}/cliente/adicionar_endereco'); $('#formEnd').append('<input type=\'hidden\' name=\'origin\' value=\'admin\' />'); $('#formEnd_cid').val('${clienteEditando.id}');">Novo Endereço</span>
      </div>
      <div class="grid grid-2 mt-6">
        <c:forEach var="end" items="${clienteEditando.enderecos}">
          <div class="panel" style="background:#fff">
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
                  <a href="${pageContext.request.contextPath}/cliente/tornar_principal_endereco?id=${end.id}&cid=${clienteEditando.id}&origin=admin" style="color: #3b82f6; text-decoration: none; font-weight: 500;">Tornar Principal</a>
                </c:otherwise>
              </c:choose>
              <span class="muted" style="cursor:pointer" onclick="window.location.href='${pageContext.request.contextPath}/cliente/excluir_endereco?id=${end.id}&cid=${clienteEditando.id}&origin=admin'">Excluir</span>
            </div>
          </div>
        </c:forEach>
      </div>
    </section>

    <!-- Cartões (Admin) -->
    <section class="card section mt-6" style="background: #f9fafb;">
      <div class="between">
        <h2 class="serif" style="font-size:1.25rem">Cartões Registrados</h2>
        <span class="small link-leaf" style="cursor:pointer" onclick="$('#modalCartao').css('display','flex'); $('#formCar').append('<input type=\'hidden\' name=\'origin\' value=\'admin\' />'); $('#formCar_cid').val('${clienteEditando.id}');">Novo Cartão</span>
      </div>
      <div class="grid grid-2 mt-6">
        <c:forEach var="car" items="${clienteEditando.cartoes}">
          <div class="panel between" style="background:#fff; flex-wrap: wrap; gap: 15px;">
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
                  <a href="${pageContext.request.contextPath}/cliente/tornar_principal_cartao?id=${car.id}&cid=${clienteEditando.id}&origin=admin" style="color: #3b82f6; text-decoration: none; font-weight: 500;">Tornar Principal</a>
                </c:otherwise>
              </c:choose>
              <span class="muted" style="cursor:pointer" onclick="window.location.href='${pageContext.request.contextPath}/cliente/excluir_cartao?id=${car.id}&cid=${clienteEditando.id}&origin=admin'">Excluir</span>
            </div>
          </div>
        </c:forEach>
      </div>
    </section>

  </div>
</div>
<script>
  function formatPhoneEdit() {
      let tipo = $('#tipo_telefoneEdit').val();
      let input = $('#telefoneEdit');
      if(!input.length) return;
      let v = input.val().replace(/\D/g, "");
      if (tipo === 'Celular') {
          input.attr('maxlength', '10');
          v = v.substring(0, 9);
          if(v.length > 5) v = v.replace(/(\d{5})(\d)/, "$1-$2");
      } else {
          input.attr('maxlength', '9');
          v = v.substring(0, 8);
          if(v.length > 4) v = v.replace(/(\d{4})(\d)/, "$1-$2");
      }
      input.val(v);
  }
  $('#telefoneEdit').on('input', formatPhoneEdit);
  $('#tipo_telefoneEdit').on('change', formatPhoneEdit);
  formatPhoneEdit();

  $('#cpfEdit').on('input', function(e) {
      let v = e.target.value.replace(/\D/g, "");
      if (v.length > 11) v = v.substring(0, 11);
      if (v.length > 9) v = v.replace(/(\d{3})(\d{3})(\d{3})(\d{2})/, "$1.$2.$3-$4");
      else if (v.length > 6) v = v.replace(/(\d{3})(\d{3})(\d{1,3})/, "$1.$2.$3");
      else if (v.length > 3) v = v.replace(/(\d{3})(\d{1,3})/, "$1.$2");
      e.target.value = v;
  });
</script>
</c:if>


<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js"></script>

<div id="modalEndereco" class="modal">
  <div class="modal-content" style="max-width: 650px; width: 85%; padding: 2rem;">
    <h3 style="margin-bottom: 1.5rem;">Novo Endereço</h3>
    <form id="formEnd" action="${pageContext.request.contextPath}/cliente/adicionar_endereco" method="post">
      <input type="hidden" id="formEnd_cid" name="cliente_id" value="" />
      <input type="hidden" name="origin" value="admin" />
      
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
        <button type="button" class="btn" onclick="$('#modalEndereco').hide()">Cancelar</button>
        <button type="submit" class="btn btn-leaf">Salvar Endereço</button>
      </div>
    </form>
  </div>
</div>

<div id="modalCartao" class="modal">
  <div class="modal-content" style="max-width: 650px; width: 85%; padding: 2rem;">
    <h3 style="margin-bottom: 1.5rem;">Novo Cartão</h3>
    <form id="formCar" action="${pageContext.request.contextPath}/cliente/adicionar_cartao" method="post">
      <input type="hidden" id="formCar_cid" name="cliente_id" value="" />
      <input type="hidden" name="origin" value="admin" />
      
      <div class="grid grid-2" style="gap:1.25rem">
        <div>
          <label class="lbl">Bandeira *</label>
          <select class="field field-card" name="cartao_bandeira" required>
            <option value="" disabled selected>Selecione...</option>
            <option value="Visa">Visa</option>
            <option value="Mastercard">Mastercard</option>
            <option value="American Express">American Express</option>
            <option value="Elo">Elo</option>
            <option value="Hipercard">Hipercard</option>
            <option value="Diners Club">Diners Club</option>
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
        <button type="button" class="btn" onclick="$('#modalCartao').hide()">Cancelar</button>
        <button type="submit" class="btn btn-leaf">Salvar Cartão</button>
      </div>
    </form>
  </div>
</div>


<!-- Modal Alterar Senha Admin -->
<div id="modalSenhaAdmin" class="modal">
  <div class="modal-content" style="max-width: 500px;">
    <h3>Alterar Senha do Cliente</h3>
    <form action="${pageContext.request.contextPath}/admin/clientes/alterar_senha" method="post">
      <input type="hidden" name="id" value="${clienteEditando.id}" />
      <div class="mt-4">
        <label class="lbl">Nova Senha</label>
        <div style="position: relative;">
          <input type="password" name="nova_senha" class="field field-card" required pattern="(?=.*[a-z])(?=.*[A-Z])(?=.*[^a-zA-Z0-9]).{8,}" title="A senha deve conter no mínimo 8 caracteres, uma letra maiúscula, uma minúscula e um caractere especial" style="padding-right: 40px;" />
          <i class="fa-regular fa-eye toggle-password" style="position: absolute; right: 15px; top: 50%; transform: translateY(-50%); cursor: pointer; color: #888;"></i>
        </div>
      </div>
      <div class="mt-4">
        <label class="lbl">Confirmar Nova Senha</label>
        <div style="position: relative;">
          <input type="password" name="confirma_senha" class="field field-card" required pattern="(?=.*[a-z])(?=.*[A-Z])(?=.*[^a-zA-Z0-9]).{8,}" style="padding-right: 40px;" />
          <i class="fa-regular fa-eye toggle-password" style="position: absolute; right: 15px; top: 50%; transform: translateY(-50%); cursor: pointer; color: #888;"></i>
        </div>
      </div>
      <div class="mt-6 row gap-3" style="justify-content:flex-end">
        <button type="button" class="btn" onclick="$('#modalSenhaAdmin').hide()">Cancelar</button>
        <button type="submit" class="btn btn-leaf">Salvar Senha</button>
      </div>
    </form>
  </div>
</div>

</body>
</html>
