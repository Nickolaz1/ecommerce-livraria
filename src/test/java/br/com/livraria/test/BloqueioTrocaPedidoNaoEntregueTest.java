package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.Select;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

@Order(8)
public class BloqueioTrocaPedidoNaoEntregueTest extends BaseTest {

    @Test
    public void testBloqueioTrocaParaPedidoNaoEntregue() throws InterruptedException {
        // 1. Acessa a tela Meus Pedidos e valida que pedidos não ENTREGUE informam que trocas são restritas a pedidos entregues
        driver.get("http://localhost:8080/cliente/pedidos");
        Thread.sleep(2500);

        String pedidosHtml = driver.getPageSource();
        assertTrue(pedidosHtml.contains("Trocas disponíveis somente para pedidos entregues"),
                "Pedidos não entregues devem informar que trocas só estão disponíveis para pedidos entregues.");

        // 2. Acessa a tela de Trocas e valida que o select lista APENAS pedidos ENTREGUE
        driver.get("http://localhost:8080/cliente/trocas");
        Thread.sleep(2500);

        Select selectPedido = new Select(driver.findElement(By.id("selectPedidoTroca")));
        List<WebElement> options = selectPedido.getOptions();
        assertTrue(options.size() > 0, "Deve haver pedidos ENTREGUE disponíveis no select de troca.");

        for (WebElement opt : options) {
            String status = opt.getAttribute("data-status");
            assertEquals("ENTREGUE", status, "Apenas pedidos com status ENTREGUE devem aparecer nas opções do select.");
        }

        // 3. Tenta acessar/forçar troca para um pedido NÃO ENTREGUE (ex: Pedido #22 com status REPROVADA)
        driver.get("http://localhost:8080/cliente/trocas?pedidoId=22");
        Thread.sleep(2500);

        WebElement alertaBloqueio = driver.findElement(By.id("alertaBloqueioTroca"));
        assertTrue(alertaBloqueio.isDisplayed(), "Deve exibir alerta de bloqueio ao tentar trocar pedido não entregue.");
        assertTrue(alertaBloqueio.getText().contains("ENTREGUE"),
                "Mensagem deve informar bloqueio por não estar com status ENTREGUE.");
    }
}
