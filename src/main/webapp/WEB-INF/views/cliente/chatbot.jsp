<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Recomendador de Leitura — Livraria Raízes</title>
<meta name="description" content="Converse com nosso chatbot e receba recomendações de livros personalizadas." />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;700&family=Libre+Baskerville:wght@400;700&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilo.css?v=4" />
</head>
<body>
<div id="site-header"></div>

<main class="wrap-sm">
  <div style="text-align:center;margin-bottom:2rem">
    <h1 class="serif" style="font-size:1.875rem">Recomendador de Leitura</h1>
    <p class="small muted mt-2">Conte o que você gosta e eu encontro o livro certo para você.</p>
  </div>

  <div id="chatBox" class="chat-box" data-conversa-id="${conversa.id}">
    <div class="msg">
      <div class="av">R</div>
      <div class="bubble">Olá, <span id="saudacaoClienteNome"><c:out value="${cliente.nome}" /></span>! Sou o recomendador da Livraria Raízes. Que tipo de história você procura hoje?</div>
    </div>

    <c:forEach var="m" items="${conversa.mensagens}">
      <c:choose>
        <c:when test="${m.remetente == 'USER'}">
          <div class="msg me" data-msg-id="${m.id}">
            <div class="bubble"><c:out value="${m.conteudo}" /></div>
          </div>
        </c:when>
        <c:otherwise>
          <div class="msg bot-msg" data-msg-id="${m.id}">
            <div class="av">R</div>
            <div class="bubble">
              <div class="bot-text" data-raw-text="true"><c:out value="${m.conteudo}" /></div>

              <c:if test="${not empty m.livrosRecomendados}">
                <div class="grid grid-3 mt-4" style="gap:.75rem">
                  <c:forEach var="livro" items="${m.livrosRecomendados}">
                    <div class="chat-book-card">
                      <div>
                        <img src="${pageContext.request.contextPath}/img/books/${livro.id}.jpg"
                             onerror="this.src='${pageContext.request.contextPath}/img/book-placeholder.jpg'"
                             alt="Capa do livro ${livro.titulo}" loading="lazy"
                             style="border-radius:.375rem;border:1px solid var(--border)" />
                        <p class="small mt-2" style="font-weight:500">${livro.titulo}</p>
                        <p class="xsmall muted">R$ <fmt:formatNumber value="${livro.precoVenda}" pattern="#,##0.00" /></p>
                      </div>
                      <form action="${pageContext.request.contextPath}/cliente/carrinho/adicionar" method="POST" style="margin-top:.5rem">
                        <input type="hidden" name="livroId" value="${livro.id}" />
                        <input type="hidden" name="quantidade" value="1" />
                        <button type="submit" class="btn btn-leaf" style="width:100%;padding:.3rem .5rem;font-size:.7rem">Adicionar</button>
                      </form>
                    </div>
                  </c:forEach>
                </div>
              </c:if>

              <div class="feedback-bar" data-msg-id="${m.id}">
                <span class="muted">Esta resposta foi útil?</span>
                <button type="button" class="btn-fb btn-fb-util ${m.feedback != null && m.feedback.avaliacao == 'UTIL' ? 'ativo-util' : ''}" data-msg-id="${m.id}" data-val="UTIL">👍 Útil</button>
                <button type="button" class="btn-fb btn-fb-nao-util ${m.feedback != null && m.feedback.avaliacao == 'NAO_UTIL' ? 'ativo-nao-util' : ''}" data-msg-id="${m.id}" data-val="NAO_UTIL">👎 Não útil</button>
                <span class="fb-status muted" data-msg-id="${m.id}">
                  <c:if test="${m.feedback != null}">
                    Avaliado como <strong>${m.feedback.avaliacao == 'UTIL' ? 'Útil' : 'Não útil'}</strong>
                    <c:if test="${not empty m.feedback.comentario}"> — "<c:out value="${m.feedback.comentario}" />"</c:if>
                  </c:if>
                </span>
                <div class="fb-comment-wrap" data-msg-id="${m.id}">
                  <input type="text" class="field fb-comment-input" placeholder="Opcional: o que podemos melhorar?" style="padding:.35rem .6rem; font-size:.75rem;" value="${m.feedback != null ? m.feedback.comentario : ''}" />
                  <button type="button" class="btn btn-leaf btn-fb-salvar-comentario" data-msg-id="${m.id}" style="padding:.35rem .7rem; font-size:.72rem;">Salvar</button>
                </div>
              </div>
            </div>
          </div>
        </c:otherwise>
      </c:choose>
    </c:forEach>
  </div>

  <div class="chat-input">
    <input id="chatInput" type="text" placeholder="Escreva sua mensagem..." autocomplete="off" />
    <button id="btnEnviarChat" type="button" class="btn btn-leaf chat-send">Enviar</button>
  </div>
