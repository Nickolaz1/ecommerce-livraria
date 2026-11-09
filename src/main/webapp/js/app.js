var clienteLinks = [
  { href: "/cliente/catalogo", label: "Catálogo" },
  { href: "/cliente/pedidos", label: "Meus Pedidos" },
  { href: "/cliente/trocas", label: "Trocas" },
  { href: "/cliente/cupons", label: "Cupons" },
  { href: "/cliente/conta", label: "Minha Conta" },
  { href: "/cliente/cadastro", label: "Cadastro" }
];

var adminLinks = [
  { href: "/admin/index", label: "Dashboard" },
  { href: "/admin/pedidos", label: "Pedidos" },
  { href: "/admin/clientes", label: "Clientes" },
  { href: "/admin/trocas", label: "Trocas" },
  { href: "/admin/cupons", label: "Cupons" }
];

function currentPath() {
  return window.location.pathname;
}

function isAdmin() {
  return currentPath().indexOf("/admin") !== -1;
}

function buildHeader() {
  var admin = isAdmin();
  var nav = "";
  if (!admin) {
    nav = '<nav class="nav">' + clienteLinks.map(function (l) {
      var on = currentPath() === l.href ? " active" : "";
      return '<a class="' + on.trim() + '" href="' + l.href + '">' + l.label + "</a>";
    }).join("") + "</nav>";
  }

  var cart = admin ? "" :
    '<a class="cart-link" href="/cliente/carrinho" aria-label="Carrinho">' +
    '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">' +
    '<circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/>' +
    '<path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/></svg>' +
    '<span class="dot"></span></a>';

  return '' +
    '<header class="site-header"><div class="wrap bar">' +
      '<div class="row gap-6">' +
        '<a class="brand" href="' + (admin ? "/admin/index" : "/cliente/catalogo") + '">Livraria Raízes</a>' +
        nav +
      "</div>" +
      '<div class="row gap-3">' +
        '<div class="switch">' +
          '<a class="' + (admin ? "" : "on") + '" href="' + "/cliente/catalogo" + '">Cliente</a>' +
          '<a class="' + (admin ? "on" : "") + '" href="' + "/admin/index" + '">Admin</a>' +
        "</div>" + cart +
      "</div>" +
    "</div></header>";
}

function buildFooter() {
  return '' +
    '<footer class="site-footer"><div class="wrap">' +
      '<div class="cols">' +
        "<div><h2>Livraria Raízes</h2>" +
        '<p class="lead">Promovendo a cultura e o hábito da leitura através de uma curadoria artesanal desde 2012.</p></div>' +
        '<div class="links">' +
          "<div><p>Menu</p><ul><li>Catálogo</li><li>Lançamentos</li><li>Eventos</li></ul></div>" +
          "<div><p>Suporte</p><ul><li>Trocas e Devoluções</li><li>Envio</li><li>Chat</li></ul></div>" +
        "</div>" +
      "</div>" +
      '<div class="copy">&copy; 2026 Raízes Livraria Ltda. Feito com amor por leitores.</div>' +
    "</div></footer>";
}

function buildAdminNav() {
  return '<nav class="admin-nav">' + adminLinks.map(function (l) {
    var on = currentPath() === l.href ? " active" : "";
    return '<a class="' + on.trim() + '" href="' + l.href + '">' + l.label + "</a>";
  }).join("") + "</nav>";
}

function buildChatFab() {
  return '<a class="chat-fab" href="' + "/cliente/chatbot" + '" aria-label="Chatbot de recomendação">' +
    '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">' +
    '<path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/></svg></a>';
}

