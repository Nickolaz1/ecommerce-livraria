package br.com.livraria.controle;

import br.com.livraria.dao.BloqueioEstoqueDAO;
import br.com.livraria.dao.ClienteDAO;
import br.com.livraria.dao.CupomDAO;
import br.com.livraria.dao.LivroDAO;
import br.com.livraria.dao.NotificacaoDAO;
import br.com.livraria.dao.PedidoDAO;
import br.com.livraria.dominio.Carrinho;
import br.com.livraria.dominio.CartaoCredito;
import br.com.livraria.dominio.Cliente;
import br.com.livraria.dominio.Cupom;
import br.com.livraria.dominio.EntidadeDominio;
import br.com.livraria.dominio.ItemCarrinho;
import br.com.livraria.dominio.ItemPedido;
import br.com.livraria.dominio.Livro;
import br.com.livraria.dominio.Notificacao;
import br.com.livraria.dominio.Pedido;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.stream.Collectors;

@WebServlet("/cliente/checkout")
public class CheckoutServlet extends HttpServlet {

    private ClienteDAO clienteDAO = new ClienteDAO();
    private CupomDAO cupomDAO = new CupomDAO();
    private PedidoDAO pedidoDAO = new PedidoDAO();
    private LivroDAO livroDAO = new LivroDAO();
    private BloqueioEstoqueDAO bloqueioDAO = new BloqueioEstoqueDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Cliente filtroCli = new Cliente(); 
        filtroCli.setRanking(null); 
        List<EntidadeDominio> clientes = clienteDAO.consultar(filtroCli);
        
        if (!clientes.isEmpty()) {
            int lastId = clientes.get(clientes.size() - 1).getId(); 
            Cliente logado = clienteDAO.consultarPorId(lastId);
            req.setAttribute("cliente", logado);
            req.setAttribute("bandeiras", clienteDAO.consultarBandeiras());
            
            Cupom filtroCupom = new Cupom();
            filtroCupom.setClienteId(lastId);
            req.setAttribute("cupons", cupomDAO.consultar(filtroCupom));
        } else {
            req.setAttribute("cupons", cupomDAO.consultar(new Cupom()));
        }
        