</main>

<div id="site-footer"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="${pageContext.request.contextPath}/js/app.js?v=7"></script>
<script>
(function () {
  var ctx = "${pageContext.request.contextPath}";
  var conversaId = $("#chatBox").attr("data-conversa-id");
  var enviando = false;

  function scrollBottom() {
    var box = document.getElementById("chatBox");
    if (box) box.scrollTop = box.scrollHeight;
  }

  function escapeHtml(str) {
    return $("<div>").text(str || "").html();
  }

  function formatarTexto(str) {
    var safe = escapeHtml(str);
    safe = safe.replace(/\*\*(.+?)\*\*/g, "<strong>$1</strong>");
    safe = safe.replace(/\n/g, "<br/>");
    return safe;
  }

  $(".bot-text[data-raw-text='true']").each(function () {
    $(this).html(formatarTexto($(this).text()));
  });
  scrollBottom();

  function montarCardsLivros(livros) {
    if (!livros || !livros.length) return "";
    var html = '<div class="grid grid-3 mt-4" style="gap:.75rem">';
    livros.forEach(function (l) {
      html += '' +
        '<div class="chat-book-card">' +
          '<div>' +
            '<img src="' + ctx + '/img/books/' + l.id + '.jpg" onerror="this.src=\'' + ctx + '/img/book-placeholder.jpg\'" alt="Capa do livro ' + escapeHtml(l.titulo) + '" style="border-radius:.375rem;border:1px solid var(--border)" />' +
            '<p class="small mt-2" style="font-weight:500">' + escapeHtml(l.titulo) + '</p>' +
            '<p class="xsmall muted">' + escapeHtml(l.precoFormatado) + '</p>' +
          '</div>' +
          '<form action="' + ctx + '/cliente/carrinho/adicionar" method="POST" style="margin-top:.5rem">' +
            '<input type="hidden" name="livroId" value="' + l.id + '" />' +
            '<input type="hidden" name="quantidade" value="1" />' +
            '<button type="submit" class="btn btn-leaf" style="width:100%;padding:.3rem .5rem;font-size:.7rem">Adicionar</button>' +
          '</form>' +
        '</div>';
    });
    html += '</div>';
    return html;
  }

  function montarBarraFeedback(msgId) {
    return '' +
      '<div class="feedback-bar" data-msg-id="' + msgId + '">' +
        '<span class="muted">Esta resposta foi útil?</span>' +
        '<button type="button" class="btn-fb btn-fb-util" data-msg-id="' + msgId + '" data-val="UTIL">👍 Útil</button>' +
        '<button type="button" class="btn-fb btn-fb-nao-util" data-msg-id="' + msgId + '" data-val="NAO_UTIL">👎 Não útil</button>' +
        '<span class="fb-status muted" data-msg-id="' + msgId + '"></span>' +
        '<div class="fb-comment-wrap" data-msg-id="' + msgId + '">' +
          '<input type="text" class="field fb-comment-input" placeholder="Opcional: o que podemos melhorar?" style="padding:.35rem .6rem; font-size:.75rem;" />' +
          '<button type="button" class="btn btn-leaf btn-fb-salvar-comentario" data-msg-id="' + msgId + '" style="padding:.35rem .7rem; font-size:.72rem;">Salvar</button>' +
        '</div>' +
      '</div>';
  }

  function enviarMensagem(texto) {
    texto = $.trim(texto);
    if (!texto || enviando) return;
    enviando = true;
    $("#chatInput").val("").prop("disabled", true);
    $("#btnEnviarChat").prop("disabled", true).text("Enviando...");

    $("#chatBox").append('<div class="msg me"><div class="bubble">' + escapeHtml(texto) + '</div></div>');
    var $loading = $('<div class="msg" id="chatLoading"><div class="av">R</div><div class="bubble muted">Buscando as melhores recomendações para você...</div></div>');
    $("#chatBox").append($loading);
    scrollBottom();

    $.ajax({
      type: "POST",
      url: ctx + "/cliente/chatbot/enviar",
      data: { mensagem: texto, conversaId: conversaId },
      dataType: "json",
      success: function (res) {
        $("#chatLoading").remove();
        if (res.conversaId) conversaId = res.conversaId;
        var htmlBot = '' +
          '<div class="msg bot-msg" data-msg-id="' + res.mensagemId + '">' +
            '<div class="av">R</div>' +
            '<div class="bubble">' +
              '<div class="bot-text">' + formatarTexto(res.texto) + '</div>' +
              montarCardsLivros(res.livros) +
              montarBarraFeedback(res.mensagemId) +
            '</div>' +
          '</div>';
        $("#chatBox").append(htmlBot);
        scrollBottom();
      },
      error: function (xhr) {
        $("#chatLoading").remove();
        var msg = (xhr.responseJSON && xhr.responseJSON.erro) ? xhr.responseJSON.erro : "Erro ao comunicar com o servidor.";
        $("#chatBox").append('<div class="msg"><div class="av">R</div><div class="bubble" style="color:var(--destructive);">' + escapeHtml(msg) + '</div></div>');
        scrollBottom();
      },
      complete: function () {
        enviando = false;
        $("#chatInput").prop("disabled", false).focus();
        $("#btnEnviarChat").prop("disabled", false).text("Enviar");
      }
    });
  }

  function registrarFeedback(msgId, avaliacao, comentario) {
    $.ajax({
      type: "POST",
      url: ctx + "/cliente/chatbot/feedback",
      data: { mensagemId: msgId, avaliacao: avaliacao, comentario: comentario || "" },
      dataType: "json",
      success: function (res) {
        if (!res.sucesso) return;
        var $bar = $('.feedback-bar[data-msg-id="' + msgId + '"]');
        $bar.find(".btn-fb-util").toggleClass("ativo-util", avaliacao === "UTIL");
        $bar.find(".btn-fb-nao-util").toggleClass("ativo-nao-util", avaliacao === "NAO_UTIL");
        $bar.attr("data-avaliacao-atual", avaliacao);

        var label = avaliacao === "UTIL" ? "Útil" : "Não útil";
        var extra = (comentario && $.trim(comentario)) ? ' — "' + escapeHtml(comentario) + '"' : "";
        $bar.find(".fb-status").html('Avaliado como <strong>' + label + '</strong>' + extra);

        if (avaliacao === "NAO_UTIL" && !comentario) {
          $bar.find(".fb-comment-wrap").addClass("show");
        } else {
          $bar.find(".fb-comment-wrap").removeClass("show");
        }
      }
    });
  }

  $("#btnEnviarChat").on("click", function () {
    enviarMensagem($("#chatInput").val());
  });

  $("#chatInput").on("keypress", function (e) {
    if (e.which === 13) {
      e.preventDefault();
      enviarMensagem($(this).val());
    }
  });

  $(document).on("click", ".btn-fb", function () {
    var msgId = $(this).attr("data-msg-id");
    var val = $(this).attr("data-val");
    registrarFeedback(msgId, val, "");
  });

  $(document).on("click", ".btn-fb-salvar-comentario", function () {
    var msgId = $(this).attr("data-msg-id");
    var $bar = $('.feedback-bar[data-msg-id="' + msgId + '"]');
    var aval = $bar.attr("data-avaliacao-atual") || "NAO_UTIL";
    var coment = $bar.find(".fb-comment-input").val();
    registrarFeedback(msgId, aval, coment);
  });
})();
</script>
</body>
</html>
