package br.com.livraria.dominio;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class Troca extends EntidadeDominio {
    private Integer pedidoId;
    private Pedido pedido;
    private Integer clienteId;
    private Cliente cliente;
    private String tipo; // "ITEM" ou "PEDIDO"
    private String status; // "EM_TROCA", "TROCA_AUTORIZADA", "TROCADO"
    private String motivo;
    private String descricao;
    private BigDecimal valorTotal = BigDecimal.ZERO;
    private Integer cupomGeradoId;
    private Cupom cupomGerado;
    private Date dataSolicitacao;
    private Date dataAtualizacao;
    private List<ItemTroca> itens = new ArrayList<>();

    public Integer getPedidoId() { return pedidoId; }
    public void setPedidoId(Integer pedidoId) { this.pedidoId = pedidoId; }

    public Pedido getPedido() { return pedido; }
    public void setPedido(Pedido pedido) { this.pedido = pedido; }

    public Integer getClienteId() { return clienteId; }
    public void setClienteId(Integer clienteId) { this.clienteId = clienteId; }

    public Cliente getCliente() { return cliente; }
    public void setCliente(Cliente cliente) { this.cliente = cliente; }

    public String getTipo() { return tipo; }
    public void setTipo(String tipo) { this.tipo = tipo; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getMotivo() { return motivo; }
    public void setMotivo(String motivo) { this.motivo = motivo; }

    public String getDescricao() { return descricao; }
    public void setDescricao(String descricao) { this.descricao = descricao; }

    public BigDecimal getValorTotal() { return valorTotal; }
    public void setValorTotal(BigDecimal valorTotal) { this.valorTotal = valorTotal; }

    public Integer getCupomGeradoId() { return cupomGeradoId; }
    public void setCupomGeradoId(Integer cupomGeradoId) { this.cupomGeradoId = cupomGeradoId; }

    public Cupom getCupomGerado() { return cupomGerado; }
    public void setCupomGerado(Cupom cupomGerado) { this.cupomGerado = cupomGerado; }

    public Date getDataSolicitacao() { return dataSolicitacao; }
    public void setDataSolicitacao(Date dataSolicitacao) { this.dataSolicitacao = dataSolicitacao; }

    public Date getDataAtualizacao() { return dataAtualizacao; }
    public void setDataAtualizacao(Date dataAtualizacao) { this.dataAtualizacao = dataAtualizacao; }

    public List<ItemTroca> getItens() { return itens; }
    public void setItens(List<ItemTroca> itens) { this.itens = itens; }
}
