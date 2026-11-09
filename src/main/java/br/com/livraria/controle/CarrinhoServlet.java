package br.com.livraria.controle;

import br.com.livraria.dao.BloqueioEstoqueDAO;
import br.com.livraria.dao.LivroDAO;
import br.com.livraria.dominio.Carrinho;
import br.com.livraria.dominio.EntidadeDominio;
import br.com.livraria.dominio.ItemCarrinho;
import br.com.livraria.dominio.Livro;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/cliente/carrinho/*")
public class CarrinhoServlet extends HttpServlet {

    private BloqueioEstoqueDAO bloqueioDAO = new BloqueioEstoqueDAO();
    private LivroDAO livroDAO = new LivroDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getPathInfo();
        Carrinho carrinho = obterCarrinhoSessao(req);

        // Suporte para simulação de expiração de teste ou tempo real
        if ("true".equalsIgnoreCase(req.getParameter("simularExpiracao")) || (action != null && action.equals("/expirar"))) {
            carrinho.setTempoLimiteSegundos(0);
            carrinho.verificarEProcessarExpiracao();
            bloqueioDAO.desbloquearSessao(req.getSession().getId());
            resp.sendRedirect(req.getContextPath() + "/cliente/carrinho");
            return;
        }

        // Verifica se o tempo de bloqueio expirou por decurso de prazo
        if (carrinho.verificarEProcessarExpiracao()) {
            bloqueioDAO.desbloquearSessao(req.getSession().getId());
        }

        if (action == null || action.equals("/")) {
            req.getRequestDispatcher("/WEB-INF/views/cliente/carrinho.jsp").forward(req, resp);
        } else if (action.equals("/remover")) {
            removerItem(req, resp);
        } else if (action.equals("/readicionar")) {
            readicionarItem(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getPathInfo();
        if (action != null && action.equals("/adicionar")) {
            adicionarItem(req, resp);
        } else if (action != null && action.equals("/atualizar")) {
            atualizarItem(req, resp);
        } else if (action != null && action.equals("/remover")) {
            removerItem(req, resp);
        } else if (action != null && action.equals("/readicionar")) {
            readicionarItem(req, resp);
        } else if (action != null && action.equals("/calcular_frete")) {
            calcularFrete(req, resp);
        }
    }

    private void adicionarItem(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try {
            Integer livroId = Integer.parseInt(req.getParameter("livroId"));
            Integer quantidade = Integer.parseInt(req.getParameter("quantidade"));

            Livro livro = livroDAO.consultarPorId(livroId);
            if (livro == null) {
                throw new IllegalArgumentException("Livro não encontrado.");
            }

            Carrinho carrinho = obterCarrinhoSessao(req);
            String sessionId = req.getSession().getId();

            // Validação de estoque considerando outras sessões
            int disponivel = bloqueioDAO.obterEstoqueDisponivel(livroId, sessionId);
            int quantidadeAtualNoCarrinho = carrinho.getItens().stream()
                    .filter(i -> i.getLivro().getId().equals(livroId))
                    .mapToInt(ItemCarrinho::getQuantidade).sum();

            if ((quantidadeAtualNoCarrinho + quantidade) > disponivel) {
                throw new IllegalArgumentException("Quantidade solicitada (" + (quantidadeAtualNoCarrinho + quantidade) + 
                        ") maior que o estoque disponível (" + disponivel + ").");
            }

            carrinho.adicionarItem(livro, quantidade);

            // Bloqueia temporariamente o item no banco (RN0044)
            ItemCarrinho itemAtualizado = carrinho.getItens().stream()
                    .filter(i -> i.getLivro().getId().equals(livroId))
                    .findFirst().orElse(null);
            if (itemAtualizado != null) {
                bloqueioDAO.bloquear(sessionId, livroId, itemAtualizado.getQuantidade());
            }

            if ("XMLHttpRequest".equals(req.getHeader("X-Requested-With"))) {
                resp.setStatus(HttpServletResponse.SC_OK);
                return;
            }
        } catch (Exception e) {
            if ("XMLHttpRequest".equals(req.getHeader("X-Requested-With"))) {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                resp.setCharacterEncoding("UTF-8");
                resp.getWriter().write(e.getMessage());
                return;
            }
            req.getSession().setAttribute("erro_carrinho", e.getMessage());
        }
        String referer = req.getHeader("Referer");
        resp.sendRedirect(referer != null ? referer : req.getContextPath() + "/cliente/carrinho");
    }

    private void atualizarItem(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            Integer livroId = Integer.parseInt(req.getParameter("livroId"));
            Integer quantidade = Integer.parseInt(req.getParameter("quantidade"));
            Carrinho carrinho = obterCarrinhoSessao(req);
            String sessionId = req.getSession().getId();

            int disponivel = bloqueioDAO.obterEstoqueDisponivel(livroId, sessionId);
            if (quantidade > disponivel) {
                throw new IllegalArgumentException("Quantidade excede o estoque disponível (" + disponivel + ").");
            }

            carrinho.atualizarItem(livroId, quantidade);
            bloqueioDAO.bloquear(sessionId, livroId, quantidade);

            if ("XMLHttpRequest".equals(req.getHeader("X-Requested-With"))) {
                resp.setContentType("application/json");
                resp.setCharacterEncoding("UTF-8");

                java.util.Locale ptBR = new java.util.Locale("pt", "BR");
                ItemCarrinho itemAtualizado = carrinho.getItens().stream()
                        .filter(i -> i.getLivro().getId().equals(livroId)).findFirst().orElse(null);

                String sub = String.format(ptBR, "R$ %,.2f", itemAtualizado != null ? itemAtualizado.getSubtotal() : 0);
                String tot = String.format(ptBR, "R$ %,.2f", carrinho.getTotal());

                resp.getWriter().write(String.format("{\"itemSubtotal\": \"%s\", \"cartTotal\": \"%s\"}", sub, tot));
                return;
            }
        } catch (Exception e) {
            if ("XMLHttpRequest".equals(req.getHeader("X-Requested-With"))) {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                resp.setCharacterEncoding("UTF-8");
                resp.getWriter().write(e.getMessage());
                return;
            }
            req.getSession().setAttribute("erro_carrinho", e.getMessage());
        }
        resp.sendRedirect(req.getContextPath() + "/cliente/carrinho");
    }

    private void removerItem(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            Integer livroId = Integer.parseInt(req.getParameter("livroId"));
            Carrinho carrinho = obterCarrinhoSessao(req);
            carrinho.removerItem(livroId);
            bloqueioDAO.desbloquearSessaoELivro(req.getSession().getId(), livroId);

            if ("XMLHttpRequest".equals(req.getHeader("X-Requested-With"))) {
                req.getRequestDispatcher("/WEB-INF/views/cliente/carrinho.jsp").forward(req, resp);
                return;
            }
        } catch (Exception e) {
            if ("XMLHttpRequest".equals(req.getHeader("X-Requested-With"))) {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                resp.setCharacterEncoding("UTF-8");
                resp.getWriter().write(e.getMessage());
                return;
            }
            req.getSession().setAttribute("erro_carrinho", e.getMessage());
        }
        String referer = req.getHeader("Referer");
        resp.sendRedirect(referer != null ? referer : req.getContextPath() + "/cliente/carrinho");
    }

    private void readicionarItem(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try {
            Integer livroId = Integer.parseInt(req.getParameter("livroId"));
            Carrinho carrinho = obterCarrinhoSessao(req);
            Livro livro = livroDAO.consultarPorId(livroId);
            String sessionId = req.getSession().getId();

            if (livro != null) {
                int disponivel = bloqueioDAO.obterEstoqueDisponivel(livroId, sessionId);
                if (disponivel > 0) {
                    carrinho.readicionarItem(livroId, livro);
                    ItemCarrinho it = carrinho.getItens().stream().filter(i -> i.getLivro().getId().equals(livroId)).findFirst().orElse(null);
                    if (it != null) {
                        bloqueioDAO.bloquear(sessionId, livroId, it.getQuantidade());
                    }
                } else {
                    req.getSession().setAttribute("erro_carrinho", "Livro não disponível em estoque no momento.");
                }
            }
        } catch (Exception e) {
            req.getSession().setAttribute("erro_carrinho", e.getMessage());
        }
        resp.sendRedirect(req.getContextPath() + "/cliente/carrinho");
    }

    private Carrinho obterCarrinhoSessao(HttpServletRequest req) {
        HttpSession session = req.getSession();
        Carrinho carrinho = (Carrinho) session.getAttribute("carrinho");
        if (carrinho == null) {
            carrinho = new Carrinho();
            session.setAttribute("carrinho", carrinho);
        }
        return carrinho;
    }

    private void calcularFrete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try {
            String estado = req.getParameter("estado");
            Carrinho carrinho = obterCarrinhoSessao(req);

            double taxaManuseio = 10.0;
            int quantidadeTotalLivros = carrinho.getItens().stream().mapToInt(ItemCarrinho::getQuantidade).sum();
            double fatorPeso = quantidadeTotalLivros * 2.50;

            double fatorRegional = 0.0;
            if (estado != null) {
                String uf = estado.toUpperCase().trim();
                if (uf.matches("PR|SC|RS|MS|MT|GO|DF")) {
                    fatorRegional = 15.0;
                } else if (uf.matches("BA|SE|AL|PE|PB|RN|CE|PI|MA|TO|PA|AP|RR|AM|AC|RO")) {
                    fatorRegional = 30.0;
                }
            }

            double valorFrete = taxaManuseio + fatorPeso + fatorRegional;
            carrinho.setFrete(valorFrete);

            resp.setContentType("application/json");
            resp.setCharacterEncoding("UTF-8");

            java.util.Locale ptBR = new java.util.Locale("pt", "BR");
            String freteFormatado = String.format(ptBR, "R$ %,.2f", valorFrete);
            String subtotalFormatado = String.format(ptBR, "R$ %,.2f", carrinho.getSubtotal());
            String totalFormatado = String.format(ptBR, "R$ %,.2f", carrinho.getTotal());

            resp.getWriter().write(String.format(java.util.Locale.US,
                "{\"valorFrete\": \"%s\", \"freteNum\": %.2f, \"subTotal\": \"%s\", \"subTotalNum\": %.2f, \"cartTotal\": \"%s\", \"cartTotalNum\": %.2f}",
                freteFormatado, valorFrete, subtotalFormatado, carrinho.getSubtotal(), totalFormatado, carrinho.getTotal()));
        } catch (Exception e) {
            e.printStackTrace();
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
}
