package br.com.livraria.dominio;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class ChatConversa extends EntidadeDominio {
    private Integer clienteId;
    private String titulo;
    private Date dataCriacao;
    private Date dataAtualizacao;
    private List<ChatMensagem> mensagens = new ArrayList<>();

    public Integer getClienteId() { return clienteId; }
    public void setClienteId(Integer clienteId) { this.clienteId = clienteId; }

    public String getTitulo() { return titulo; }
    public void setTitulo(String titulo) { this.titulo = titulo; }

    public Date getDataCriacao() { return dataCriacao; }
    public void setDataCriacao(Date dataCriacao) { this.dataCriacao = dataCriacao; }

    public Date getDataAtualizacao() { return dataAtualizacao; }
    public void setDataAtualizacao(Date dataAtualizacao) { this.dataAtualizacao = dataAtualizacao; }

    public List<ChatMensagem> getMensagens() { return mensagens; }
    public void setMensagens(List<ChatMensagem> mensagens) { this.mensagens = mensagens; }
}
