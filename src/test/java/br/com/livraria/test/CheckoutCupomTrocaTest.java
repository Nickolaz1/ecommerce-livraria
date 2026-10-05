package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.Select;
import static org.junit.jupiter.api.Assertions.assertTrue;
import java.util.List;

@Order(6)
public class CheckoutCupomTrocaTest extends BaseTest {

    @Test
    public void testCompraComCupomECartaoInferiorA10() throws InterruptedException {
        // 1. Acessa o catálogo e adiciona DOIS livros
        driver.get("http://localhost:8080/cliente/catalogo");
        Thread.sleep(4000);

        // O primeiro e o segundo livro somados (R$ 30,60 + R$ 60,75) dão R$ 91,35
        // Com o frete (aprox. R$ 10), o total passa um pouco dos 100 reais
        driver.findElements(By.className("add-link")).get(0).click();
        Thread.sleep(4000);
        
        driver.findElements(By.className("add-link")).get(1).click();
        Thread.sleep(4000);
        
        // Vai para o carrinho e depois para o checkout
        driver.findElement(By.className("cart-link")).click();
        Thread.sleep(4000);
        driver.findElement(By.linkText("Ir para o Pagamento")).click();
        Thread.sleep(4000);
        
        // 2. Adiciona Cupom de Troca
        driver.findElement(By.xpath("//button[text()='+ Adicionar Cupom de Troca']")).click();
        Thread.sleep(3000); // Aguarda modal de cupom abrir
        
        Select selectCupom = new Select(driver.findElement(By.id("selectCupomTrocaModal")));
        selectCupom.selectByValue("TROCA04"); // Cupom de R$ 100,00
        Thread.sleep(3000); // Pausa visual para ver o cupom selecionado
        
        driver.findElement(By.id("btnConfirmarCupomTroca")).click();
        Thread.sleep(4000); // Aguarda o cupom ser inserido na tela via Javascript
        
        // 3. Preenche o restante no primeiro cartão de crédito
        List<WebElement> botoesMax = driver.findElements(By.xpath("//button[text()='Máx']"));
        assertTrue(botoesMax.size() > 0, "Deveria haver cartões cadastrados.");
        
        // Clica no botão "Máx" do primeiro cartão (que agora receberá um valor bem baixo, tipo R$ 1.35)
        botoesMax.get(0).click();
        Thread.sleep(4000); // Pausa visual para admirar o valor menor que R$ 10,00 no cartão!
        
        // Como a janela modal de cupom e o alert podem se cruzar em falhas,
        // vamos garantir que o alert do Selenium não estoure caso o valor passe das regras
        try {
            driver.switchTo().alert().accept();
        } catch(Exception e) {
            // Ignora se não houver alerta (significa que o botão Máx funcionou certinho)
        }
        
        // 4. Confirma o pagamento
        driver.findElement(By.id("btnConfirmarCompra")).click();
        Thread.sleep(6000); // Pausa longa para aguardar o redirecionamento
        
        // 5. Valida se o redirecionamento ocorreu com sucesso sem alertas de bloqueio
        String currentUrl = driver.getCurrentUrl();
        assertTrue(currentUrl.contains("/cliente/pedidos"), "Deveria ter redirecionado para a tela de pedidos.");
    }
}
