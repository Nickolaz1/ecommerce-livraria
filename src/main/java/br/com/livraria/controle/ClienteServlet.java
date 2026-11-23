package br.com.livraria.controle;

import br.com.livraria.dao.ClienteDAO;
import br.com.livraria.dominio.Bandeira;
import br.com.livraria.dominio.CartaoCredito;
import br.com.livraria.dominio.Cliente;
import br.com.livraria.dominio.Endereco;
import br.com.livraria.dominio.EntidadeDominio;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.List;

@WebServlet(urlPatterns = {
    "/admin/clientes",
    "/admin/clientes/editar",
    "/admin/clientes/alterar",
    "/admin/clientes/alterar_senha", 
    "/cliente/salvar", 
    "/cliente/excluir",
    "/cliente/alterar_dados",
    "/cliente/alterar_senha",
    "/cliente/adicionar_endereco",
    "/cliente/alterar_endereco",
    "/cliente/excluir_endereco",
    "/cliente/adicionar_cartao",
    "/cliente/excluir_cartao",
    "/cliente/tornar_principal_endereco",
    "/cliente/tornar_principal_cartao",
    "/cliente/selecionar_ativo",
    "/cliente/salvar_preferencias"
})
public class ClienteServlet extends HttpServlet {

    private ClienteDAO clienteDAO = new ClienteDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();