        req.getRequestDispatcher("/WEB-INF/views/cliente/checkout.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String enderecoIdStr = req.getParameter("enderecoId");
            if (enderecoIdStr == null || enderecoIdStr.trim().isEmpty()) {
                throw new Exception("Endereço de entrega não selecionado.");
            }
            int enderecoId = Integer.parseInt(enderecoIdStr);

            Cliente filtroCli = new Cliente(); 
            filtroCli.setRanking(null); 
            List<EntidadeDominio> clientes = clienteDAO.consultar(filtroCli);
            if (clientes.isEmpty()) {
                throw new Exception("Cliente não encontrado.");
            }
            Cliente clienteLogado = (Cliente) clientes.get(clientes.size() - 1);
            int clienteId = clienteLogado.getId();

            Carrinho carrinho = (Carrinho) req.getSession().getAttribute("carrinho");
            if (carrinho == null || carrinho.getItens().isEmpty()) {
                throw new Exception("Carrinho vazio.");
            }

            // 1. RN0032: Revalidar o estoque físico de cada item antes de fechar o pedido
            List<String> alertasEstoque = new ArrayList<>();
            List<ItemCarrinho> itensIndisponiveis = new ArrayList<>();
            for (ItemCarrinho ic : carrinho.getItens()) {
                Livro lAtual = livroDAO.consultarPorId(ic.getLivro().getId());
                int disp = (lAtual != null && lAtual.getQuantidadeEmEstoque() != null) ? lAtual.getQuantidadeEmEstoque() : 0;
                if (disp <= 0) {
                    itensIndisponiveis.add(ic);
                    alertasEstoque.add("O livro '" + ic.getLivro().getTitulo() + "' ficou indisponível em estoque e foi removido automaticamente do carrinho.");
                } else if (disp < ic.getQuantidade()) {
                    ic.setQuantidade(disp);
                    ic.getLivro().setQuantidadeEmEstoque(disp);
                    alertasEstoque.add("O estoque do livro '" + ic.getLivro().getTitulo() + "' mudou e sua quantidade no carrinho foi atualizada automaticamente para " + disp + " unidade(s).");
                }
            }
            if (!itensIndisponiveis.isEmpty()) {
                carrinho.getItens().removeAll(itensIndisponiveis);
            }
            if (!alertasEstoque.isEmpty()) {
                throw new Exception(String.join(" ", alertasEstoque));
            }

            // 2. Processamento das formas de pagamento e cupons
            String cupomPromoCodigo = req.getParameter("cupomPromocional");
            String[] cartoesSelecionados = req.getParameterValues("cartoesSelecionados");
            String[] cuponsTrocaSelecionados = req.getParameterValues("cuponsTrocaSelecionados");

            double subtotal = carrinho.getSubtotal();
            double frete = carrinho.getFrete() != null ? carrinho.getFrete() : 0.0;
            double descontoPromo = 0.0;
            double somaCupons = 0.0;
            double somaCartoes = 0.0;

            // Validação de Cupom Promocional (RN0033: no máximo um)
            if (cupomPromoCodigo != null && !cupomPromoCodigo.trim().isEmpty()) {
                Cupom promo = cupomDAO.consultarPorCodigo(cupomPromoCodigo);
                if (promo == null || Boolean.TRUE.equals(promo.getUsado())) {
                    throw new Exception("Cupom promocional inválido ou já utilizado.");
                }
                if ("PORCENTAGEM".equalsIgnoreCase(promo.getTipoDesconto())) {
                    descontoPromo = subtotal * (promo.getValor() / 100.0);
                } else {
                    descontoPromo = promo.getValor();
                }
                if (descontoPromo > subtotal) {
                    descontoPromo = subtotal;
                }
            }

            double totalCompra = Math.max(0.0, subtotal - descontoPromo) + frete;

            // Validação de Cupons de Troca
            List<Cupom> cuponsTrocaUsados = new ArrayList<>();
            if (cuponsTrocaSelecionados != null) {
                for (String cCod : cuponsTrocaSelecionados) {
                    Cupom ct = cupomDAO.consultarPorCodigo(cCod);
                    if (ct != null && !Boolean.TRUE.equals(ct.getUsado())) {
                        somaCupons += ct.getValor();
                        cuponsTrocaUsados.add(ct);
                    }
                }
            }

            // Validação de Cartões de Crédito (RN0034 e RN0035)
            boolean reprovarPagamento = "true".equalsIgnoreCase(req.getParameter("reprovarPagamento"));

            if (cartoesSelecionados != null) {
                for (String cidStr : cartoesSelecionados) {
                    String valStr = req.getParameter("valorCartao_" + cidStr);
                    double val = (valStr != null && !valStr.trim().isEmpty()) ? Double.parseDouble(valStr) : 0.0;
                    somaCartoes += val;

                    if (val < 10.0 && somaCupons == 0 && descontoPromo == 0) {
                        throw new Exception("O valor mínimo para pagamento em cartão de crédito é R$ 10,00.");
                    }

                    // Verificar se o cartão é de teste para reprovação
                    int cid = Integer.parseInt(cidStr);
                    CartaoCredito cc = clienteLogado.getCartoes().stream()
                            .filter(c -> c.getId().equals(cid)).findFirst().orElse(null);
                    if (cc != null) {
                        if (cc.getNomeImpresso() != null && cc.getNomeImpresso().toUpperCase().contains("REPROVADO")) {
                            reprovarPagamento = true;
                        }
                        if (cc.getNumero() != null && cc.getNumero().endsWith("9999")) {
                            reprovarPagamento = true;
                        }
                    }
                }
            }

            // RN0036: Se os cupons de troca superarem a compra, gerar novo cupom de troca com a diferença
            Cupom cupomTrocoGerado = null;
            if (somaCupons > totalCompra + 0.009) {
                double troco = somaCupons - totalCompra;
                cupomTrocoGerado = new Cupom();
                cupomTrocoGerado.setCodigo("TROCO" + (System.currentTimeMillis() % 1000000));
                cupomTrocoGerado.setTipo("TROCA");
                cupomTrocoGerado.setTipoDesconto("VALOR");
                cupomTrocoGerado.setValor(Math.round(troco * 100.0) / 100.0);
                // Validade de 1 ano
                java.util.Calendar cal = java.util.Calendar.getInstance();
                cal.add(java.util.Calendar.YEAR, 1);
                cupomTrocoGerado.setValidade(cal.getTime());
                cupomTrocoGerado.setUsado(false);
                cupomTrocoGerado.setClienteId(clienteId);
                cupomDAO.salvar(cupomTrocoGerado);
                br.com.livraria.util.LogTransacaoUtil.registrar(clienteLogado.getNome(), "INSERT", "Cupom", "Cupom de troco gerado: " + cupomTrocoGerado.getCodigo() + " (R$ " + cupomTrocoGerado.getValor() + ")");
            }

            // 3. RF0037: Ao finalizar a compra, definir inicialmente o status EM PROCESSAMENTO
            Pedido pedido = new Pedido();
            pedido.setClienteId(clienteId);
            pedido.setEnderecoId(enderecoId);
            pedido.setSubtotal(new BigDecimal(String.valueOf(carrinho.getSubtotal())));
            pedido.setFrete(new BigDecimal(String.valueOf(carrinho.getFrete())));
            pedido.setTotal(new BigDecimal(String.valueOf(Math.round(totalCompra * 100.0) / 100.0)));
            pedido.setStatus("EM_PROCESSAMENTO");
            pedido.setDataPedido(new Date());

            List<ItemPedido> itensPedido = carrinho.getItens().stream().map(ic -> {
                ItemPedido ip = new ItemPedido();
                ip.setLivro(ic.getLivro());
                ip.setQuantidade(ic.getQuantidade());
                ip.setPrecoUnitario(new BigDecimal(String.valueOf(ic.getLivro().getPrecoVenda())));
                return ip;
            }).collect(Collectors.toList());

            pedido.setItens(itensPedido);

            // Grava o pedido inicialmente com status EM_PROCESSAMENTO (RF0037)
            pedidoDAO.salvar(pedido);
            br.com.livraria.util.LogTransacaoUtil.registrar(clienteLogado.getNome(), "INSERT", "Pedido", "Pedido #" + pedido.getId() + " criado com status EM_PROCESSAMENTO");

            // 4. RN0037 e RN0038: Validação de pagamento e transição para APROVADA ou REPROVADA
            String statusFinal = reprovarPagamento ? "REPROVADA" : "APROVADA";
            pedidoDAO.atualizarStatus(pedido.getId(), statusFinal);
            pedido.setStatus(statusFinal);
            br.com.livraria.util.LogTransacaoUtil.registrar("SISTEMA_OPERADORA", "UPDATE", "Pedido", "Pedido #" + pedido.getId() + " alterado de EM_PROCESSAMENTO para " + statusFinal);

            if ("REPROVADA".equals(statusFinal)) {
                NotificacaoDAO notifDAO = new NotificacaoDAO();
                notifDAO.salvar(new Notificacao(
                    clienteId,
                    "Compra Reprovada",
                    "A sua compra referente ao pedido #" + pedido.getId() + " foi reprovada pela operadora de cartão de crédito."
                ));
            }

            // 5. Se a compra foi APROVADA: baixa de estoque e consumo de cupons (RF0053, RN0028)
            if ("APROVADA".equals(statusFinal)) {
                for (ItemCarrinho ic : carrinho.getItens()) {
                    livroDAO.darBaixaEstoque(ic.getLivro().getId(), ic.getQuantidade());
                    br.com.livraria.util.LogTransacaoUtil.registrar("SISTEMA", "UPDATE", "Estoque", "Baixa de " + ic.getQuantidade() + " un. do livro ID " + ic.getLivro().getId());
                }
                if (cupomPromoCodigo != null && !cupomPromoCodigo.trim().isEmpty()) {
                    cupomDAO.marcarComoUsado(cupomPromoCodigo);
                }
                for (Cupom ct : cuponsTrocaUsados) {
                    cupomDAO.marcarComoUsado(ct.getCodigo());
                }
            }

            // Desbloqueia os itens temporários no banco
            bloqueioDAO.desbloquearSessao(req.getSession().getId());
            // Limpa o carrinho
            req.getSession().removeAttribute("carrinho");

            resp.setStatus(HttpServletResponse.SC_OK);
            resp.setContentType("application/json");
            resp.setCharacterEncoding("UTF-8");

            String msg = "APROVADA".equals(statusFinal) ? "Compra aprovada com sucesso!" : "Compra reprovada pela operadora de cartão de crédito.";
            String trocoInfo = cupomTrocoGerado != null ? ", novo cupom de troca no valor de R$ " + String.format("%.2f", cupomTrocoGerado.getValor()) + " gerado (" + cupomTrocoGerado.getCodigo() + ")" : "";

            resp.getWriter().write(String.format("{\"status\": \"%s\", \"mensagem\": \"%s%s\"}", statusFinal, msg, trocoInfo));

        } catch (Exception e) {
            e.printStackTrace();
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.setCharacterEncoding("UTF-8");
            resp.getWriter().write(e.getMessage() != null ? e.getMessage() : "Erro inesperado ao processar compra.");
        }
    }
}