/* Gráfico de linhas — evolução do volume de vendas */
function buildSalesChart($el) {
  var vendas = [42, 58, 51, 74, 66, 92, 84, 110, 98, 128, 118, 145];
  var trocas = [5, 8, 6, 10, 9, 12, 7, 14, 11, 9, 13, 10];
  var meses = ["Jan", "Fev", "Mar", "Abr", "Mai", "Jun", "Jul", "Ago", "Set", "Out", "Nov", "Dez"];
  var W = 900, H = 260, PAD = 36, MAX = 160;
  var innerW = W - PAD * 2, innerH = H - PAD * 2;

  function px(i, n) { return PAD + (i / (n - 1)) * innerW; }
  function py(v) { return PAD + innerH - (v / MAX) * innerH; }
  function points(arr) {
    return arr.map(function (v, i) { return px(i, arr.length) + "," + py(v); }).join(" ");
  }

  var svg = '<svg viewBox="0 0 ' + W + " " + H + '" style="width:100%">';
  [0, 40, 80, 120, 160].forEach(function (g) {
    var y = py(g);
    svg += '<line x1="' + PAD + '" x2="' + (W - PAD) + '" y1="' + y + '" y2="' + y + '" stroke="var(--border)" stroke-dasharray="3 4"/>';
    svg += '<text x="' + (PAD - 8) + '" y="' + (y + 4) + '" text-anchor="end" font-size="10" fill="var(--muted-foreground)">' + g + "</text>";
  });
  svg += '<polyline points="' + points(vendas) + '" fill="none" stroke="var(--leaf)" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/>';
  svg += '<polyline points="' + points(trocas) + '" fill="none" stroke="var(--clay)" stroke-width="2.5" stroke-linejoin="round" stroke-linecap="round"/>';
  vendas.forEach(function (v, i) {
    svg += '<circle cx="' + px(i, vendas.length) + '" cy="' + py(v) + '" r="4" fill="var(--leaf)" stroke="var(--card)" stroke-width="2"/>';
  });
  meses.forEach(function (m, i) {
    svg += '<text x="' + px(i, meses.length) + '" y="' + (H - 8) + '" text-anchor="middle" font-size="10" fill="var(--muted-foreground)">' + m + "</text>";
  });
  svg += "</svg>";

  $el.html(
    '<div class="chart-card">' +
      '<div class="between" style="margin-bottom:1.5rem">' +
        '<h4 class="small muted" style="text-transform:uppercase;letter-spacing:.15em;font-weight:500">Evolução do Volume de Vendas (Mensal)</h4>' +
        '<div class="legend"><span><span class="k k-vendas"></span>Vendas</span><span><span class="k k-trocas"></span>Trocas</span></div>' +
      "</div>" + svg +
      '<div class="row gap-6 small muted" style="margin-top:1rem">' +
        "<span>Pico do ano: <strong style=\"color:var(--foreground)\">145 livros em Dezembro</strong></span>" +
        "<span>Crescimento anual: <strong class=\"leaf\">+24,8%</strong></span>" +
      "</div>" +
    "</div>"
  );
}

$(function () {
  $("#site-header").html(buildHeader());
  $("#site-footer").html(buildFooter());
  $("#admin-nav").html(buildAdminNav());
  $("#chat-fab").html(buildChatFab());
  // Gráfico gerenciado dinamicamente via AnaliseServlet no Dashboard

  /* interações simples do protótipo */
  $(document).on("click", ".qty button", function () {
    var $val = $(this).siblings(".qty-val");
    var n = parseInt($val.text(), 10) || 1;
    n = $(this).hasClass("minus") ? Math.max(1, n - 1) : n + 1;
    $val.text(n);
  });

  $(document).on("click", ".chat-send", function () {
    var $input = $(".chat-input input");
    var txt = $.trim($input.val());
    if (!txt) return;
    $(".chat-box").append('<div class="msg me"><div class="bubble">' + $("<div>").text(txt).html() + "</div></div>");
    $input.val("");
  });
});

