package br.com.livraria.util;

import br.com.livraria.dao.ClienteDAO;
import br.com.livraria.dominio.Cliente;
import br.com.livraria.dominio.EntidadeDominio;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import java.util.List;

public class ClienteSessaoUtil {

    public static final String ATTR_CLIENTE_ATIVO_ID = "clienteAtivoId";

    public static int obterClienteAtivoId(HttpServletRequest req) {
        HttpSession session = req.getSession();
        ClienteDAO dao = new ClienteDAO();

        Object attr = session.getAttribute(ATTR_CLIENTE_ATIVO_ID);
        if (attr instanceof Integer) {
            int idSessao = (Integer) attr;
            Cliente c = dao.consultarPorId(idSessao);
            if (c != null) {
                return c.getId();
            }
        }

        // Fallback compatível com o comportamento original do sistema (último cliente cadastrado)
        Cliente filtro = new Cliente();
        filtro.setRanking(null);
        List<EntidadeDominio> clientes = dao.consultar(filtro);
        int defaultId = !clientes.isEmpty() ? clientes.get(clientes.size() - 1).getId() : 1;
        session.setAttribute(ATTR_CLIENTE_ATIVO_ID, defaultId);
        return defaultId;
    }

    public static Cliente obterClienteAtivo(HttpServletRequest req) {
        int id = obterClienteAtivoId(req);
        return new ClienteDAO().consultarPorId(id);
    }

    public static boolean definirClienteAtivoId(HttpServletRequest req, int clienteId) {
        ClienteDAO dao = new ClienteDAO();
        Cliente c = dao.consultarPorId(clienteId);
        if (c == null) {
            return false;
        }
        HttpSession session = req.getSession();
        session.setAttribute(ATTR_CLIENTE_ATIVO_ID, c.getId());
        session.removeAttribute("chatConversaAtivaId");
        return true;
    }
}
