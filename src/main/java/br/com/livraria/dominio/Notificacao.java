package br.com.livraria.dominio;

import java.util.Date;

public class Notificacao extends EntidadeDominio {
    private Integer clienteId;
    private String titulo;
    private String mensagem;
    private Boolean lida = false;
    private Date dataCriacao;

    public Notificacao() {}

    public Notificacao(Integer clienteId, String titulo, String mensagem) {
        this.clienteId = clienteId;
        this.titulo = titulo;
        this.mensagem = mensagem;
        this.lida = false;
        this.dataCriacao = new Date();
    }

    public Integer getClienteId() { return clienteId; }
    public void setClienteId(Integer clienteId) { this.clienteId = clienteId; }

    public String getTitulo() { return titulo; }
    public void setTitulo(String titulo) { this.titulo = titulo; }

    public String getMensagem() { return mensagem; }
    public void setMensagem(String mensagem) { this.mensagem = mensagem; }

    public Boolean getLida() { return lida; }
    public void setLida(Boolean lida) { this.lida = lida; }

    public Date getDataCriacao() { return dataCriacao; }
    public void setDataCriacao(Date dataCriacao) { this.dataCriacao = dataCriacao; }
}
