package br.com.livraria.dao;

import br.com.livraria.dominio.*;
import br.com.livraria.util.Conexao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class LivroDAO implements IDAO {

    @Override
    public void salvar(EntidadeDominio entidade) {}

    @Override
    public void alterar(EntidadeDominio entidade) {}

    @Override
    public void excluir(EntidadeDominio entidade) {}

    @Override
    public List<EntidadeDominio> consultar(EntidadeDominio entidade) {
        PreparedStatement pst = null;
        Connection conexao = null;
        ResultSet rs = null;
        List<EntidadeDominio> livros = new ArrayList<>();

        try {
            conexao = Conexao.getConnection();
            StringBuilder sql = new StringBuilder();
            sql.append("SELECT l.*, a.nome as autor_nome, ");
            sql.append("(SELECT c.id FROM categorias c JOIN livros_categorias lc ON lc.categoria_id = c.id WHERE lc.livro_id = l.id LIMIT 1) as cat_id, ");
            sql.append("(SELECT c.nome FROM categorias c JOIN livros_categorias lc ON lc.categoria_id = c.id WHERE lc.livro_id = l.id LIMIT 1) as cat_nome ");
            sql.append("FROM livros l ");
            sql.append("JOIN autores a ON l.autor_id = a.id ");
            sql.append("WHERE l.ativo = true AND l.quantidade_em_estoque > 0");

            if (entidade != null && entidade.getId() != null) {
                sql.append(" AND l.id = ?");
            }

            pst = conexao.prepareStatement(sql.toString());
            
            if (entidade != null && entidade.getId() != null) {
                pst.setInt(1, entidade.getId());
            }

            rs = pst.executeQuery();

            while (rs.next()) {
                Livro livro = new Livro();
                livro.setId(rs.getInt("id"));
                livro.setTitulo(rs.getString("titulo"));
                livro.setPrecoVenda(rs.getDouble("preco_venda"));
                livro.setQuantidadeEmEstoque(rs.getInt("quantidade_em_estoque"));
                livro.setIsbn(rs.getString("isbn"));
                
                Autor autor = new Autor();
                autor.setId(rs.getInt("autor_id"));
                autor.setNome(rs.getString("autor_nome"));
                livro.setAutor(autor);
                
                List<Categoria> categorias = new ArrayList<>();
                if (rs.getString("cat_nome") != null) {
                    categorias.add(new Categoria(rs.getInt("cat_id"), rs.getString("cat_nome")));
                }
                livro.setCategorias(categorias);
                
                livros.add(livro);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
                if (pst != null) pst.close();
                if (conexao != null) conexao.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        return livros;
    }

    public Livro consultarPorId(int id) {
        Livro filtro = new Livro();
        filtro.setId(id);
        List<EntidadeDominio> result = consultar(filtro);
        return result.isEmpty() ? null : (Livro) result.get(0);
    }

    public boolean darBaixaEstoque(int livroId, int quantidade) {
        String sql = "UPDATE livros SET quantidade_em_estoque = quantidade_em_estoque - ? WHERE id = ? AND quantidade_em_estoque >= ?";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql)) {
            pst.setInt(1, quantidade);
            pst.setInt(2, livroId);
            pst.setInt(3, quantidade);
            int rows = pst.executeUpdate();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean reentrarEstoque(int livroId, int quantidade) {
        String sql = "UPDATE livros SET quantidade_em_estoque = quantidade_em_estoque + ? WHERE id = ?";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql)) {
            pst.setInt(1, quantidade);
            pst.setInt(2, livroId);
            int rows = pst.executeUpdate();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}
