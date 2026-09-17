<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Minha Conta — Livraria Raízes</title>
<meta name="description" content="Cadastre, altere, consulte e inative sua conta, endereços e cartões." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="../css/estilo.css" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap-md">
  <div class="between wrapflex" style="align-items:flex-end">
    <div>
      <h1 class="page-title">Minha Conta</h1>
      <p class="page-sub">Cadastre, altere, consulte e inative seus dados, endereços e cartões.</p>
    </div>
    <button class="btn btn-danger">Inativar Conta</button>
  </div>

  <section class="card section mt-12">
    <h2 class="serif" style="font-size:1.25rem">Dados Pessoais</h2>
    <div class="grid grid-2 mt-6" style="gap:1.25rem">
      <div><label class="lbl">Nome completo</label><input class="field field-card" type="text" value="Ricardo Farias" /></div>
      <div><label class="lbl">E-mail</label><input class="field field-card" type="text" value="ricardo.farias@email.com" /></div>
      <div><label class="lbl">CPF</label><input class="field field-card" type="text" value="123.456.789-00" /></div>
      <div><label class="lbl">Telefone</label><input class="field field-card" type="text" value="(11) 98765-4321" /></div>
      <div><label class="lbl">Data de nascimento</label><input class="field field-card" type="text" value="14/03/1990" /></div>
      <div><label class="lbl">Gênero</label><input class="field field-card" type="text" value="Masculino" /></div>
    </div>
    <div class="row gap-3 mt-6" style="justify-content:flex-end">
      <button class="btn">Descartar</button>
      <button class="btn btn-leaf">Salvar Alterações</button>
    </div>
  </section>

  <section class="card section">
    <div class="between">
      <h2 class="serif" style="font-size:1.25rem">Endereços</h2>
      <span class="small link-leaf">+ Novo Endereço</span>
    </div>
    <div class="grid grid-2 mt-6">
      <div class="panel">
        <div class="between start"><p class="small" style="font-weight:500">Casa</p><span class="status-badge status-entregue">Principal</span></div>
        <p class="small muted mt-2">Rua das Palmeiras, 123<br />Vila Madalena, São Paulo/SP — 05435-000</p>
        <div class="row gap-3 mt-4 small"><span class="link-leaf">Alterar</span><span class="muted" style="cursor:pointer">Inativar</span></div>
      </div>
      <div class="panel">
        <p class="small" style="font-weight:500">Trabalho</p>
        <p class="small muted mt-2">Av. Paulista, 1000, conj. 42<br />Bela Vista, São Paulo/SP — 01310-100</p>
        <div class="row gap-3 mt-4 small"><span class="link-leaf">Alterar</span><span class="muted" style="cursor:pointer">Inativar</span></div>
      </div>
    </div>
  </section>

  <section class="card section">
    <div class="between">
      <h2 class="serif" style="font-size:1.25rem">Cartões</h2>
      <span class="small link-leaf">+ Novo Cartão</span>
    </div>
    <div class="grid grid-2 mt-6">
      <div class="panel between">
        <div class="row gap-3">
          <div class="brandbox">VISA</div>
          <div><p class="small" style="font-weight:500">Final **** 4421</p><p class="xsmall muted">Expira em 12/28</p></div>
        </div>
        <div class="row gap-3 small"><span class="link-leaf">Alterar</span><span class="muted" style="cursor:pointer">Excluir</span></div>
      </div>
      <div class="panel between">
        <div class="row gap-3">
          <div class="brandbox">ELO</div>
          <div><p class="small" style="font-weight:500">Final **** 8890</p><p class="xsmall muted">Expira em 06/27</p></div>
        </div>
        <div class="row gap-3 small"><span class="link-leaf">Alterar</span><span class="muted" style="cursor:pointer">Excluir</span></div>
      </div>
    </div>
  </section>
</main>

<div id="chat-fab"></div>
<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="../js/app.js"></script>
</body>
</html>
