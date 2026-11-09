package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertTrue;

@Order(7)
public class FluxoStatusAdminTest extends BaseTest {

    @Test
    public void testFluxoStatusAdminDespachoEEntrega() throws InterruptedException {
        // 1. Acessa painel de gestão de pedidos do Administrador
        driver.get("http://localhost:8080/admin/pedidos");
        Thread.sleep(2500);

        // 2. Localiza um botão 'Despachar Pedido →' em um pedido com status APROVADA
        List<WebElement> botoesDespachar = driver.findElements(By.className("btn-despachar"));
        if (botoesDespachar.isEmpty()) {
            // Se houver pedido EM_PROCESSAMENTO, aprova primeiro seguindo a ordem sequencial
            List<WebElement> botoesAprovar = driver.findElements(By.className("btn-aprovar"));
            if (!botoesAprovar.isEmpty()) {
                botoesAprovar.get(0).click();
                Thread.sleep(2500);
                botoesDespachar = driver.findElements(By.className("btn-despachar"));
            }
        }

        assertTrue(botoesDespachar.size() > 0, "Deve haver pelo menos um pedido APROVADA para despacho.");
        
        // 3. Executa a ação sequencial de Despacho (RF0038 / RN0039)
        botoesDespachar.get(0).click();
        Thread.sleep(3000);

        // 4. Valida se o status passou para EM TRANSPORTE
        String pageSource = driver.getPageSource();
        assertTrue(pageSource.contains("Em transporte"), "O status deve ter sido alterado para EM TRANSPORTE.");

        // 5. Localiza o botão sequencial 'Confirmar Entrega →' (RF0039 / RN0040)
        List<WebElement> botoesEntregar = driver.findElements(By.className("btn-entregar"));
        assertTrue(botoesEntregar.size() > 0, "Deve haver botão para confirmar entrega em pedido EM TRANSPORTE.");
        botoesEntregar.get(0).click();
        Thread.sleep(3000);

        // 6. Valida se o status passou para ENTREGUE
        pageSource = driver.getPageSource();
        assertTrue(pageSource.contains("Entregue"), "O status deve ter sido alterado para ENTREGUE.");
    }
}
