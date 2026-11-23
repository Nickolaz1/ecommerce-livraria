package br.com.livraria.dominio;

import java.util.Date;

public class ChatFeedback extends EntidadeDominio {
    private Integer mensagemId;
    private Integer clienteId;
    private String clienteNome;
    private String perguntaUsuario;
    private String respostaAssistente;
    private String avaliacao; // UTIL ou NAO_UTIL
    private String comentario;
    private Boolean incorporadoTreino = false;
    private Date dataAvaliacao;

    public Integer getMensagemId() { return mensagemId; }
    public void setMensagemId(Integer mensagemId) { this.mensagemId = mensagemId; }

    public Integer getClienteId() { return clienteId; }
    public void setClienteId(Integer clienteId) { this.clienteId = clienteId; }

    public String getClienteNome() { return clienteNome; }
    public void setClienteNome(String clienteNome) { this.clienteNome = clienteNome; }

    public String getPerguntaUsuario() { return perguntaUsuario; }
    public void setPerguntaUsuario(String perguntaUsuario) { this.perguntaUsuario = perguntaUsuario; }

    public String getRespostaAssistente() { return respostaAssistente; }
    public void setRespostaAssistente(String respostaAssistente) { this.respostaAssistente = respostaAssistente; }

    public String getAvaliacao() { return avaliacao; }
    public void setAvaliacao(String avaliacao) { this.avaliacao = avaliacao; }

    public String getComentario() { return comentario; }
    public void setComentario(String comentario) { this.comentario = comentario; }

    public Boolean getIncorporadoTreino() { return incorporadoTreino; }
    public void setIncorporadoTreino(Boolean incorporadoTreino) { this.incorporadoTreino = incorporadoTreino; }

    public Date getDataAvaliacao() { return dataAvaliacao; }
    public void setDataAvaliacao(Date dataAvaliacao) { this.dataAvaliacao = dataAvaliacao; }
}
