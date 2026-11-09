package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.Select;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertTrue;

@Order(9)
public class TrocaItemECompraInteiraTest extends BaseTest {

    @Test
    public void testSolicitarTrocaItemETrocaCompraInteira() throws InterruptedException {
        // 1. Acessa Meus Pedidos e clica em "Solicitar Troca" em um pedido específico ENTREGUE
        driver.get("http://localhost:8080/cliente/pedidos");
        Thread.sleep(2500);

        List<WebElement> botoesSolicitarTroca = driver.findElements(By.className("btn-solicitar-troca"));
        assertTrue(botoesSolicitarTroca.size() > 0, "Deve haver botão Solicitar Troca em pedidos ENTREGUE.");
        botoesSolicitarTroca.get(0).click();
        Thread.sleep(2500);

        // Verifica que os dados do pedido clicado foram pré-carregados na tela de troca
        WebElement cardPreCarregado = driver.findElement(By.id("cardDadosPedidoSelecionado"));
        assertTrue(cardPreCarregado.isDisplayed(), "Os dados do pedido selecionado devem vir carregados na tela de troca.");

        // 2. SOLICITAÇÃO 1: Troca de um item avulso do pedido carregado
        Select selectTipo = new Select(driver.findElement(By.id("selectTipoTroca")));
        selectTipo.selectByValue("ITEM");
        Thread.sleep(1000);

        driver.findElement(By.name("descricao")).sendKeys("Solicitação de teste para item avulso");
        driver.findElement(By.id("btnEnviarTroca")).click();
        Thread.sleep(3000);

        // Valida registro na lista de trocas
        String pageSource = driver.getPageSource();
        assertTrue(pageSource.contains("EM TROCA"), "Deve haver troca registrada com status EM TROCA.");

        // 3. SOLICITAÇÃO 2: Troca de uma compra inteira
        Select selectPedido = new Select(driver.findElement(By.id("selectPedidoTroca")));
        assertTrue(selectPedido.getOptions().size() > 0, "Deve haver pedido ENTREGUE disponível no select.");
        selectPedido.selectByIndex(0);
        Thread.sleep(1000);

        selectTipo = new Select(driver.findElement(By.id("selectTipoTroca")));
        selectTipo.selectByValue("COMPRA_INTEIRA");
        Thread.sleep(1000);

        driver.findElement(By.name("descricao")).clear();
        driver.findElement(By.name("descricao")).sendKeys("Solicitação de teste para compra inteira");
        driver.findElement(By.id("btnEnviarTroca")).click();
        Thread.sleep(3000);

        pageSource = driver.getPageSource();
        assertTrue(pageSource.contains("Compra Inteira") || pageSource.contains("compra inteira"),
                "Deve haver registro da troca de compra inteira.");
    }
}
