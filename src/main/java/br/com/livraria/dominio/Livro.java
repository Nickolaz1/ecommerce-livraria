package br.com.livraria.dominio;

import java.util.List;

public class Livro extends EntidadeDominio {
    private String titulo;
    private Integer ano;
    private String edicao;
    private String isbn;
    private Integer numeroPaginas;
    private String sinopse;
    private Double altura;
    private Double largura;
    private Double peso;
    private Double profundidade;
    private String codigoBarras;
    
    private Autor autor;
    private Editora editora;
    private GrupoPrecificacao grupoPrecificacao;
    private List<Categoria> categorias;
    
    private Integer quantidadeEmEstoque;
    private Double precoVenda;
    
    private Boolean ativo;
    private String motivoInativacao;
    private String categoriaInativacao;
    private String motivoAtivacao;
    private String categoriaAtivacao;

    // Getters and Setters
    public String getTitulo() { return titulo; }
    public void setTitulo(String titulo) { this.titulo = titulo; }
    public Integer getAno() { return ano; }
    public void setAno(Integer ano) { this.ano = ano; }
    public String getEdicao() { return edicao; }
    public void setEdicao(String edicao) { this.edicao = edicao; }
    public String getIsbn() { return isbn; }
    public void setIsbn(String isbn) { this.isbn = isbn; }
    public Integer getNumeroPaginas() { return numeroPaginas; }
    public void setNumeroPaginas(Integer numeroPaginas) { this.numeroPaginas = numeroPaginas; }
    public String getSinopse() { return sinopse; }
    public void setSinopse(String sinopse) { this.sinopse = sinopse; }
    public Double getAltura() { return altura; }
    public void setAltura(Double altura) { this.altura = altura; }
    public Double getLargura() { return largura; }
    public void setLargura(Double largura) { this.largura = largura; }
    public Double getPeso() { return peso; }
    public void setPeso(Double peso) { this.peso = peso; }
    public Double getProfundidade() { return profundidade; }
    public void setProfundidade(Double profundidade) { this.profundidade = profundidade; }
    public String getCodigoBarras() { return codigoBarras; }
    public void setCodigoBarras(String codigoBarras) { this.codigoBarras = codigoBarras; }
    public Autor getAutor() { return autor; }
    public void setAutor(Autor autor) { this.autor = autor; }
    public Editora getEditora() { return editora; }
    public void setEditora(Editora editora) { this.editora = editora; }
    public GrupoPrecificacao getGrupoPrecificacao() { return grupoPrecificacao; }
    public void setGrupoPrecificacao(GrupoPrecificacao grupoPrecificacao) { this.grupoPrecificacao = grupoPrecificacao; }
    public List<Categoria> getCategorias() { return categorias; }
    public void setCategorias(List<Categoria> categorias) { this.categorias = categorias; }
    public Integer getQuantidadeEmEstoque() { return quantidadeEmEstoque; }
    public void setQuantidadeEmEstoque(Integer quantidadeEmEstoque) { this.quantidadeEmEstoque = quantidadeEmEstoque; }
    public Double getPrecoVenda() { return precoVenda; }
    public void setPrecoVenda(Double precoVenda) { this.precoVenda = precoVenda; }
    public Boolean getAtivo() { return ativo; }
    public void setAtivo(Boolean ativo) { this.ativo = ativo; }
    public String getMotivoInativacao() { return motivoInativacao; }
    public void setMotivoInativacao(String motivoInativacao) { this.motivoInativacao = motivoInativacao; }
    public String getCategoriaInativacao() { return categoriaInativacao; }
    public void setCategoriaInativacao(String categoriaInativacao) { this.categoriaInativacao = categoriaInativacao; }
    public String getMotivoAtivacao() { return motivoAtivacao; }
    public void setMotivoAtivacao(String motivoAtivacao) { this.motivoAtivacao = motivoAtivacao; }
    public String getCategoriaAtivacao() { return categoriaAtivacao; }
    public void setCategoriaAtivacao(String categoriaAtivacao) { this.categoriaAtivacao = categoriaAtivacao; }
}