package br.com.livraria.dominio;
public class Categoria extends EntidadeDominio {
    private String nome;
    public Categoria() {}
    public Categoria(Integer id, String nome) { this.setId(id); this.nome = nome; }
    public String getNome() { return nome; }
    public void setNome(String nome) { this.nome = nome; }
}