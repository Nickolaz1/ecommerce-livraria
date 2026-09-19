<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Edição de Cliente — Admin</title>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css" />
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
</head>
<body>
<div id="site-header"></div>
<main class="wrap-md">
  <div class="between wrapflex" style="align-items:flex-end">
    <div>
      <h1 class="page-title">Editar Cliente #${cliente.id}</h1>
      <p class="page-sub">Área restrita de gestão cadastral.</p>
    </div>
    <a href="${pageContext.request.contextPath}/admin/clientes" class="btn">Voltar para listagem</a>
  </div>

  <form action="${pageContext.request.contextPath}/admin/clientes/alterar" method="post" class="mt-8">
    <input type="hidden" name="id" value="${cliente.id}" />

    <section class="card section">
      <h2 class="serif" style="font-size:1.25rem">Painel de Status e Ranking</h2>
      <div class="grid grid-2 mt-6" style="gap:1rem">
        <div>
          <label class="lbl">Status da Conta</label>
          <select name="ativo" class="field field-card">
            <option value="true" ${cliente.ativo ? 'selected' : ''}>Ativa</option>
            <option value="false" ${!cliente.ativo ? 'selected' : ''}>Inativa (Bloqueada)</option>
          </select>
        </div>
        <div>
          <label class="lbl">Nível de Ranking</label>
          <select name="ranking" class="field field-card">
            <option value="0" ${cliente.ranking == 0 ? 'selected' : ''}>Novo (0)</option>
            <option value="1" ${cliente.ranking == 1 ? 'selected' : ''}>Bronze (1)</option>
            <option value="2" ${cliente.ranking == 2 ? 'selected' : ''}>Prata (2)</option>
            <option value="3" ${cliente.ranking == 3 ? 'selected' : ''}>Ouro (3)</option>
          </select>
        </div>
      </div>
    </section>

    <section class="card section mt-6">
      <h2 class="serif" style="font-size:1.25rem">Dados Pessoais</h2>
      <div class="grid grid-2 mt-6" style="gap:1rem">
        <div style="grid-column: span 2">
          <label class="lbl">Nome Completo</label>
          <input class="field field-card" type="text" name="nome" value="${cliente.nome}" required />
        </div>
        <div>
          <label class="lbl">E-mail</label>
          <input class="field field-card" type="email" name="email" value="${cliente.email}" required />
        </div>
        <div>
          <label class="lbl">CPF</label>
          <input class="field field-card" type="text" id="cpf" name="cpf" value="${cliente.cpf}" required maxlength="14" />
        </div>
        <div>
          <label class="lbl">Data de nascimento</label>
          <input class="field field-card" type="date" name="nascimento" value="<fmt:formatDate value='${cliente.dataNascimento}' pattern='yyyy-MM-dd' />" required />
        </div>
        <div>
          <label class="lbl">Gênero</label>
          <select class="field field-card" name="genero">
            <option value="Feminino" ${cliente.genero == 'Feminino' ? 'selected' : ''}>Feminino</option>
            <option value="Masculino" ${cliente.genero == 'Masculino' ? 'selected' : ''}>Masculino</option>
            <option value="Nao Informar" ${cliente.genero == 'Nao Informar' ? 'selected' : ''}>Prefiro não informar</option>
          </select>
        </div>
      </div>
    </section>

    <section class="card section mt-6">
      <h2 class="serif" style="font-size:1.25rem">Telefone</h2>
      <div class="mt-6" style="display: flex; gap: 10px;">
        <select class="field field-card" id="tipo_telefone" name="tipo_telefone" required style="width: 30%;">
          <option value="Celular" ${cliente.tipoTelefone == 'Celular' ? 'selected' : ''}>Celular</option>
          <option value="Fixo" ${cliente.tipoTelefone == 'Fixo' ? 'selected' : ''}>Fixo</option>
        </select>
        <input class="field field-card" type="text" name="ddd" required maxlength="3" style="width: 20%;" value="${cliente.ddd}" />
        <input class="field field-card" type="tel" id="telefone" name="numero_telefone" required style="flex: 1;" value="${cliente.numeroTelefone}" />
      </div>
    </section>

    <div class="mt-8 row" style="justify-content: flex-end;">
      <button type="submit" class="btn btn-leaf" style="font-size: 1.125rem; padding: 0.75rem 2rem;">Salvar Modificações</button>
    </div>
  </form>
</main>
<script>
$(document).ready(function() {
  function formatPhone() {
      let tipo = $('#tipo_telefone').val();
      let input = $('#telefone');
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
  $('#telefone').on('input', formatPhone);
  $('#tipo_telefone').on('change', formatPhone);
  formatPhone();

  $('#cpf').on('input', function(e) {
      let v = e.target.value.replace(/\D/g, "");
      if (v.length > 11) v = v.substring(0, 11);
      if (v.length > 9) v = v.replace(/(\d{3})(\d{3})(\d{3})(\d{2})/, "$1.$2.$3-$4");
      else if (v.length > 6) v = v.replace(/(\d{3})(\d{3})(\d{1,3})/, "$1.$2.$3");
      else if (v.length > 3) v = v.replace(/(\d{3})(\d{1,3})/, "$1.$2");
      e.target.value = v;
  });
});
</script>
</body>
</html>
