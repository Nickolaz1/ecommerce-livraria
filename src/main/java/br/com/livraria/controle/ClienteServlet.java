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

@WebServlet(urlPatterns = {"/admin/clientes", "/cliente/salvar", "/cliente/excluir"})
public class ClienteServlet extends HttpServlet {

    private ClienteDAO clienteDAO = new ClienteDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if (path.equals("/admin/clientes")) {
            List<EntidadeDominio> clientes = clienteDAO.consultar(new Cliente());
            req.setAttribute("clientes", clientes);
            req.getRequestDispatcher("/WEB-INF/views/admin/clientes.jsp").forward(req, resp);
        }
    }

    private String unmask(String value) {
        if (value != null) return value.replaceAll("\\D", "");
        return null;
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        req.setCharacterEncoding("UTF-8");
        
        if (path.equals("/cliente/salvar")) {
            try {
                Cliente cliente = new Cliente();
                cliente.setNome(req.getParameter("nome"));
                cliente.setEmail(req.getParameter("email"));
                cliente.setCpf(unmask(req.getParameter("cpf")));
                cliente.setTelefone(unmask(req.getParameter("telefone")));
                
                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
                cliente.setDataNascimento(sdf.parse(req.getParameter("nascimento")));
                cliente.setGenero(req.getParameter("genero"));
                cliente.setSenha(req.getParameter("senha"));
                
                // Múltiplos endereços
                String[] ceps = req.getParameterValues("cep");
                String[] logradouros = req.getParameterValues("logradouro");
                String[] numeros = req.getParameterValues("numero");
                String[] complementos = req.getParameterValues("complemento");
                String[] bairros = req.getParameterValues("bairro");
                String[] cidades = req.getParameterValues("cidade");
                String[] estados = req.getParameterValues("estado");
                String[] tiposLogradouro = req.getParameterValues("tipo_logradouro");
                String[] tiposResidencia = req.getParameterValues("tipo_residencia");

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
                        endereco.setTipoEndereco("Entrega");
                        endereco.setPreferencial(i == 0);
                        cliente.getEnderecos().add(endereco);
                    }
                }
                
                // Cartoes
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
                
                // Salvar no BD
                clienteDAO.salvar(cliente);
                
                resp.sendRedirect(req.getContextPath() + "/admin/clientes");
            } catch (Exception e) {
                e.printStackTrace();
                req.setAttribute("erro", "Ocorreu um problema ao salvar: " + e.getMessage());
                req.setAttribute("bandeiras", clienteDAO.consultarBandeiras());
                req.getRequestDispatcher("/WEB-INF/views/cliente/cadastro.jsp").forward(req, resp);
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
        }
    }
}
