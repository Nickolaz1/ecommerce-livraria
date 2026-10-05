package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import static org.junit.jupiter.api.Assertions.assertTrue;
import java.util.List;

@Order(2)
public class CheckoutTest extends BaseTest {

    @Test
    public void testCompraComEnderecoECartaoCadastrados() throws InterruptedException {
        // 1. Acessa o catálogo
        driver.get("http://localhost:8080/cliente/catalogo");
        Thread.sleep(4000);

        // 2. Adiciona o primeiro livro
        driver.findElements(By.className("add-link")).get(0).click();
        Thread.sleep(4000);
        
        // 3. Vai para o carrinho
        driver.findElement(By.className("cart-link")).click();
        Thread.sleep(4000);
        
        // 4. Vai para o checkout (Ir para o Pagamento)
        driver.findElement(By.linkText("Ir para o Pagamento")).click();
        Thread.sleep(4000);
        
        // Na tela de checkout, o endereço preferencial já vem selecionado pelo sistema.
        // 5. Adiciona Cupom Promocional
        new org.openqa.selenium.support.ui.Select(driver.findElement(By.id("selectCupomPromocional"))).selectByValue("BEMVINDO10");
        driver.findElement(By.id("btnAplicarCupom")).click();
        Thread.sleep(4000); // Aguarda visualização do desconto
        // 5. Preenche o valor total no primeiro cartão cadastrado clicando no botão "Máx"
        List<WebElement> botoesMax = driver.findElements(By.xpath("//button[text()='Máx']"));
        assertTrue(botoesMax.size() > 0, "Deveria haver pelo menos um cartão cadastrado com botão Máx.");
        botoesMax.get(0).click();
        Thread.sleep(4000);
        
        // 6. Confirma o pagamento
        driver.findElement(By.id("btnConfirmarCompra")).click();
        Thread.sleep(5000); // Pausa longa para aguardar o processamento e redirecionamento
        
        // 7. Valida se o redirecionamento para a tela de Pedidos ocorreu com sucesso
        String currentUrl = driver.getCurrentUrl();
        assertTrue(currentUrl.contains("/cliente/pedidos"), "Deveria ter redirecionado para a tela de pedidos.");
    }
}
