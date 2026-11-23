package br.com.livraria.dao;

import br.com.livraria.dominio.*;
import br.com.livraria.util.Conexao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.*;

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
            sql.append("SELECT l.*, a.nome as autor_nome, e.nome as editora_nome ");
            sql.append("FROM livros l ");
            sql.append("JOIN autores a ON l.autor_id = a.id ");
            sql.append("JOIN editoras e ON l.editora_id = e.id ");
            sql.append("WHERE l.ativo = true AND l.quantidade_em_estoque > 0");

            if (entidade != null && entidade.getId() != null) {
                sql.append(" AND l.id = ?");
            }
            sql.append(" ORDER BY l.id ASC");

            pst = conexao.prepareStatement(sql.toString());

            if (entidade != null && entidade.getId() != null) {
                pst.setInt(1, entidade.getId());
            }

            rs = pst.executeQuery();

            Map<Integer, List<Categoria>> mapaCategorias = carregarMapaCategorias(conexao);

            while (rs.next()) {
                Livro livro = mapearLivro(rs, mapaCategorias);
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

    public List<Livro> consultarCatalogoCompleto() {
        List<EntidadeDominio> entidades = consultar(new Livro());
        List<Livro> resultado = new ArrayList<>(entidades.size());
        for (EntidadeDominio e : entidades) {
            resultado.add((Livro) e);
        }
        return resultado;
    }

    public List<Livro> consultarPorIds(List<Integer> ids) {
        List<Livro> resultado = new ArrayList<>();
        if (ids == null || ids.isEmpty()) {
            return resultado;
        }
        StringBuilder placeholders = new StringBuilder();
        for (int i = 0; i < ids.size(); i++) {
            if (i > 0) placeholders.append(",");
            placeholders.append("?");
        }

        String sql = "SELECT l.*, a.nome as autor_nome, e.nome as editora_nome "
                   + "FROM livros l "
                   + "JOIN autores a ON l.autor_id = a.id "
                   + "JOIN editoras e ON l.editora_id = e.id "
                   + "WHERE l.id IN (" + placeholders + ")";

        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql)) {
            for (int i = 0; i < ids.size(); i++) {
                pst.setInt(i + 1, ids.get(i));
            }
            Map<Integer, List<Categoria>> mapaCategorias = carregarMapaCategorias(conn);
            Map<Integer, Livro> porId = new HashMap<>();
            try (ResultSet rs = pst.executeQuery()) {
                while (rs.next()) {
                    Livro l = mapearLivro(rs, mapaCategorias);
                    porId.put(l.getId(), l);
                }
            }
            for (Integer id : ids) {
                if (porId.containsKey(id)) {
                    resultado.add(porId.get(id));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return resultado;
    }

    private Map<Integer, List<Categoria>> carregarMapaCategorias(Connection conn) throws SQLException {
        Map<Integer, List<Categoria>> mapa = new HashMap<>();
        String sql = "SELECT lc.livro_id, c.id as cat_id, c.nome as cat_nome "
                   + "FROM livros_categorias lc JOIN categorias c ON c.id = lc.categoria_id "
                   + "ORDER BY c.id ASC";
        try (PreparedStatement pst = conn.prepareStatement(sql);
             ResultSet rs = pst.executeQuery()) {
            while (rs.next()) {
                int livroId = rs.getInt("livro_id");
                Categoria cat = new Categoria(rs.getInt("cat_id"), rs.getString("cat_nome"));
                mapa.computeIfAbsent(livroId, k -> new ArrayList<>()).add(cat);
            }
        }
        return mapa;
    }

    private Livro mapearLivro(ResultSet rs, Map<Integer, List<Categoria>> mapaCategorias) throws SQLException {
        Livro livro = new Livro();
        livro.setId(rs.getInt("id"));
        livro.setTitulo(rs.getString("titulo"));
        livro.setAno(rs.getInt("ano"));
        livro.setEdicao(rs.getString("edicao"));
        livro.setIsbn(rs.getString("isbn"));
        livro.setNumeroPaginas(rs.getInt("numero_paginas"));
        livro.setSinopse(rs.getString("sinopse"));
        livro.setPrecoVenda(rs.getDouble("preco_venda"));
        livro.setQuantidadeEmEstoque(rs.getInt("quantidade_em_estoque"));
        livro.setAtivo(rs.getBoolean("ativo"));

        Autor autor = new Autor();
        autor.setId(rs.getInt("autor_id"));
        autor.setNome(rs.getString("autor_nome"));
        livro.setAutor(autor);

        Editora editora = new Editora();
        editora.setId(rs.getInt("editora_id"));
        editora.setNome(rs.getString("editora_nome"));
        livro.setEditora(editora);

        List<Categoria> categorias = mapaCategorias.getOrDefault(livro.getId(), new ArrayList<>());
        livro.setCategorias(categorias);
        return livro;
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
