package br.com.livraria.controle;

import br.com.livraria.dao.LivroDAO;
import br.com.livraria.dominio.Carrinho;
import br.com.livraria.dominio.EntidadeDominio;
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

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getPathInfo();
        if (action == null || action.equals("/")) {
            // Apenas renderiza a tela do carrinho
            req.getRequestDispatcher("/WEB-INF/views/cliente/carrinho.jsp").forward(req, resp);
        } else if (action.equals("/remover")) {
            // Para permitir links GET de remocao (embora o ideal seja POST, simplificaremos)
            removerItem(req, resp);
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
        } else if (action != null && action.equals("/calcular_frete")) {
            calcularFrete(req, resp);
        }
    }

        private void adicionarItem(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try {
            Integer livroId = Integer.parseInt(req.getParameter("livroId"));
            Integer quantidade = Integer.parseInt(req.getParameter("quantidade"));

            Livro filtro = new Livro();
            filtro.setId(livroId);

            LivroDAO dao = new LivroDAO();
            List<EntidadeDominio> result = dao.consultar(filtro);

            if (!result.isEmpty()) {
                Livro livro = (Livro) result.get(0);
                Carrinho carrinho = obterCarrinhoSessao(req);
                carrinho.adicionarItem(livro, quantidade);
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

        private void removerItem(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            Integer livroId = Integer.parseInt(req.getParameter("livroId"));
            Carrinho carrinho = obterCarrinhoSessao(req);
            carrinho.removerItem(livroId);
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

                private void atualizarItem(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            Integer livroId = Integer.parseInt(req.getParameter("livroId"));
            Integer quantidade = Integer.parseInt(req.getParameter("quantidade"));
            Carrinho carrinho = obterCarrinhoSessao(req);
            carrinho.atualizarItem(livroId, quantidade);
            if ("XMLHttpRequest".equals(req.getHeader("X-Requested-With"))) {
                resp.setContentType("application/json");
                resp.setCharacterEncoding("UTF-8");
                
                java.util.Locale ptBR = new java.util.Locale("pt", "BR");
                br.com.livraria.dominio.ItemCarrinho itemAtualizado = carrinho.getItens().stream()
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
            
            // Regra de Negócio de Frete
            double taxaManuseio = 10.0;
            
            int quantidadeTotalLivros = carrinho.getItens().stream().mapToInt(br.com.livraria.dominio.ItemCarrinho::getQuantidade).sum();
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
            String totalFormatado = String.format(ptBR, "R$ %,.2f", carrinho.getTotal());
            
            resp.getWriter().write(String.format("{\"valorFrete\": \"%s\", \"cartTotal\": \"%s\"}", freteFormatado, totalFormatado));
            
        } catch (Exception e) {
            e.printStackTrace();
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
}