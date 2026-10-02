package br.com.livraria.controle;

import br.com.livraria.dao.LivroDAO;
import br.com.livraria.dominio.EntidadeDominio;
import br.com.livraria.dominio.Livro;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet("/cliente/catalogo")
public class CatalogoServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        LivroDAO livroDao = new LivroDAO();
        List<EntidadeDominio> livros = livroDao.consultar(new Livro());
        req.setAttribute("livros", livros);
        
        req.getRequestDispatcher("/WEB-INF/views/cliente/catalogo.jsp").forward(req, resp);
    }
}