        if (path.equals("/admin/clientes")) {
            Cliente filtro = new Cliente();
            String busca = req.getParameter("busca");
            String ranking = req.getParameter("ranking");
            
            if (busca != null && !busca.trim().isEmpty()) {
                filtro.setNome(busca);
            }
            if (ranking != null && !ranking.equals("Todos") && !ranking.trim().isEmpty()) {
                filtro.setRanking(Integer.parseInt(ranking));
            } else {
                filtro.setRanking(null);
            }
            
            List<EntidadeDominio> clientes = clienteDAO.consultar(filtro);
            req.setAttribute("clientes", clientes);
            
            String clienteIdStr = req.getParameter("clienteId");
            if (clienteIdStr != null && !clienteIdStr.trim().isEmpty()) {
                Cliente selecionado = clienteDAO.consultarPorId(Integer.parseInt(clienteIdStr));
                req.setAttribute("clienteSelecionado", selecionado);
            }
            
            String editIdStr = req.getParameter("editId");
            if (editIdStr != null && !editIdStr.trim().isEmpty()) {
                Cliente editando = clienteDAO.consultarPorId(Integer.parseInt(editIdStr));
                req.setAttribute("clienteEditando", editando);
            }
            
            req.getRequestDispatcher("/WEB-INF/views/admin/clientes.jsp").forward(req, resp);     
        } else if (path.equals("/cliente/excluir_endereco")) {
            try {
                int id = Integer.parseInt(req.getParameter("id"));
                int cid = Integer.parseInt(req.getParameter("cid"));
                Cliente c = clienteDAO.consultarPorId(cid);
                boolean hasEntrega = false;
                boolean hasCobranca = false;
                
                for (Endereco e : c.getEnderecos()) {
                    if (e.getId() != id) {
                        String tipoEnd = e.getTipoEndereco();
                        if ("Ambos".equals(tipoEnd)) {
                            hasEntrega = true;
                            hasCobranca = true;
                        } else if ("Entrega".equals(tipoEnd)) {
                            hasEntrega = true;
                        } else if ("Cobrança".equals(tipoEnd)) {
                            hasCobranca = true;
                        }
                    }
                }
                
                if (!hasEntrega || !hasCobranca) {
                    String origin = req.getParameter("origin");
                    if ("admin".equals(origin)) {
                        resp.sendRedirect(req.getContextPath() + "/admin/clientes?editId=" + cid + "&erro=true&msg=" + java.net.URLEncoder.encode("O cliente deve manter pelo menos um endereço de Entrega e um de Cobrança.", "UTF-8"));
                    } else {
                        resp.sendRedirect(req.getContextPath() + "/cliente/conta?erro=true&msg=" + java.net.URLEncoder.encode("O cliente deve manter pelo menos um endereço de Entrega e um de Cobrança.", "UTF-8"));
                    }
                    return;
                }
                for (Endereco e : c.getEnderecos()) {
                    if (e.getId() == id && e.getPreferencial()) {
                        String origin = req.getParameter("origin");
                        if ("admin".equals(origin)) {
                            resp.sendRedirect(req.getContextPath() + "/admin/clientes?editId=" + cid + "&erro=true&msg=" + java.net.URLEncoder.encode("Não é possível excluir o endereço principal. Torne outro endereço como principal primeiro.", "UTF-8"));
                        } else {
                            resp.sendRedirect(req.getContextPath() + "/cliente/conta?erro=true&msg=" + java.net.URLEncoder.encode("Não é possível excluir o endereço principal. Torne outro endereço como principal primeiro.", "UTF-8"));
                        }
                        return;
                    }
                }
                clienteDAO.excluirEndereco(id);
                String origin = req.getParameter("origin");
                if ("admin".equals(origin)) {
                    resp.sendRedirect(req.getContextPath() + "/admin/clientes?editId=" + cid);
                } else {
                    resp.sendRedirect(req.getContextPath() + "/cliente/conta");
                }
            } catch (Exception e) { 
                e.printStackTrace(); 
                try {
                    String cidStr = req.getParameter("cid");
                    String origin = req.getParameter("origin");
                    if ("admin".equals(origin)) {
                        resp.sendRedirect(req.getContextPath() + "/admin/clientes?editId=" + cidStr + "&erro=true&msg=" + java.net.URLEncoder.encode("Não é possível excluir um endereço que possui pedidos vinculados.", "UTF-8"));
                    } else {
                        resp.sendRedirect(req.getContextPath() + "/cliente/conta?erro=true&msg=" + java.net.URLEncoder.encode("Não é possível excluir um endereço que possui pedidos vinculados.", "UTF-8"));
                    }
                } catch(Exception ex) {
                    ex.printStackTrace();
                }
            }
        } else if (path.equals("/cliente/excluir_cartao")) {
            try {
                int id = Integer.parseInt(req.getParameter("id"));
                int cid = Integer.parseInt(req.getParameter("cid"));
                Cliente c = clienteDAO.consultarPorId(cid);
                if (c.getCartoes().size() <= 1) {
                    String origin = req.getParameter("origin");
                    if ("admin".equals(origin)) {
                        resp.sendRedirect(req.getContextPath() + "/admin/clientes?editId=" + cid + "&erro=true&msg=" + java.net.URLEncoder.encode("Você precisa ter pelo menos um cartão cadastrado.", "UTF-8"));
                    } else {
                        resp.sendRedirect(req.getContextPath() + "/cliente/conta?erro=true&msg=" + java.net.URLEncoder.encode("Você precisa ter pelo menos um cartão cadastrado.", "UTF-8"));
                    }
                    return;
                }
                for (CartaoCredito car : c.getCartoes()) {
                    if (car.getId() == id && car.getPreferencial()) {
                        String origin = req.getParameter("origin");
                        if ("admin".equals(origin)) {
                            resp.sendRedirect(req.getContextPath() + "/admin/clientes?editId=" + cid + "&erro=true&msg=" + java.net.URLEncoder.encode("Não é possível excluir o cartão principal. Torne outro cartão como principal primeiro.", "UTF-8"));
                        } else {
                            resp.sendRedirect(req.getContextPath() + "/cliente/conta?erro=true&msg=" + java.net.URLEncoder.encode("Não é possível excluir o cartão principal. Torne outro cartão como principal primeiro.", "UTF-8"));
                        }
                        return;
                    }
                }
                clienteDAO.excluirCartao(id);
                String origin = req.getParameter("origin");
                if ("admin".equals(origin)) {
                    resp.sendRedirect(req.getContextPath() + "/admin/clientes?editId=" + cid);
                } else {
                    resp.sendRedirect(req.getContextPath() + "/cliente/conta");
                }
            } catch (Exception e) { e.printStackTrace(); }
        } else if (path.equals("/cliente/tornar_principal_endereco")) {
            try {
                int id = Integer.parseInt(req.getParameter("id"));
                int cid = Integer.parseInt(req.getParameter("cid"));
                clienteDAO.tornarEnderecoPrincipal(id, cid);
                String origin = req.getParameter("origin");
                if ("admin".equals(origin)) {
                    resp.sendRedirect(req.getContextPath() + "/admin/clientes?editId=" + cid);
                } else {
                    resp.sendRedirect(req.getContextPath() + "/cliente/conta");
                }
            } catch (Exception e) { e.printStackTrace(); }
        } else if (path.equals("/cliente/tornar_principal_cartao")) {
            try {
                int id = Integer.parseInt(req.getParameter("id"));
                int cid = Integer.parseInt(req.getParameter("cid"));
                clienteDAO.tornarCartaoPrincipal(id, cid);
                String origin = req.getParameter("origin");
                if ("admin".equals(origin)) {
                    resp.sendRedirect(req.getContextPath() + "/admin/clientes?editId=" + cid);
                } else {
                    resp.sendRedirect(req.getContextPath() + "/cliente/conta");
                }
            } catch (Exception e) { e.printStackTrace(); }
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        req.setCharacterEncoding("UTF-8");
        
        if (path.equals("/admin/clientes/alterar_senha")) {
            try {
                int id = Integer.parseInt(req.getParameter("id"));
                String nova = req.getParameter("nova_senha");
                String conf = req.getParameter("confirma_senha");

                if (!nova.equals(conf)) {
                    throw new RuntimeException("As senhas não conferem.");
                }
                if (!nova.matches("^(?=.*[a-z])(?=.*[A-Z])(?=.*[^a-zA-Z0-9]).{8,}$")) {
                    throw new RuntimeException("A senha deve conter no mínimo 8 caracteres, uma letra maiúscula, uma minúscula e um caractere especial.");
                }
                
                String hashNova = br.com.livraria.util.SenhaUtil.hashSenha(nova);
                clienteDAO.alterarSenha(id, hashNova);
                
                resp.sendRedirect(req.getContextPath() + "/admin/clientes?editId=" + id);
            } catch (Exception e) {
                e.printStackTrace();
                resp.sendRedirect(req.getContextPath() + "/admin/clientes?editId=" + req.getParameter("id") + "&erro=true&msg=" + java.net.URLEncoder.encode(e.getMessage() != null ? e.getMessage() : "Erro desconhecido", "UTF-8"));
            }

        } else if (path.equals("/cliente/salvar")) {
            Cliente cliente = new Cliente();

            try {
                cliente.setNome(req.getParameter("nome"));
                cliente.setEmail(req.getParameter("email"));
                cliente.setCpf(unmask(req.getParameter("cpf")));
                cliente.setTipoTelefone(req.getParameter("tipo_telefone"));
                cliente.setDdd(unmask(req.getParameter("ddd")));
                cliente.setNumeroTelefone(unmask(req.getParameter("numero_telefone")));
                
                String nasc = req.getParameter("nascimento");
                if (nasc == null || nasc.trim().isEmpty()) {
                    throw new RuntimeException("A data de nascimento é obrigatória.");
                }
                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
                cliente.setDataNascimento(sdf.parse(nasc));
                cliente.setGenero(req.getParameter("genero"));
                
                String senha = req.getParameter("senha");
                String confirmaSenha = req.getParameter("confirma_senha");
                cliente.setSenha(senha);
                
                String[] ceps = req.getParameterValues("cep");
                String[] logradouros = req.getParameterValues("logradouro");
                String[] numeros = req.getParameterValues("numero");
                String[] complementos = req.getParameterValues("complemento");
                String[] bairros = req.getParameterValues("bairro");
                String[] cidades = req.getParameterValues("cidade");
                String[] estados = req.getParameterValues("estado");
                String[] tiposLogradouro = req.getParameterValues("tipo_logradouro");
                String[] tiposResidencia = req.getParameterValues("tipo_residencia");
                
                String[] frasesIdentificacao = req.getParameterValues("frase_identificacao");
                String[] paises = req.getParameterValues("pais");
                String[] observacoes = req.getParameterValues("observacoes");
                String[] tiposEndereco = req.getParameterValues("tipo_endereco");

                boolean hasEntrega = false;
                boolean hasCobranca = false;

                if (ceps != null) {
                    for (int i = 0; i < ceps.length; i++) {
                        Endereco endereco = new Endereco();
                        endereco.setCep(unmask(ceps[i]));
                        endereco.setLogradouro(logradouros[i]);
                        endereco.setNumero(numeros[i]);
                        endereco.setComplemento(complementos[i]);
                        endereco.setBairro(bairros[i]);
                        endereco.setCidade(cidades[i]);
                        endereco.setEstado(estados[i]);
                        endereco.setTipoLogradouro(tiposLogradouro[i]);
                        endereco.setTipoResidencia(tiposResidencia[i]);
                        
                        endereco.setFraseIdentificacao(frasesIdentificacao != null && frasesIdentificacao.length > i ? frasesIdentificacao[i] : null);
                        endereco.setPais(paises != null && paises.length > i ? paises[i] : "Brasil");
                        endereco.setObservacoes(observacoes != null && observacoes.length > i ? observacoes[i] : null);
                        
                        String tipoEnd = (tiposEndereco != null && tiposEndereco.length > i) ? tiposEndereco[i] : "Entrega";
                        if (tipoEnd.equals("Ambos")) {
                            hasEntrega = true;
                            hasCobranca = true;
                        } else if (tipoEnd.equals("Entrega")) {
                            hasEntrega = true;
                        } else if (tipoEnd.equals("Cobrança")) {
                            hasCobranca = true;
                        }
                        endereco.setTipoEndereco(tipoEnd);
                        endereco.setPreferencial(i == 0);
                        cliente.getEnderecos().add(endereco);
                    }
                }
                
                String[] nums = req.getParameterValues("cartao_numero");
                String[] tits = req.getParameterValues("cartao_titular");
                String[] vals = req.getParameterValues("cartao_validade");
                String[] cvvs = req.getParameterValues("cartao_cvv");
                String[] bands = req.getParameterValues("cartao_bandeira");
                
                if (nums != null) {
                    for(int i = 0; i < nums.length; i++) {
                        CartaoCredito cartao = new CartaoCredito();
                        cartao.setNumero(unmask(nums[i]));
                        cartao.setNomeImpresso(tits[i]);
                        cartao.setValidade(unmask(vals[i]));
                        cartao.setCvv(cvvs[i]);
                        cartao.setPreferencial(i == 0);
                        Bandeira bandeira = new Bandeira();
                        bandeira.setNome(bands[i]);
                        cartao.setBandeira(bandeira);
                        cliente.getCartoes().add(cartao);
                    }
                }
                
                if (senha == null || !senha.equals(confirmaSenha)) {
                    throw new RuntimeException("As senhas não conferem.");
                }
                if (!senha.matches("^(?=.*[a-z])(?=.*[A-Z])(?=.*[^a-zA-Z0-9]).{8,}$")) {
                    throw new RuntimeException("A senha deve conter no mínimo 8 caracteres, letras maiúsculas, minúsculas e caracteres especiais.");
                }
                if (ceps == null || ceps.length == 0 || !hasEntrega || !hasCobranca) {
                    throw new RuntimeException("É obrigatório cadastrar pelo menos um endereço de Entrega e um de Cobrança (ou um que seja Ambos).");
                }
                
                clienteDAO.salvar(cliente);
                
                resp.sendRedirect(req.getContextPath() + "/cliente/conta");
            } catch (Exception e) {
                e.printStackTrace();
                String msg = e.getMessage();
                if (e instanceof NullPointerException) {
                    msg = "Algum campo obrigatório do formulário não foi preenchido ou foi enviado em branco.";
                } else if (e instanceof java.text.ParseException) {
                    msg = "O formato da data informada é inválido.";
                } else if (msg == null) {
                    msg = "Erro interno desconhecido (" + e.toString() + ").";
                }
                req.setAttribute("erro", "Não foi possível concluir: " + msg);
                req.setAttribute("clienteRetorno", cliente);
                req.setAttribute("bandeiras", clienteDAO.consultarBandeiras());
                req.getRequestDispatcher("/WEB-INF/views/cliente/cadastro.jsp").forward(req, resp);
            }

        } else if (path.equals("/cliente/alterar_dados")) {
            try {
                int id = Integer.parseInt(req.getParameter("id"));
                Cliente c = new Cliente();
                c.setId(id);
                c.setNome(req.getParameter("nome"));
                c.setEmail(req.getParameter("email"));
                c.setTipoTelefone(req.getParameter("tipo_telefone"));
                c.setDdd(unmask(req.getParameter("ddd")));
                c.setNumeroTelefone(unmask(req.getParameter("numero_telefone")));
                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
                c.setDataNascimento(sdf.parse(req.getParameter("nascimento")));
                c.setGenero(req.getParameter("genero"));
                clienteDAO.alterar(c);
                resp.sendRedirect(req.getContextPath() + "/cliente/conta");
            } catch (Exception e) {
                e.printStackTrace();
                resp.sendRedirect(req.getContextPath() + "/cliente/conta?erro=true");
            }

        } else if (path.equals("/cliente/alterar_senha")) {
            try {
                int id = Integer.parseInt(req.getParameter("id"));
                String atual = req.getParameter("senha_atual");
                String nova = req.getParameter("nova_senha");
                String conf = req.getParameter("confirma_senha");
                
                Cliente c = clienteDAO.consultarPorId(id);
                String hashAtual = br.com.livraria.util.SenhaUtil.hashSenha(atual);
                if (c == null || (!hashAtual.equals(c.getSenha()) && !atual.equals(c.getSenha()))) {
                    throw new RuntimeException("Senha atual incorreta");
                }
                if (!nova.equals(conf)) {
                    throw new RuntimeException("Novas senhas não conferem");
                }
                if (!nova.matches("^(?=.*[a-z])(?=.*[A-Z])(?=.*[^a-zA-Z0-9]).{8,}$")) {
                    throw new RuntimeException("Senha fraca");
                }
                String hashNova = br.com.livraria.util.SenhaUtil.hashSenha(nova);
                clienteDAO.alterarSenha(id, hashNova);
                resp.sendRedirect(req.getContextPath() + "/cliente/conta");
            } catch (Exception e) {
                e.printStackTrace();
                resp.sendRedirect(req.getContextPath() + "/cliente/conta?erro=true&msg=" + java.net.URLEncoder.encode(e.getMessage(), "UTF-8"));
            }

        } else if (path.equals("/cliente/adicionar_endereco")) {
            try {
                int id = Integer.parseInt(req.getParameter("cliente_id"));
                Endereco endereco = new Endereco();
                endereco.setCep(unmask(req.getParameter("cep")));
                endereco.setLogradouro(req.getParameter("logradouro"));
                endereco.setNumero(req.getParameter("numero"));
                endereco.setComplemento(req.getParameter("complemento"));
                endereco.setBairro(req.getParameter("bairro"));
                endereco.setCidade(req.getParameter("cidade"));
                endereco.setEstado(req.getParameter("estado"));
                endereco.setTipoLogradouro(req.getParameter("tipo_logradouro"));
                endereco.setTipoResidencia(req.getParameter("tipo_residencia"));
                endereco.setFraseIdentificacao(req.getParameter("frase_identificacao"));
                endereco.setPais(req.getParameter("pais"));
                endereco.setObservacoes(req.getParameter("observacoes"));
                endereco.setTipoEndereco(req.getParameter("tipo_endereco"));
                endereco.setPreferencial(false);
                clienteDAO.adicionarEndereco(endereco, id);
                String origin = req.getParameter("origin");
                                  if ("admin".equals(origin)) {
                      resp.sendRedirect(req.getContextPath() + "/admin/clientes?editId=" + id);
                  } else if ("checkout".equals(origin)) {
                      resp.sendRedirect(req.getContextPath() + "/cliente/checkout");
                  } else {
                      resp.sendRedirect(req.getContextPath() + "/cliente/conta");
                  }
            } catch (Exception e) {
                e.printStackTrace();
                String origin = req.getParameter("origin");
                if ("admin".equals(origin)) {
                    resp.sendRedirect(req.getContextPath() + "/admin/clientes?editId=" + req.getParameter("cliente_id") + "&erro=true&msg=" + java.net.URLEncoder.encode(e.getMessage() != null ? e.getMessage() : e.toString(), "UTF-8"));
                } else {
                    resp.sendRedirect(req.getContextPath() + "/cliente/conta?erro=true&msg=" + java.net.URLEncoder.encode(e.getMessage() != null ? e.getMessage() : e.toString(), "UTF-8"));
                }
            }

        } else if (path.equals("/cliente/alterar_endereco")) {
            try {
                Endereco endereco = new Endereco();
                endereco.setId(Integer.parseInt(req.getParameter("endereco_id")));
                endereco.setCep(unmask(req.getParameter("cep")));
                endereco.setLogradouro(req.getParameter("logradouro"));
                endereco.setNumero(req.getParameter("numero"));
                endereco.setComplemento(req.getParameter("complemento"));
                endereco.setBairro(req.getParameter("bairro"));
                endereco.setCidade(req.getParameter("cidade"));
                endereco.setEstado(req.getParameter("estado"));
                endereco.setTipoLogradouro(req.getParameter("tipo_logradouro"));
                endereco.setTipoResidencia(req.getParameter("tipo_residencia"));
                endereco.setFraseIdentificacao(req.getParameter("frase_identificacao"));
                endereco.setPais(req.getParameter("pais"));
                endereco.setObservacoes(req.getParameter("observacoes"));
                endereco.setTipoEndereco(req.getParameter("tipo_endereco"));
                endereco.setPreferencial(false);
                clienteDAO.alterarEndereco(endereco);
                resp.sendRedirect(req.getContextPath() + "/cliente/conta");
            } catch (Exception e) {
                e.printStackTrace();
            }

        } else if (path.equals("/cliente/adicionar_cartao")) {
            try {
                int id = Integer.parseInt(req.getParameter("cliente_id"));
                CartaoCredito cartao = new CartaoCredito();
                cartao.setNumero(unmask(req.getParameter("cartao_numero")));
                cartao.setNomeImpresso(req.getParameter("cartao_titular"));
                cartao.setValidade(unmask(req.getParameter("cartao_validade")));
                cartao.setCvv(req.getParameter("cartao_cvv"));
                cartao.setPreferencial(false);
                Bandeira bandeira = new Bandeira();
                bandeira.setNome(req.getParameter("cartao_bandeira"));
                cartao.setBandeira(bandeira);
                clienteDAO.adicionarCartao(cartao, id);
                String origin = req.getParameter("origin");
                                  if ("admin".equals(origin)) {
                      resp.sendRedirect(req.getContextPath() + "/admin/clientes?editId=" + id);
                  } else if ("checkout".equals(origin)) {
                      resp.sendRedirect(req.getContextPath() + "/cliente/checkout");
                  } else {
                      resp.sendRedirect(req.getContextPath() + "/cliente/conta");
                  }
            } catch (Exception e) {
                e.printStackTrace();
                String origin = req.getParameter("origin");
                if ("admin".equals(origin)) {
                    resp.sendRedirect(req.getContextPath() + "/admin/clientes?editId=" + req.getParameter("cliente_id") + "&erro=true&msg=" + java.net.URLEncoder.encode(e.getMessage() != null ? e.getMessage() : e.toString(), "UTF-8"));
                } else {
                    resp.sendRedirect(req.getContextPath() + "/cliente/conta?erro=true&msg=" + java.net.URLEncoder.encode(e.getMessage() != null ? e.getMessage() : e.toString(), "UTF-8"));
                }
            }

        } else if (path.equals("/cliente/excluir")) {
            try {
                int id = Integer.parseInt(req.getParameter("id"));
                Cliente cliente = new Cliente();
                cliente.setId(id);
                clienteDAO.excluir(cliente);
                resp.sendRedirect(req.getContextPath() + "/admin/clientes");
            } catch (Exception e) {
                e.printStackTrace();
                resp.sendRedirect(req.getContextPath() + "/admin/clientes?erro=true");
            }

        } else if (path.equals("/admin/clientes/alterar")) {
            try {
                int id = Integer.parseInt(req.getParameter("id"));
                Cliente c = new Cliente();
                c.setId(id);
                c.setNome(req.getParameter("nome"));
                c.setEmail(req.getParameter("email"));
                c.setCpf(unmask(req.getParameter("cpf")));
                c.setTipoTelefone(req.getParameter("tipo_telefone"));
                c.setDdd(unmask(req.getParameter("ddd")));
                c.setNumeroTelefone(unmask(req.getParameter("numero_telefone")));
                java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("yyyy-MM-dd");
                c.setDataNascimento(sdf.parse(req.getParameter("nascimento")));
                c.setGenero(req.getParameter("genero"));
                c.setAtivo(Boolean.parseBoolean(req.getParameter("ativo")));
                c.setRanking(Integer.parseInt(req.getParameter("ranking")));
                
                clienteDAO.alterarPeloAdmin(c);
                
                resp.sendRedirect(req.getContextPath() + "/admin/clientes?editId=" + id);
            } catch (Exception e) {
                e.printStackTrace();
                resp.sendRedirect(req.getContextPath() + "/admin/clientes?editId=" + req.getParameter("id") + "&erro=true&msg=" + java.net.URLEncoder.encode(e.getMessage() != null ? e.getMessage() : e.toString(), "UTF-8"));
            }
        } else if (path.equals("/cliente/selecionar_ativo")) {
            try {
                int clienteId = Integer.parseInt(req.getParameter("clienteId"));
                br.com.livraria.util.ClienteSessaoUtil.definirClienteAtivoId(req, clienteId);
                String redirect = req.getParameter("redirect");
                if (redirect != null && redirect.startsWith("/cliente/")) {
                    resp.sendRedirect(req.getContextPath() + redirect);
                } else {
                    resp.sendRedirect(req.getContextPath() + "/cliente/conta?trocaCliente=ok");
                }
            } catch (Exception e) {
                e.printStackTrace();
                resp.sendRedirect(req.getContextPath() + "/cliente/conta?erro=true&msg=" + java.net.URLEncoder.encode("Não foi possível selecionar o cliente.", "UTF-8"));
            }
        } else if (path.equals("/cliente/salvar_preferencias")) {
            try {
                int clienteId = br.com.livraria.util.ClienteSessaoUtil.obterClienteAtivoId(req);
                String idParam = req.getParameter("clienteId");
                if (idParam != null && !idParam.trim().isEmpty()) {
                    clienteId = Integer.parseInt(idParam.trim());
                }

                br.com.livraria.dominio.PreferenciaCliente pref = new br.com.livraria.dominio.PreferenciaCliente();
                pref.setClienteId(clienteId);
                pref.setAutoresFavoritos(req.getParameter("autores_favoritos"));
                pref.setTemasInteresse(req.getParameter("temas_interesse"));
                pref.setEstiloLeitura(req.getParameter("estilo_leitura"));

                String[] catsParam = req.getParameterValues("categoriasIds");
                java.util.List<Integer> catIds = new java.util.ArrayList<>();
                if (catsParam != null) {
                    for (String cs : catsParam) {
                        try {
                            catIds.add(Integer.parseInt(cs.trim()));
                        } catch (NumberFormatException ignored) {}
                    }
                }

                new br.com.livraria.dao.PreferenciaClienteDAO().salvarOuAtualizar(pref, catIds);
                String redirect = req.getParameter("redirect");
                if (redirect != null && redirect.startsWith("/cliente/")) {
                    resp.sendRedirect(req.getContextPath() + redirect + "?prefSalva=ok");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/cliente/conta?prefSalva=ok");
                }
            } catch (Exception e) {
                e.printStackTrace();
                resp.sendRedirect(req.getContextPath() + "/cliente/conta?erro=true&msg=" + java.net.URLEncoder.encode("Erro ao salvar preferências literárias.", "UTF-8"));
            }
        }
    }

    private String unmask(String value) {
        if (value != null) return value.replaceAll("\\D", "");
        return null;
    }
}
