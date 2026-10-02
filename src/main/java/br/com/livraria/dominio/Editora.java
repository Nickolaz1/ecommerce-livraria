package br.com.livraria.dominio;
public class Editora extends EntidadeDominio {
    private String nome;
    public Editora() {}
    public Editora(Integer id, String nome) { this.setId(id); this.nome = nome; }
    public String getNome() { return nome; }
    public void setNome(String nome) { this.nome = nome; }
}