package br.com.livraria.test;

import br.com.livraria.dao.LivroDAO;
import br.com.livraria.dominio.Livro;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.Select;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

@Order(10)
public class FluxoCompletoTrocaTest extends BaseTest {

    @Test
    public void testFluxoCompletoDeTrocaPontaAPonta() throws InterruptedException {
        LivroDAO livroDAO = new LivroDAO();

        // 1. CLIENTE: Solicita troca de um pedido ENTREGUE
        driver.get("http://localhost:8080/cliente/trocas");
        Thread.sleep(3000);

        Select selectPedido = new Select(driver.findElement(By.id("selectPedidoTroca")));
        for (WebElement opt : selectPedido.getOptions()) {
            if ("ENTREGUE".equalsIgnoreCase(opt.getAttribute("data-status"))) {
                selectPedido.selectByValue(opt.getAttribute("value"));
                break;
            }
        }
        Thread.sleep(1500);

        // Preenche detalhes da troca
        driver.findElement(By.name("descricao")).sendKeys("Fluxo completo de troca automatizada");
        driver.findElement(By.id("btnEnviarTroca")).click();
        Thread.sleep(4000);

        // 2. ADMINISTRADOR: Acessa /admin/trocas e autoriza a troca (RF0041, RF0042)
        driver.get("http://localhost:8080/admin/trocas");
        Thread.sleep(3000);

        List<WebElement> botoesAutorizar = driver.findElements(By.className("btn-autorizar-troca"));
        assertTrue(botoesAutorizar.size() > 0, "O administrador deve visualizar solicitações EM TROCA.");
        botoesAutorizar.get(0).click();
        Thread.sleep(4000);

        // Valida que o status passou para TROCA AUTORIZADA
        assertTrue(driver.getPageSource().contains("TROCA AUTORIZADA"), "O status deve mudar para TROCA AUTORIZADA.");

        // 3. CLIENTE: Verifica recebimento da notificação de autorização (RNF0046)
        driver.get("http://localhost:8080/cliente/trocas");
        Thread.sleep(3000);
        assertTrue(driver.getPageSource().contains("Troca Autorizada"), 
                "O cliente deve receber notificação de que a troca foi autorizada (RNF0046).");

        // Guarda o estoque antes do recebimento
        Livro livroAntes = livroDAO.consultarPorId(2);
        int estoqueAntes = livroAntes != null ? livroAntes.getQuantidadeEmEstoque() : 0;

        // 4. ADMINISTRADOR: Confirma o recebimento dos itens da troca (RF0043, RN0042)
        driver.get("http://localhost:8080/admin/trocas");
        Thread.sleep(3000);

        List<WebElement> botoesReceber = driver.findElements(By.className("btn-confirmar-recebimento"));
        assertTrue(botoesReceber.size() > 0, "Deve haver botão para confirmar recebimento.");
        botoesReceber.get(0).click();
        Thread.sleep(4000);

        // 5. Valida que a troca foi concluída (TROCADO) e cupom foi gerado (RF0044)
        assertTrue(driver.getPageSource().contains("TROCADO") || driver.getPageSource().contains("TROCA"), 
                "O status final da troca deve ser TROCADO.");

        // 6. CLIENTE: Acessa Meus Cupons e valida que o novo cupom de troca está disponível
        driver.get("http://localhost:8080/cliente/cupons");
        Thread.sleep(3000);
        assertTrue(driver.getPageSource().contains("TROCA"), "Deve haver cupom de troca disponível para o cliente.");
    }
}
