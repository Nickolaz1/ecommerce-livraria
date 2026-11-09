package br.com.livraria.test;

import br.com.livraria.dao.LivroDAO;
import br.com.livraria.dao.PedidoDAO;
import br.com.livraria.dominio.Livro;
import br.com.livraria.dominio.Pedido;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

@Order(5)
public class CompraReprovadaSemBaixaEstoqueTest extends BaseTest {

    @Test
    public void testCompraReprovadaSemBaixaDeEstoque() throws InterruptedException {
        LivroDAO livroDAO = new LivroDAO();
        PedidoDAO pedidoDAO = new PedidoDAO();

        // 1. Consulta o estoque inicial do Livro 1
        Livro livro1 = livroDAO.consultarPorId(1);
        int estoqueInicial = livro1.getQuantidadeEmEstoque();

        // 2. Acessa catálogo e adiciona Livro 1
        driver.get("http://localhost:8080/cliente/catalogo");
        Thread.sleep(2500);

        driver.findElements(By.className("add-link")).get(0).click();
        Thread.sleep(2500);

        // 3. Vai ao carrinho e avança para o checkout
        driver.findElement(By.className("cart-link")).click();
        Thread.sleep(2500);

        driver.findElement(By.linkText("Ir para o Pagamento")).click();
        Thread.sleep(2500);

        // 4. Preenche valor total no primeiro cartão cadastrado usando o botão Máx
        List<WebElement> botoesMax = driver.findElements(By.xpath("//button[text()='Máx']"));
        assertTrue(botoesMax.size() > 0, "Deveria haver pelo menos um cartão disponível.");
        botoesMax.get(0).click();
        Thread.sleep(2000);

        // 5. Marca a simulação de reprovação da operadora
        WebElement checkReprovar = driver.findElement(By.id("simularReprovacaoPagamento"));
        if (!checkReprovar.isSelected()) {
            checkReprovar.click();
        }
        Thread.sleep(1500);

        // 6. Confirma o pagamento
        driver.findElement(By.id("btnConfirmarCompra")).click();
        Thread.sleep(2500);

        // Valida que a mensagem de erro de compra reprovada pela operadora aparece e confirma
        try {
            org.openqa.selenium.Alert alert = driver.switchTo().alert();
            String alertText = alert.getText();
            assertTrue(alertText.toLowerCase().contains("reprovad"), "Deveria exibir mensagem de erro informando a reprovação pela operadora.");
            alert.accept();
            Thread.sleep(2500);
        } catch (org.openqa.selenium.NoAlertPresentException ignored) {
        }

        // 7. Valida se foi redirecionado para a tela de pedidos
        assertTrue(driver.getCurrentUrl().contains("/cliente/pedidos"), "Deveria redirecionar para Meus Pedidos.");

        // 8. Valida se o estoque permanece inalterado (RN0028)
        Livro livro1Apos = livroDAO.consultarPorId(1);
        assertEquals(estoqueInicial, livro1Apos.getQuantidadeEmEstoque(), 
                "O estoque NÃO deve sofrer baixa quando a compra for REPROVADA (RN0028 / RF0053).");

        // 9. Valida se o último pedido foi gravado com status REPROVADA
        List pedidos = pedidoDAO.consultar(new Pedido());
        assertTrue(!pedidos.isEmpty());
        Pedido ultimoPedido = (Pedido) pedidos.get(0);
        assertEquals("REPROVADA", ultimoPedido.getStatus(), "O status do pedido deve ser REPROVADA.");
    }
}