$(function () {
  // Mascaras e ViaCEP (Adicionados Globalmente)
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

$(function () {
  // Fechar modais ao clicar fora
  $(window).on("click", function(event) {
      if ($(event.target).hasClass("modal")) {
          $(event.target).hide();
      }
  });
});

$(function() {
  // Mascara Global para CPF
  $(document).on('input', '#cpfEdit', function(e) {
      let v = e.target.value.replace(/\D/g, "");
      if (v.length > 11) v = v.substring(0, 11);
      if (v.length > 9) v = v.replace(/(\d{3})(\d{3})(\d{3})(\d{2})/, "$1.$2.$3-$4");
      else if (v.length > 6) v = v.replace(/(\d{3})(\d{3})(\d{1,3})/, "$1.$2.$3");
      else if (v.length > 3) v = v.replace(/(\d{3})(\d{1,3})/, "$1.$2");
      e.target.value = v;
  });

  // Mascara Global para Telefone
  function formatPhoneEditGlobal() {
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
  $(document).on('input', '#telefoneEdit', formatPhoneEditGlobal);
  $(document).on('change', '#tipo_telefoneEdit', formatPhoneEditGlobal);
  
  $(function() {
      if($('#telefoneEdit').length) {
          formatPhoneEditGlobal();
      }
  });

});

$(function() {
  // AJAX Add to Cart (Catálogo)
  $(document).on("submit", "form[action*='/cliente/carrinho/adicionar']", function(e) {
    e.preventDefault();
    var $form = $(this);
    var $btn = $form.find("button[type='submit']");
    var originalText = $btn.text();
    $btn.text("Adicionado!").css("color", "var(--leaf)");
    setTimeout(function() {
        $btn.text(originalText).css("color", "");
    }, 2000);

    $.ajax({
      type: "POST",
      url: $form.attr("action"),
      data: $form.serialize(),
      success: function() {
        // Success silently in background
      },
      error: function(xhr) {
        alert(xhr.responseText || "Erro ao adicionar.");
        $btn.text(originalText).css("color", "");
      }
    });
  });

    // AJAX Update Cart (Carrinho)
  $(document).on("change", "form[action*='/cliente/carrinho/atualizar'] input[name='quantidade']", function(e) {
    var $form = $(this).closest("form");
    $.ajax({
      type: "POST",
      url: $form.attr("action"),
      data: $form.serialize(),
      dataType: "json",
      success: function(data) {
        $form.closest(".between").find(".item-subtotal-val").text(data.itemSubtotal);
        $(".cart-total-val").text(data.cartTotal);
      },
      error: function(xhr) {
        alert(xhr.responseText || "Estoque insuficiente.");
        window.location.reload();
      }
    });
  });
  
  // AJAX Remove Item (Carrinho)
  $(document).on("submit", "form[action*='/cliente/carrinho/remover']", function(e) {
    e.preventDefault();
    var $form = $(this);
    $.ajax({
      type: "POST",
      url: $form.attr("action"),
      data: $form.serialize(),
      success: function(data) {
        var newGrid = $(data).find(".cart-grid").html();
        if (newGrid) {
            $(".cart-grid").html(newGrid);
        } else {
            window.location.reload();
        }
      },
      error: function(xhr) {
        alert(xhr.responseText || "Erro ao remover.");
        window.location.reload();
      }
    });
  });
    // AJAX Update Freight
  function atualizarFrete() {
    var $selecionado = $("input[name='enderecoId']:checked");
    if ($selecionado.length === 0) return;
    
    var estado = $selecionado.attr("data-estado");
    var basePath = window.location.pathname.substring(0, window.location.pathname.indexOf("/cliente/"));
    var urlFrete = (basePath ? basePath : "") + "/cliente/carrinho/calcular_frete";
    
    $.ajax({
      type: "POST",
      url: urlFrete,
      data: { estado: estado },
      dataType: "json",
      success: function(data) {
        $(".frete-val").text(data.valorFrete);
        $(".cart-subtotal-val").text(data.subTotal);
        
        var freteNum = (data.freteNum !== undefined) ? data.freteNum : parseFloat(data.valorFrete.replace(/[^\d,]/g, '').replace(',', '.'));
        if ($("#summaryFreteText").length) {
          $("#summaryFreteText").attr("data-frete", freteNum);
        }
        
        if (typeof window.recalcularResumoCheckout === "function") {
          window.recalcularResumoCheckout(freteNum);
        } else {
          $(".cart-total-val").text(data.cartTotal);
        }
      }
    });
  }

  $(document).on("click", ".addr", function (e) {
    $(".addr").removeClass("selected");
    var $label = $(this).addClass("selected");
    var $radio = $label.find('input[type="radio"]');
    if (!$(e.target).is('input[type="radio"]')) {
      $radio.prop("checked", true);
    }
    atualizarFrete();
  });

  $(document).on("change", "input[name='enderecoId']", function() {
    atualizarFrete();
  });
  
  if (window.location.pathname.indexOf("/cliente/checkout") !== -1) {
    atualizarFrete();
  }

});
