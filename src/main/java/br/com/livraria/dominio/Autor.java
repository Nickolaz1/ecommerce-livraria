package br.com.livraria.dominio;
public class Autor extends EntidadeDominio {
    private String nome;
    public Autor() {}
    public Autor(Integer id, String nome) { this.setId(id); this.nome = nome; }
    public String getNome() { return nome; }
    public void setNome(String nome) { this.nome = nome; }
}