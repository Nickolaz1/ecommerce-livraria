/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

CREATE TABLE IF NOT EXISTS `autores` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nome` (`nome`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `bandeiras` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nome` (`nome`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `categorias` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nome` (`nome`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `clientes` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `genero` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `data_nascimento` date NOT NULL,
  `cpf` varchar(14) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo_telefone` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ddd` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
  `numero_telefone` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `senha` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ranking` int DEFAULT '0',
  `ativo` tinyint(1) DEFAULT '1',
  `data_cadastro` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `cpf` (`cpf`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `cartoes_credito` (
  `id` int NOT NULL AUTO_INCREMENT,
  `cliente_id` int NOT NULL,
  `bandeira_id` int NOT NULL,
  `numero` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nome_impresso` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `validade` varchar(7) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cvv` varchar(4) COLLATE utf8mb4_unicode_ci NOT NULL,
  `preferencial` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `cliente_id` (`cliente_id`),
  KEY `bandeira_id` (`bandeira_id`),
  CONSTRAINT `cartoes_credito_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cartoes_credito_ibfk_2` FOREIGN KEY (`bandeira_id`) REFERENCES `bandeiras` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `cupons` (
  `id` int NOT NULL AUTO_INCREMENT,
  `codigo` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo_desconto` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `valor` decimal(10,2) NOT NULL,
  `validade` date DEFAULT NULL,
  `usado` tinyint(1) DEFAULT '0',
  `cliente_id` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `codigo` (`codigo`),
  KEY `cliente_id` (`cliente_id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `editoras` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nome` (`nome`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `enderecos` (
  `id` int NOT NULL AUTO_INCREMENT,
  `cliente_id` int NOT NULL,
  `tipo_residencia` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tipo_logradouro` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `logradouro` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `numero` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `complemento` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bairro` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cep` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cidade` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `pais` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT 'Brasil',
  `observacoes` text COLLATE utf8mb4_unicode_ci,
  `tipo_endereco` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `frase_identificacao` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `preferencial` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `cliente_id` (`cliente_id`),
  CONSTRAINT `enderecos_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `fornecedores` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nome` (`nome`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `grupos_precificacao` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `margem_lucro` decimal(5,2) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nome` (`nome`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `livros` (
  `id` int NOT NULL AUTO_INCREMENT,
  `titulo` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ano` int NOT NULL,
  `edicao` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `isbn` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `numero_paginas` int NOT NULL,
  `sinopse` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `altura` decimal(5,2) NOT NULL,
  `largura` decimal(5,2) NOT NULL,
  `peso` decimal(5,2) NOT NULL,
  `profundidade` decimal(5,2) NOT NULL,
  `codigo_barras` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `autor_id` int NOT NULL,
  `editora_id` int NOT NULL,
  `grupo_precificacao_id` int NOT NULL,
  `quantidade_em_estoque` int NOT NULL DEFAULT '0',
  `preco_venda` decimal(10,2) NOT NULL DEFAULT '0.00',
  `ativo` tinyint(1) DEFAULT '1',
  `motivo_inativacao` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `categoria_inativacao` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `motivo_ativacao` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `categoria_ativacao` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `isbn` (`isbn`),
  UNIQUE KEY `codigo_barras` (`codigo_barras`),
  KEY `autor_id` (`autor_id`),
  KEY `editora_id` (`editora_id`),
  KEY `grupo_precificacao_id` (`grupo_precificacao_id`),
  CONSTRAINT `livros_ibfk_1` FOREIGN KEY (`autor_id`) REFERENCES `autores` (`id`),
  CONSTRAINT `livros_ibfk_2` FOREIGN KEY (`editora_id`) REFERENCES `editoras` (`id`),
  CONSTRAINT `livros_ibfk_3` FOREIGN KEY (`grupo_precificacao_id`) REFERENCES `grupos_precificacao` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `estoque` (
  `id` int NOT NULL AUTO_INCREMENT,
  `livro_id` int NOT NULL,
  `fornecedor_id` int NOT NULL,
  `quantidade` int NOT NULL,
  `valor_custo` decimal(10,2) NOT NULL,
  `data_entrada` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `livro_id` (`livro_id`),
  KEY `fornecedor_id` (`fornecedor_id`),
  CONSTRAINT `estoque_ibfk_1` FOREIGN KEY (`livro_id`) REFERENCES `livros` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `estoque_ibfk_2` FOREIGN KEY (`fornecedor_id`) REFERENCES `fornecedores` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `estoque_chk_1` CHECK ((`quantidade` > 0)),
  CONSTRAINT `estoque_chk_2` CHECK ((`valor_custo` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `livros_categorias` (
  `livro_id` int NOT NULL,
  `categoria_id` int NOT NULL,
  PRIMARY KEY (`livro_id`,`categoria_id`),
  KEY `categoria_id` (`categoria_id`),
  CONSTRAINT `livros_categorias_ibfk_1` FOREIGN KEY (`livro_id`) REFERENCES `livros` (`id`) ON DELETE CASCADE,
  CONSTRAINT `livros_categorias_ibfk_2` FOREIGN KEY (`categoria_id`) REFERENCES `categorias` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `pedidos` (
  `id` int NOT NULL AUTO_INCREMENT,
  `cliente_id` int NOT NULL,
  `endereco_id` int NOT NULL,
  `subtotal` decimal(10,2) NOT NULL,
  `frete` decimal(10,2) NOT NULL,
  `total` decimal(10,2) NOT NULL,
  `status` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `data_pedido` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `cliente_id` (`cliente_id`),
  KEY `endereco_id` (`endereco_id`),
  KEY `idx_pedidos_status_data` (`status`, `data_pedido`),
  CONSTRAINT `pedidos_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`),
  CONSTRAINT `pedidos_ibfk_2` FOREIGN KEY (`endereco_id`) REFERENCES `enderecos` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `itens_pedido` (
  `id` int NOT NULL AUTO_INCREMENT,
  `pedido_id` int NOT NULL,
  `livro_id` int NOT NULL,
  `quantidade` int NOT NULL,
  `preco_unitario` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `pedido_id` (`pedido_id`),
  KEY `livro_id` (`livro_id`),
  CONSTRAINT `itens_pedido_ibfk_1` FOREIGN KEY (`pedido_id`) REFERENCES `pedidos` (`id`),
  CONSTRAINT `itens_pedido_ibfk_2` FOREIGN KEY (`livro_id`) REFERENCES `livros` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=50 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `bloqueios_estoque` (
  `id` int NOT NULL AUTO_INCREMENT,
  `session_id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `livro_id` int NOT NULL,
  `quantidade` int NOT NULL,
  `data_bloqueio` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `livro_id` (`livro_id`),
  KEY `session_id` (`session_id`),
  CONSTRAINT `bloqueios_estoque_ibfk_1` FOREIGN KEY (`livro_id`) REFERENCES `livros` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `trocas` (
  `id` int NOT NULL AUTO_INCREMENT,
  `pedido_id` int NOT NULL,
  `cliente_id` int NOT NULL,
  `tipo` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ITEM',
  `status` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'EM_TROCA',
  `motivo` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descricao` text COLLATE utf8mb4_unicode_ci,
  `valor_total` decimal(10,2) NOT NULL DEFAULT '0.00',
  `cupom_gerado_id` int DEFAULT NULL,
  `data_solicitacao` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `data_atualizacao` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `pedido_id` (`pedido_id`),
  KEY `cliente_id` (`cliente_id`),
  CONSTRAINT `trocas_ibfk_1` FOREIGN KEY (`pedido_id`) REFERENCES `pedidos` (`id`),
  CONSTRAINT `trocas_ibfk_2` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `itens_troca` (
  `id` int NOT NULL AUTO_INCREMENT,
  `troca_id` int NOT NULL,
  `item_pedido_id` int NOT NULL,
  `livro_id` int NOT NULL,
  `quantidade` int NOT NULL,
  `preco_unitario` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `troca_id` (`troca_id`),
  KEY `item_pedido_id` (`item_pedido_id`),
  KEY `livro_id` (`livro_id`),
  CONSTRAINT `itens_troca_ibfk_1` FOREIGN KEY (`troca_id`) REFERENCES `trocas` (`id`) ON DELETE CASCADE,
  CONSTRAINT `itens_troca_ibfk_2` FOREIGN KEY (`item_pedido_id`) REFERENCES `itens_pedido` (`id`),
  CONSTRAINT `itens_troca_ibfk_3` FOREIGN KEY (`livro_id`) REFERENCES `livros` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `notificacoes_cliente` (
  `id` int NOT NULL AUTO_INCREMENT,
  `cliente_id` int NOT NULL,
  `titulo` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `mensagem` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `lida` tinyint(1) NOT NULL DEFAULT '0',
  `data_criacao` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `cliente_id` (`cliente_id`),
  CONSTRAINT `notificacoes_cliente_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `logs_transacao` (
  `id` int NOT NULL AUTO_INCREMENT,
  `usuario_responsavel` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `operacao` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `entidade` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `dados_alterados` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `data_hora` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ==============================================================
-- TABELAS RNF0044 — PREFERÊNCIAS, CHATBOT, FEEDBACK E TREINAMENTO IA
-- ==============================================================

CREATE TABLE IF NOT EXISTS `preferencias_cliente` (
  `id` int NOT NULL AUTO_INCREMENT,
  `cliente_id` int NOT NULL,
  `autores_favoritos` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `temas_interesse` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `estilo_leitura` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `data_atualizacao` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_pref_cliente` (`cliente_id`),
  CONSTRAINT `preferencias_cliente_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `preferencias_cliente_categorias` (
  `cliente_id` int NOT NULL,
  `categoria_id` int NOT NULL,
  PRIMARY KEY (`cliente_id`, `categoria_id`),
  KEY `categoria_id` (`categoria_id`),
  CONSTRAINT `pref_cat_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE CASCADE,
  CONSTRAINT `pref_cat_ibfk_2` FOREIGN KEY (`categoria_id`) REFERENCES `categorias` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `chat_conversas` (
  `id` int NOT NULL AUTO_INCREMENT,
  `cliente_id` int NOT NULL,
  `titulo` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Conversa com Recomendador',
  `data_criacao` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `data_atualizacao` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_chat_conv_cliente` (`cliente_id`),
  CONSTRAINT `chat_conversas_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `chat_mensagens` (
  `id` int NOT NULL AUTO_INCREMENT,
  `conversa_id` int NOT NULL,
  `remetente` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `conteudo` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `livros_recomendados_ids` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `modelo_versao` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `data_envio` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_chat_msg_conversa` (`conversa_id`),
  CONSTRAINT `chat_mensagens_ibfk_1` FOREIGN KEY (`conversa_id`) REFERENCES `chat_conversas` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `chat_feedback` (
  `id` int NOT NULL AUTO_INCREMENT,
  `mensagem_id` int NOT NULL,
  `cliente_id` int NOT NULL,
  `avaliacao` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `comentario` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `incorporado_treino` tinyint(1) NOT NULL DEFAULT '0',
  `data_avaliacao` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_feedback_mensagem` (`mensagem_id`),
  KEY `idx_feedback_cliente` (`cliente_id`),
  KEY `idx_feedback_incorporado` (`incorporado_treino`),
  CONSTRAINT `chat_feedback_ibfk_1` FOREIGN KEY (`mensagem_id`) REFERENCES `chat_mensagens` (`id`) ON DELETE CASCADE,
  CONSTRAINT `chat_feedback_ibfk_2` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=50 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `ia_versoes_modelo` (
  `id` int NOT NULL AUTO_INCREMENT,
  `versao` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `modelo_base` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nome_modelo_ollama` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_exemplos_treino` int NOT NULL DEFAULT '0',
  `qtd_vendas_usadas` int NOT NULL DEFAULT '0',
  `qtd_feedbacks_usados` int NOT NULL DEFAULT '0',
  `loss_inicial` decimal(8,4) DEFAULT NULL,
  `loss_final` decimal(8,4) DEFAULT NULL,
  `observacoes` text COLLATE utf8mb4_unicode_ci,
  `ativo` tinyint(1) NOT NULL DEFAULT '1',
  `data_treinamento` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ==============================================================
-- CARGA INICIAL DE DADOS
-- ==============================================================

INSERT INTO `autores` VALUES (5,'Agatha Christie'),(4,'George Orwell'),(1,'Isaac Asimov'),(2,'J.R.R. Tolkien'),(3,'Robert C. Martin');

INSERT INTO `bandeiras` VALUES (3,'Amex'),(4,'Elo'),(5,'Hipercard'),(2,'Mastercard'),(1,'Visa');

INSERT INTO `categorias` VALUES (5,'Distopia'),(2,'Fantasia'),(1,'Ficção Científica'),(4,'Romance'),(6,'Suspense e Mistério'),(3,'Tecnologia e Programação');

INSERT INTO `clientes` VALUES 
(1,'Raul Carlos','Masculino','2019-01-08','04014415040','Fixo','11','92254789','raulcarlos@teste.com.br','6b7a8a40eb42d9b6593930c0a4ca9946792e235709bc074ca056d9aefaa37b61',1,1,'2026-09-18 18:36:58'),
(2,'William Shakespeare','Masculino','2026-09-18','54125478965','Celular','011','964587454','will@teste.com','6b7a8a40eb42d9b6593930c0a4ca9946792e235709bc074ca056d9aefaa37b61',3,1,'2026-09-18 22:02:08'),
(5,'Talita Souza','Feminino','2026-09-16','01541215465','Celular','11','985654121','talita@teste.com','5261af522892402a6834fdfd66463b2cb697f5e16b756ed63c8696681de8cf17',2,1,'2026-09-20 01:21:31'),
(9,'João da Silva','Masculino','1990-05-15','11111111111','Celular','11','999990001','joao.mock@email.com','a2ca37fe6fdc490b8f7ce841e1701a169d2b1697c6b5b5c63f94abb8f9b6d6dd',2,1,'2026-09-21 18:11:58'),
(10,'Maria Fernanda Souza','Feminino','1985-10-20','22222222222','Celular','21','999990002','maria.mock@email.com','a2ca37fe6fdc490b8f7ce841e1701a169d2b1697c6b5b5c63f94abb8f9b6d6dd',0,1,'2026-09-21 18:11:58'),
(11,'Carlos Costa Silva','Masculino','1995-02-28','33333333333','Celular','31','999990003','carlos.mock@email.com','a2ca37fe6fdc490b8f7ce841e1701a169d2b1697c6b5b5c63f94abb8f9b6d6dd',0,1,'2026-09-21 18:11:58'),
(12,'Ana Beatriz Lima','Feminino','1992-08-10','44444444444','Celular','41','999990004','ana.mock@email.com','a2ca37fe6fdc490b8f7ce841e1701a169d2b1697c6b5b5c63f94abb8f9b6d6dd',1,1,'2026-09-21 18:11:58'),
(13,'Pedro Henrique Alves','Masculino','1988-12-05','55555555555','Celular','51','999990005','pedro.mock@email.com','a2ca37fe6fdc490b8f7ce841e1701a169d2b1697c6b5b5c63f94abb8f9b6d6dd',3,1,'2026-09-21 18:11:58');

INSERT INTO `cartoes_credito` VALUES 
(1,1,3,'1111111111111111','raul carlos','12/28','123',1),
(2,1,1,'1245456985471452','raul carlos','12/31','514',0),
(3,1,2,'4512451789562154','raul carlos','12/35','123',0),
(4,2,5,'5487965874541214','will shake','12/28','123',0),
(5,2,4,'9854784578456232','will shake','12/36','854',0),
(6,2,5,'4154784521458745','will shake','12/54','123',0),
(7,2,4,'5412145478451254','will shake','12/32','541',1),
(8,5,3,'1234564454545454','Talita souza','12/56','456',1),
(11,9,1,'1111222233334444','JOAO DA SILVA','12/30','123',1),
(12,10,2,'5555666677778888','MARIA F SOUZA','10/28','456',1),
(13,11,1,'9999000011112222','CARLOS E COSTA','05/29','789',1),
(14,12,3,'3333444455556666','ANA B LIMA','08/27','321',1),
(15,13,2,'7777888899990000','PEDRO H ALVES','11/31','654',0),
(16,13,1,'5412457898563254','não informado','12/35','356',1);

INSERT INTO `cupons` VALUES 
(1,'BEMVINDO10','PROMOCIONAL','PORCENTAGEM',10.00,'2026-12-31',0,NULL),
(2,'LEITORFIEL','PROMOCIONAL','VALOR',15.00,'2026-12-31',0,NULL),
(3,'TROCA03','TROCA','VALOR',45.00,'2026-12-31',0,NULL),
(4,'TROCA04','TROCA','VALOR',100.00,'2026-12-31',0,NULL),
(5,'TROCA07','TROCA','PORCENTAGEM',20.00,'2026-12-31',0,NULL),
(6,'TROCA-TALITA60','TROCA','VALOR',60.75,'2026-12-31',0,5),
(7,'TROCA-JOAO30','TROCA','VALOR',30.60,'2026-12-31',1,9),
(8,'TROCA-MARIA72','TROCA','VALOR',72.00,'2026-12-31',0,10),
(9,'TROCA-CARLOS29','TROCA','VALOR',29.70,'2026-12-31',0,11),
(10,'TROCA-ANA45','TROCA','VALOR',45.90,'2026-12-31',1,12),
(11,'TROCA-PEDRO50','TROCA','VALOR',50.00,'2026-12-31',0,13),
(12,'TROCA-RAUL58','TROCA','VALOR',58.90,'2026-12-31',0,1);

INSERT INTO `editoras` VALUES (1,'Aleph'),(3,'Alta Books'),(4,'Companhia das Letras'),(5,'Globo Livros'),(2,'HarperCollins');

INSERT INTO `enderecos` VALUES 
(1,1,'Casa','Rua','Registro Velho','15','','Jardim Bartira','08151520','São Paulo','SP','Brasil','','Ambos','Casa',1),
(2,2,'Apartamento','Avenida','Paulista','1000','Apto 42','Bela Vista','01310100','São Paulo','SP','Brasil','Portaria 24h','Ambos','Meu Apartamento',1),
(3,1,'Casa','Rua','Rua Ilha de Amboino','10','A','Jardim Soares','08460060','São Paulo','sp','Brasil',NULL,'Entrega','Casa',0),
(5,2,'Casa','Rua','Ilha de Amboino','15','','Jardim Soares','08460060','São Paulo','SP','Brasil','','Ambos','Casa',0),
(6,2,'Casa','Avenida','Teóphilo Salustiano','215','A','Vila Mogilar','08773080','Mogi das Cruzes','SP','Brasil','Somente entrega','Entrega','Trabalho',0),
(8,2,'Casa','Rua','Rua Registro Velho','1','A','Jardim Bartira','08460380','São Paulo','RS','Brasil','','Ambos','casa na praia',1),
(9,2,'Casa','Rua','Ilha de Amboino','250','','Jardim Soares','08460060','São Paulo','SP','Brasil','endereço de teste','Entrega','casa 2',0),
(10,5,'Casa','Rua','Ilha de Amboino','56','','Jardim Soares','08460060','São Paulo','SP','Brasil','','Ambos','Casa',0),
(11,5,'Casa','Rua','Fernando Malo','15','','Jardim Soares','08460380','São Paulo','SP','Brasil','','Ambos','casa do vizinho',1),
(14,9,'Casa','Rua','das Flores','123','','Centro','01000000','São Paulo','SP','Brasil','Casa verde','Ambos','Minha Casa',1),
(15,10,'Apartamento','Avenida','Paulista','1000','Apto 42','Bela Vista','01310100','São Paulo','SP','Brasil','Portaria 24h','Ambos','Meu Apartamento',1),
(16,11,'Casa','Rua','da Paz','45','','Savassi','30110000','Belo Horizonte','MG','Brasil','','Entrega','Trabalho',1),
(17,11,'Apartamento','Rua','Mato Grosso','200','Apto 10','Barro Preto','30180000','Belo Horizonte','MG','Brasil','','Cobrança','Casa dos Pais',0),
(18,12,'Casa','Travessa','do Sol','99','','Batel','80420000','Curitiba','PR','Brasil','','Ambos','Casa',1),
(20,13,'Casa','Rua','Ilha de Amboino','500','','Jardim Soares','08460060','São Paulo','SP','Brasil','','Entrega','Casa dos pais',1),
(21,13,'Apartamento','Rua','Fernando Malo','45','Bloco B','Jardim Soares','08460380','São Paulo','SP','Brasil','','Cobrança','Casa nova',0),
(23,1,'Casa','Avenida','Cais do Apolo','75','','Recife','50030230','Recife','PE','Brasil','','Ambos','Casa',0),
(24,1,'Sobrado','Praça','Tiradentes','15','','Centro','80020100','Curitiba','PR','Brasil','','Entrega','Trabalho',0);

INSERT INTO `fornecedores` VALUES (2,'Atacadão dos Livros'),(1,'Distribuidora Literária S.A.');

INSERT INTO `grupos_precificacao` VALUES (1,'Lançamento',35.00),(2,'Promoção',10.00),(3,'Padrão',20.00);

INSERT INTO `livros` VALUES 
(1,'Fundação',1951,'1ª Edição','9788576570500',240,'O Império Galáctico está à beira do colapso e Hari Seldon tenta salvar o conhecimento humano.',23.00,16.00,0.45,1.50,'7891000000001',1,1,3,50,30.60,1,NULL,NULL,NULL,NULL),
(2,'O Senhor dos Anéis: A Sociedade do Anel',1954,'Edição Especial','9788595086357',576,'A jornada de Frodo Bolseiro para destruir o Um Anel.',23.00,15.50,0.85,3.50,'7891000000002',2,2,1,30,60.75,1,NULL,NULL,NULL,NULL),
(3,'Clean Code: Habilidades Práticas do Agile Software',2008,'1ª Edição','9788576082675',425,'Boas práticas e diretrizes para escrever códigos limpos e legíveis.',24.00,17.00,0.80,2.50,'7891000000003',3,3,3,100,72.00,1,NULL,NULL,NULL,NULL),
(4,'1984',1949,'Nova Edição','9788535914849',416,'Winston Smith vive sob o olhar opressivo do Grande Irmão em um estado totalitário.',21.00,14.00,0.40,2.00,'7891000000004',4,4,2,20,16.50,1,NULL,NULL,NULL,NULL),
(5,'A Revolução dos Bichos',1945,'Edição de Bolso','9788535909555',152,'Os animais de uma fazenda se rebelam contra os humanos, mas acabam criando uma nova tirania.',21.00,14.00,0.20,1.00,'7891000000005',4,4,3,45,14.40,1,NULL,NULL,NULL,NULL),
(6,'O Assassinato no Expresso do Oriente',1934,'Edição de Colecionador','9788525424522',288,'Hercule Poirot precisa resolver um misterioso assassinato ocorrido a bordo de um luxuoso trem.',23.00,16.00,0.35,1.50,'7891000000006',5,5,1,60,29.70,1,NULL,NULL,NULL,NULL);

INSERT INTO `estoque` VALUES 
(1,1,1,50,25.50,'2026-10-04 05:18:42'),
(2,2,2,30,45.00,'2026-10-04 05:18:42'),
(3,3,1,100,60.00,'2026-10-04 05:18:42'),
(4,4,2,20,15.00,'2026-10-04 05:18:42'),
(5,5,1,45,12.00,'2026-10-04 05:18:42'),
(6,6,2,60,22.00,'2026-10-04 05:18:42');

INSERT INTO `livros_categorias` VALUES (1,1),(4,1),(2,2),(3,3),(6,4),(4,5),(5,5),(6,6);

-- ==============================================================
-- PEDIDOS E ITENS (HISTÓRICO DE VENDAS PARA ANÁLISE E TESTES)
-- ==============================================================

INSERT INTO `pedidos` VALUES 
(1,1,1,145.80,15.00,160.80,'EM_TRANSPORTE','2026-09-02 10:00:00'),
(2,1,1,58.90,10.00,68.90,'ENTREGUE','2026-08-24 15:30:00'),
(3,2,2,145.80,15.00,160.80,'EM_TRANSPORTE','2026-09-02 10:00:00'),
(4,2,2,58.90,10.00,68.90,'ENTREGUE','2026-08-24 15:30:00'),
(5,1,3,72.00,12.50,84.50,'APROVADA','2026-10-04 05:55:02'),
(6,1,1,121.05,17.50,138.55,'APROVADA','2026-10-04 05:56:14'),
(7,1,3,221.25,20.00,241.25,'ENTREGUE','2026-10-04 06:12:49'),
(8,1,3,60.75,12.50,73.25,'ENTREGUE','2026-10-04 06:14:30'),
(9,1,3,105.00,17.50,122.50,'ENTREGUE','2026-10-04 06:21:38'),
-- Massa de dados histórica por meses para o gráfico de linhas (status ENTREGUE)
(10,1,1,121.50,15.00,136.50,'ENTREGUE','2026-05-10 11:00:00'),
(11,2,2,91.80,15.00,106.80,'ENTREGUE','2026-05-20 14:00:00'),
(12,1,1,144.00,10.00,154.00,'ENTREGUE','2026-06-12 09:30:00'),
(13,2,2,59.40,15.00,74.40,'ENTREGUE','2026-06-25 16:00:00'),
(14,1,1,182.25,15.00,197.25,'ENTREGUE','2026-07-08 10:15:00'),
(15,2,2,216.00,10.00,226.00,'ENTREGUE','2026-07-22 17:45:00'),
(16,1,1,99.00,15.00,114.00,'ENTREGUE','2026-08-05 12:00:00'),
(17,2,2,153.00,15.00,168.00,'ENTREGUE','2026-08-18 15:20:00'),
(18,1,1,243.00,10.00,253.00,'ENTREGUE','2026-09-10 13:40:00'),
(19,2,2,288.00,15.00,303.00,'ENTREGUE','2026-09-25 18:00:00'),
(20,1,1,118.80,10.00,128.80,'ENTREGUE','2026-10-05 14:10:00'),
-- Compras com status NÃO ENTREGUE (não devem entrar no gráfico de análise)
(21,2,2,121.50,15.00,136.50,'EM_TRANSPORTE','2026-10-15 16:30:00'),
(22,1,1,72.00,10.00,82.00,'REPROVADA','2026-10-20 11:25:00'),
-- Vendas diversificadas ao longo de todo o ano utilizando TODOS os clientes ativos (IDs 1, 2, 5, 9, 10, 11, 12, 13)
(23,5,10,91.35,12.00,103.35,'ENTREGUE','2026-01-12 10:20:00'),
(24,9,14,144.00,15.00,159.00,'ENTREGUE','2026-01-25 16:40:00'),
(25,10,15,62.70,10.00,72.70,'ENTREGUE','2026-01-29 19:10:00'),
(26,11,16,121.50,18.00,139.50,'ENTREGUE','2026-02-08 11:15:00'),
(27,12,18,101.70,15.00,116.70,'ENTREGUE','2026-02-19 14:30:00'),
(28,13,20,91.80,12.00,103.80,'ENTREGUE','2026-02-26 17:50:00'),
(29,5,11,182.25,12.00,194.25,'ENTREGUE','2026-03-07 09:45:00'),
(30,9,14,89.10,15.00,104.10,'ENTREGUE','2026-03-18 13:20:00'),
(31,10,15,216.00,10.00,226.00,'ENTREGUE','2026-03-27 20:05:00'),
(32,11,16,122.40,18.00,140.40,'ENTREGUE','2026-04-05 10:30:00'),
(33,12,18,132.75,15.00,147.75,'ENTREGUE','2026-04-16 15:10:00'),
(34,13,20,76.50,12.00,88.50,'ENTREGUE','2026-04-28 18:25:00'),
(35,5,10,148.50,12.00,160.50,'ENTREGUE','2026-05-14 11:40:00'),
(36,9,14,144.00,15.00,159.00,'ENTREGUE','2026-05-28 16:00:00'),
(37,10,15,182.25,10.00,192.25,'ENTREGUE','2026-06-09 12:15:00'),
(38,11,16,95.40,18.00,113.40,'ENTREGUE','2026-06-21 17:30:00'),
(39,12,18,153.00,15.00,168.00,'ENTREGUE','2026-07-14 14:20:00'),
(40,13,20,118.80,12.00,130.80,'ENTREGUE','2026-07-29 19:00:00'),
(41,5,11,216.00,12.00,228.00,'ENTREGUE','2026-08-11 10:50:00'),
(42,9,14,121.50,15.00,136.50,'ENTREGUE','2026-08-27 15:45:00'),
(43,10,15,178.20,10.00,188.20,'ENTREGUE','2026-09-06 11:30:00'),
(44,11,16,122.40,18.00,140.40,'ENTREGUE','2026-09-19 16:15:00'),
(45,12,18,144.00,15.00,159.00,'ENTREGUE','2026-10-08 13:10:00'),
(46,13,20,152.10,12.00,164.10,'ENTREGUE','2026-10-18 17:40:00'),
(47,5,10,121.50,12.00,133.50,'APROVADA','2026-10-24 09:30:00'),
(48,13,20,72.00,12.00,84.00,'EM_PROCESSAMENTO','2026-10-27 14:20:00');

INSERT INTO `itens_pedido` VALUES 
(1,1,1,2,72.90),
(2,2,2,1,58.90),
(3,3,1,2,72.90),
(4,4,2,1,58.90),
(5,5,3,1,72.00),
(6,6,1,1,30.60),
(7,6,2,1,60.75),
(8,6,6,1,29.70),
(9,7,3,2,72.00),
(10,7,2,1,60.75),
(11,7,4,1,16.50),
(12,8,2,1,60.75),
(13,9,3,1,72.00),
(14,9,4,2,16.50),
-- Itens das vendas históricas
(15,10,2,2,60.75),
(16,11,1,3,30.60),
(17,12,3,2,72.00),
(18,13,6,2,29.70),
(19,14,2,3,60.75),
(20,15,3,3,72.00),
(21,16,4,6,16.50),
(22,17,1,5,30.60),
(23,18,2,4,60.75),
(24,19,3,4,72.00),
(25,20,6,4,29.70),
(26,21,2,2,60.75),
(27,22,3,1,72.00),
-- Itens dos pedidos diversificados (Janeiro a Outubro de 2026)
(28,23,1,1,30.60),
(29,23,2,1,60.75),
(30,24,3,2,72.00),
(31,25,4,2,16.50),
(32,25,6,1,29.70),
(33,26,2,2,60.75),
(34,27,3,1,72.00),
(35,27,6,1,29.70),
(36,28,1,3,30.60),
(37,29,2,3,60.75),
(38,30,6,3,29.70),
(39,31,3,3,72.00),
(40,32,1,4,30.60),
(41,33,2,1,60.75),
(42,33,3,1,72.00),
(43,34,4,3,16.50),
(44,34,5,2,13.50),
(45,35,6,5,29.70),
(46,36,3,2,72.00),
(47,37,2,3,60.75),
(48,38,4,4,16.50),
(49,38,5,2,14.70),
(50,39,1,5,30.60),
(51,40,6,4,29.70),
(52,41,3,3,72.00),
(53,42,2,2,60.75),
(54,43,6,6,29.70),
(55,44,1,4,30.60),
(56,45,3,2,72.00),
(57,46,1,3,30.60),
(58,46,2,1,60.30),
(59,47,2,2,60.75),
(60,48,3,1,72.00);

-- Amostra inicial de Trocas diversificadas por cliente e data
INSERT INTO `trocas` VALUES 
(1,2,1,'ITEM','EM_TROCA','Produto com defeito','Capa rasgada na lateral',58.90,NULL,'2026-09-01 10:00:00','2026-09-01 10:00:00'),
(2,4,2,'ITEM','TROCA_AUTORIZADA','Item errado recebido','Recebi edição diferente',58.90,NULL,'2026-08-30 14:00:00','2026-09-02 09:00:00'),
(3,23,5,'ITEM','TROCADO','Produto com defeito','Páginas iniciais descolando',60.75,6,'2026-02-02 11:20:00','2026-02-05 16:00:00'),
(4,30,9,'ITEM','TROCA_AUTORIZADA','Arrependimento (até 7 dias)','Comprei o exemplar duplicado por engano',29.70,NULL,'2026-03-22 15:10:00','2026-03-24 10:30:00'),
(5,37,10,'ITEM','EM_TROCA','Produto com defeito','Amassado no transporte na sobrecapa',60.75,NULL,'2026-06-15 09:45:00','2026-06-15 09:45:00'),
(6,40,13,'ITEM','EM_TROCA','Item errado recebido','Solicitei versão capa dura',29.70,NULL,'2026-08-03 14:30:00','2026-08-03 14:30:00');

INSERT INTO `itens_troca` VALUES 
(1,1,2,2,1,58.90),
(2,2,4,2,1,58.90),
(3,3,29,2,1,60.75),
(4,4,38,6,1,29.70),
(5,5,47,2,1,60.75),
(6,6,51,6,1,29.70);

-- Amostra inicial de Notificações
INSERT INTO `notificacoes_cliente` VALUES 
(1,2,'Troca Autorizada','Sua solicitação de troca do pedido #4 foi autorizada. Por favor, envie o item de volta.',0,'2026-09-02 09:00:00');

-- ==============================================================
-- EXPANSÃO DO CATÁLOGO E MASSA DE DADOS PARA IA GENERATIVA (RNF0044)
-- ==============================================================

INSERT INTO `autores` VALUES
(6,'Frank Herbert'),
(7,'William Gibson'),
(8,'Aldous Huxley'),
(9,'Ray Bradbury'),
(10,'Martin Fowler'),
(11,'Andrew Hunt'),
(12,'Patrick Rothfuss'),
(13,'Neil Gaiman'),
(14,'Jane Austen'),
(15,'Arthur Conan Doyle'),
(16,'Gillian Flynn');

INSERT INTO `editoras` VALUES
(6,'Suma'),
(7,'Intrínseca'),
(8,'Novatec'),
(9,'Arqueiro');

INSERT INTO `livros` VALUES
(7,'Duna',1965,'Edição Especial','9788576573135',680,'No planeta desértico Arrakis, Paul Atreides enfrenta intrigas políticas, ecologia extrema e um destino messiânico pelo controle da especiaria melange.',23.00,16.00,0.85,3.80,'7891000000007',6,1,1,40,69.90,1,NULL,NULL,NULL,NULL),
(8,'Eu, Robô',1950,'1ª Edição','9788576572008',320,'Coletânea de contos interligados que apresenta as Três Leis da Robótica e explora os dilemas éticos entre humanos e inteligências artificiais.',21.00,14.00,0.42,1.80,'7891000000008',1,1,3,55,39.90,1,NULL,NULL,NULL,NULL),
(9,'Neuromancer',1984,'Edição Comemorativa','9788576573005',320,'Case, um cowboy do ciberespaço decadente, é contratado para o maior golpe de dados contra uma inteligência artificial poderosa no clássico fundador do cyberpunk.',21.00,14.00,0.40,1.70,'7891000000009',7,1,3,35,44.90,1,NULL,NULL,NULL,NULL),
(10,'O Fim da Eternidade',1955,'2ª Edição','9788576570487',256,'Andrew Harlan é um técnico capaz de viajar pelos séculos alterando a história humana, até questionar o preço de uma sociedade sem riscos nem surpresas.',21.00,14.00,0.35,1.50,'7891000000010',1,1,2,30,34.50,1,NULL,NULL,NULL,NULL),
(11,'Admirável Mundo Novo',1932,'Edição Capa Dura','9788525056009',312,'Em uma sociedade futurista moldada por engenharia genética, consumo e felicidade artificial, Bernard Marx e John descobrem o custo da perda da liberdade.',21.00,14.00,0.45,1.80,'7891000000011',8,5,2,45,32.90,1,NULL,NULL,NULL,NULL),
(12,'Fahrenheit 451',1953,'Nova Edição','9788525052247',216,'Guy Montag é um bombeiro cuja função é queimar livros proibidos, até despertar para o poder transformador da literatura e do pensamento crítico.',21.00,14.00,0.32,1.30,'7891000000012',9,5,2,50,29.90,1,NULL,NULL,NULL,NULL),
(13,'Arquitetura Limpa: O Guia do Artesão para Estrutura e Design de Software',2017,'1ª Edição','9788550804606',432,'Princípios universais de arquitetura de software, SOLID, separação de camadas e independência de frameworks para sistemas sustentáveis.',24.00,17.00,0.78,2.40,'7891000000013',3,3,3,60,78.00,1,NULL,NULL,NULL,NULL),
(14,'O Programador Pragmático: De Aprendiz a Mestre',2019,'2ª Edição','9788582605370',352,'Conselhos práticos, hábitos de engenharia e técnicas modernas para escrever software resiliente, testável e adaptável às mudanças.',24.00,17.00,0.70,2.10,'7891000000014',11,8,3,45,84.90,1,NULL,NULL,NULL,NULL),
(15,'Refatoração: Aperfeiçoando o Design de Códigos Existentes',2018,'2ª Edição','9788575227244',456,'Catálogo completo de técnicas de refatoração passo a passo para melhorar a legibilidade e manutenibilidade de código sem alterar seu comportamento.',24.00,17.00,0.82,2.50,'7891000000015',10,8,3,40,89.00,1,NULL,NULL,NULL,NULL),
(16,'O Nome do Vento',2007,'1ª Edição','9788599296493',656,'Kvothe narra sua própria lenda: de jovem órfão a músico prodígio e estudante de magia na Universidade em busca da verdade sobre o misterioso Chandriano.',23.00,16.00,0.88,3.60,'7891000000016',12,9,1,38,59.90,1,NULL,NULL,NULL,NULL),
(17,'O Hobbit',1937,'Edição Ilustrada','9788595084742',336,'Bilbo Bolseiro deixa o conforto do Condado para embarcar com treze anões e o mago Gandalf em uma aventura épica para recuperar o tesouro guardado pelo dragão Smaug.',23.00,16.00,0.55,2.20,'7891000000017',2,2,3,50,49.90,1,NULL,NULL,NULL,NULL),
(18,'Deuses Americanos',2001,'Edição Preferida do Autor','9788551000571',576,'Shadow Moon sai da prisão e se vê no centro de uma guerra oculta entre os deuses antigos da mitologia e os novos deuses da tecnologia e da mídia.',23.00,16.00,0.78,3.10,'7891000000018',13,7,1,32,64.90,1,NULL,NULL,NULL,NULL),
(19,'Orgulho e Preconceito',1813,'Edição Clássica','9788544001820',424,'Elizabeth Bennet e o reservado Sr. Darcy precisam superar julgamentos precipitados e convenções sociais na Inglaterra rural em um dos maiores clássicos românticos.',21.00,14.00,0.50,2.20,'7891000000019',14,4,2,60,34.90,1,NULL,NULL,NULL,NULL),
(20,'O Cão dos Baskervilles',1902,'Edição Comentada','9788535921236',240,'Sherlock Holmes e o Dr. Watson investigam uma antiga maldição familiar nos pântanos sombrios de Devonshire, onde uma criatura espectral ameaça o herdeiro dos Baskervilles.',21.00,14.00,0.34,1.50,'7891000000020',15,4,2,55,28.90,1,NULL,NULL,NULL,NULL),
(21,'Garota Exemplar',2012,'1ª Edição','9788580573466',448,'No dia do quinto aniversário de casamento, Amy desaparece misteriosamente e todas as pistas apontam para seu marido Nick em um thriller psicológico repleto de reviravoltas.',23.00,16.00,0.62,2.50,'7891000000021',16,7,3,42,46.90,1,NULL,NULL,NULL,NULL);

INSERT INTO `estoque` VALUES
(7,7,1,40,51.78,'2026-10-04 05:18:42'),
(8,8,1,55,33.25,'2026-10-04 05:18:42'),
(9,9,2,35,37.42,'2026-10-04 05:18:42'),
(10,10,1,30,31.36,'2026-10-04 05:18:42'),
(11,11,2,45,29.91,'2026-10-04 05:18:42'),
(12,12,1,50,27.18,'2026-10-04 05:18:42'),
(13,13,2,60,65.00,'2026-10-04 05:18:42'),
(14,14,1,45,70.75,'2026-10-04 05:18:42'),
(15,15,2,40,74.17,'2026-10-04 05:18:42'),
(16,16,1,38,44.37,'2026-10-04 05:18:42'),
(17,17,2,50,41.58,'2026-10-04 05:18:42'),
(18,18,1,32,48.07,'2026-10-04 05:18:42'),
(19,19,2,60,31.73,'2026-10-04 05:18:42'),
(20,20,1,55,26.27,'2026-10-04 05:18:42'),
(21,21,2,42,39.08,'2026-10-04 05:18:42');

INSERT INTO `livros_categorias` VALUES
(7,1),(7,2),
(8,1),
(9,1),(9,5),
(10,1),
(11,5),(11,1),
(12,5),
(13,3),
(14,3),
(15,3),
(16,2),
(17,2),
(18,2),(18,6),
(19,4),
(20,6),
(21,6),(21,4);

-- Dois clientes com perfis e históricos de compra bem distintos (Cenário 2 e Cenário 3)
INSERT INTO `clientes` VALUES
(14,'Lucas Mendes','Masculino','1994-04-12','66666666666','Celular','11','988881111','lucas.scifi@teste.com','a2ca37fe6fdc490b8f7ce841e1701a169d2b1697c6b5b5c63f94abb8f9b6d6dd',3,1,'2026-09-22 10:00:00'),
(15,'Mariana Costa','Feminino','1993-07-25','77777777777','Celular','11','977772222','mariana.fantasia@teste.com','a2ca37fe6fdc490b8f7ce841e1701a169d2b1697c6b5b5c63f94abb8f9b6d6dd',3,1,'2026-09-22 10:10:00');

INSERT INTO `enderecos` VALUES
(25,14,'Apartamento','Avenida','Faria Lima','1500','Apto 81','Itaim Bibi','01452000','São Paulo','SP','Brasil','Portaria comercial','Ambos','Apartamento SP',1),
(26,14,'Casa','Rua','Vergueiro','420','','Liberdade','01504000','São Paulo','SP','Brasil','','Entrega','Escritório',0),
(27,15,'Casa','Rua','dos Pinheiros','890','','Pinheiros','05422001','São Paulo','SP','Brasil','Casa com jardim','Ambos','Minha Casa',1),
(28,15,'Apartamento','Alameda','Santos','310','Apto 12','Jardins','01418000','São Paulo','SP','Brasil','','Cobrança','Trabalho',0);

INSERT INTO `cartoes_credito` VALUES
(17,14,1,'4444555566667777','LUCAS MENDES','11/30','321',1),
(18,14,2,'5111222233334444','LUCAS MENDES','09/29','654',0),
(19,15,1,'4111999988887777','MARIANA COSTA','12/31','147',1),
(20,15,2,'5222888877776666','MARIANA COSTA','08/30','258',0);

INSERT INTO `cupons` VALUES
(13,'TROCA-LUCAS40','TROCA','VALOR',40.00,'2026-12-31',0,14),
(14,'TROCA-MARIANA50','TROCA','VALOR',50.00,'2026-12-31',0,15);

-- Histórico de compras DISTINTO:
-- Lucas Mendes (ID 14): Ficção Científica, Tecnologia e Distopia (Fundação, Clean Code, 1984, A Revolução dos Bichos)
-- Mariana Costa (ID 15): Fantasia, Romance e Suspense (O Senhor dos Anéis, O Assassinato no Expresso do Oriente, Orgulho e Preconceito)
INSERT INTO `pedidos` VALUES
(49,14,25,102.60,10.00,112.60,'ENTREGUE','2026-04-10 14:20:00'),
(50,14,25,30.90,10.00,40.90,'ENTREGUE','2026-06-18 19:05:00'),
(51,14,25,39.90,10.00,49.90,'ENTREGUE','2026-08-22 11:30:00'),
(52,15,27,90.45,10.00,100.45,'ENTREGUE','2026-04-15 16:10:00'),
(53,15,27,34.90,10.00,44.90,'ENTREGUE','2026-07-09 13:45:00'),
(54,15,27,49.90,10.00,59.90,'ENTREGUE','2026-09-12 18:20:00'),
(55,15,27,59.90,10.00,69.90,'EM_PROCESSAMENTO','2026-10-28 09:15:00');

INSERT INTO `itens_pedido` VALUES
(61,49,1,1,30.60),
(62,49,3,1,72.00),
(63,50,4,1,16.50),
(64,50,5,1,14.40),
(65,51,8,1,39.90),
(66,52,2,1,60.75),
(67,52,6,1,29.70),
(68,53,19,1,34.90),
(69,54,17,1,49.90),
(70,55,16,1,59.90);

-- Preferências explícitas iniciais dos clientes (Abordagem Híbrida - Critério 3e)
INSERT INTO `preferencias_cliente` (`cliente_id`, `autores_favoritos`, `temas_interesse`, `estilo_leitura`) VALUES
(1,'J.R.R. Tolkien, Robert C. Martin','Arquitetura de software, mundos fantásticos, clássicos políticos','Equilibrado entre técnico e ficção'),
(2,'Isaac Asimov, Robert C. Martin','Ficção espacial, engenharia de software, mistérios','Analítico e detalhado'),
(5,'J.R.R. Tolkien, Agatha Christie','Aventuras épicas, investigação criminal','Envolvente e ágil'),
(9,'Robert C. Martin, Agatha Christie','Boas práticas de código, suspense clássico','Objetivo e prático'),
(10,'George Orwell, Agatha Christie','Distopias políticas, romances policiais','Reflexivo e intrigante'),
(11,'Isaac Asimov, George Orwell','Viagens no tempo, sociedades futuristas','Profundo e filosófico'),
(12,'Isaac Asimov, Robert C. Martin','Sistemas complexos, ficção científica clássica','Técnico e imaginativo'),
(13,'Isaac Asimov, George Orwell','Clássicos de ficção científica e sátira política','Direto e instigante'),
(14,'Isaac Asimov, Robert C. Martin, George Orwell','Inteligência artificial, engenharia de software, cyberpunk e sociedades distópicas','Técnico, reflexivo e futurista'),
(15,'J.R.R. Tolkien, Agatha Christie, Jane Austen','Mundos mágicos, romances de época, enigmas e thrillers psicológicos','Envolvente, épico e investigativo');

INSERT INTO `preferencias_cliente_categorias` (`cliente_id`, `categoria_id`) VALUES
(1,2),(1,3),(1,5),
(2,1),(2,3),(2,6),
(5,2),(5,6),
(9,3),(9,6),
(10,5),(10,6),
(11,1),(11,5),
(12,1),(12,3),
(13,1),(13,5),
(14,1),(14,3),(14,5),
(15,2),(15,4),(15,6);

-- Conversas, Mensagens e Feedbacks Históricos (Massa de dados para Fine-Tuning QLoRA - Item 5 / RNF0044)
INSERT INTO `chat_conversas` (`id`, `cliente_id`, `titulo`, `data_criacao`, `data_atualizacao`) VALUES
(1,14,'Recomendações Sci-Fi e Engenharia','2026-09-25 10:00:00','2026-09-25 10:20:00'),
(2,15,'Recomendações Fantasia e Mistério','2026-09-25 11:00:00','2026-09-25 11:25:00'),
(3,1,'Busca de livros e dúvidas','2026-09-26 14:00:00','2026-09-26 14:20:00'),
(4,2,'Trilha de leitura e programação','2026-09-27 16:00:00','2026-09-27 16:20:00'),
(5,10,'Distopias e suspense clássico','2026-09-28 09:30:00','2026-09-28 09:50:00'),
(6,11,'Clássicos de ficção científica','2026-09-29 18:00:00','2026-09-29 18:15:00');

INSERT INTO `chat_mensagens` (`id`, `conversa_id`, `remetente`, `conteudo`, `livros_recomendados_ids`, `modelo_versao`, `data_envio`) VALUES
(1,1,'USER','Quais livros você recomenda para mim com base no que eu já comprei?','','', '2026-09-25 10:01:00'),
(2,1,'ASSISTANT','Olá, Lucas! Vi que você já adquiriu Fundação, Eu, Robô, Clean Code e 1984. Como você aprecia Ficção Científica, Distopia e Tecnologia, recomendo três obras que ainda não estão na sua estante: Duna (Frank Herbert, R$ 69,90) pela profundidade política e ecológica em escala galáctica; Neuromancer (William Gibson, R$ 44,90), o clássico cyberpunk sobre IA e ciberespaço; e Arquitetura Limpa (Robert C. Martin, R$ 78,00), sequência natural para quem gostou de Clean Code.','7,9,13','livraria-raizes:v1','2026-09-25 10:01:05'),
(3,1,'USER','Me indique um livro leve de romance para variar.','','','2026-09-25 10:05:00'),
(4,1,'ASSISTANT','Se você busca algo técnico de software, recomendo Refatoração de Martin Fowler por R$ 89,00.','15','livraria-raizes:v1','2026-09-25 10:05:05'),
(5,1,'USER','Quais livros de distopia vocês têm abaixo de R$ 35?','','','2026-09-25 10:10:00'),
(6,1,'ASSISTANT','Na categoria Distopia com preço abaixo de R$ 35,00 temos disponíveis: Admirável Mundo Novo (Aldous Huxley, R$ 32,90), Fahrenheit 451 (Ray Bradbury, R$ 29,90), 1984 (George Orwell, R$ 16,50) e A Revolução dos Bichos (George Orwell, R$ 14,40). Como você já possui os dois livros de Orwell, Admirável Mundo Novo e Fahrenheit 451 são ótimas escolhas inéditas!','11,12','livraria-raizes:v1','2026-09-25 10:10:05'),
(7,1,'USER','Sugira uma trilha de leitura complementar para quem gostou de Fundação e Eu, Robô.','','','2026-09-25 10:15:00'),
(8,1,'ASSISTANT','Excelente pedido! Para expandir o universo de Isaac Asimov e temas de IA e futuro da humanidade, sugiro esta trilha em 3 passos: 1) Comece por O Fim da Eternidade (R$ 34,50) para explorar paradoxos temporais do próprio Asimov; 2) Avance para Neuromancer (R$ 44,90) para ver a evolução da IA sob a ótica cyberpunk; 3) Feche com Duna (R$ 69,90), explorando como civilizações galácticas lidam com a proibição de máquinas pensantes. Vale também acompanhar discussões sobre ética em IA e engenharia de sistemas.','10,9,7','livraria-raizes:v1','2026-09-25 10:15:05'),
(9,2,'USER','O que você me recomenda ler agora com base nas minhas compras?','','','2026-09-25 11:01:00'),
(10,2,'ASSISTANT','Olá, Mariana! Pelo seu histórico com O Senhor dos Anéis, O Hobbit, Orgulho e Preconceito e O Assassinato no Expresso do Oriente, seu perfil combina perfeitamente com Fantasia épica, Romance e Suspense investigativo. Recomendo: O Nome do Vento (Patrick Rothfuss, R$ 59,90) pela narrativa mágica envolvente; Garota Exemplar (Gillian Flynn, R$ 46,90) para um thriller cheio de reviravoltas; e O Cão dos Baskervilles (Arthur Conan Doyle, R$ 28,90), clássico imperdível de mistério com Sherlock Holmes.','16,21,20','livraria-raizes:v1','2026-09-25 11:01:05'),
(11,2,'USER','Me fale um pouco sobre o livro Deuses Americanos. Quantas páginas ele tem?','','','2026-09-25 11:08:00'),
(12,2,'ASSISTANT','Deuses Americanos, escrito por Neil Gaiman e publicado pela editora Intrínseca (2001), possui 576 páginas e custa R$ 64,90. A história acompanha Shadow Moon, que ao sair da prisão descobre uma guerra oculta entre deuses antigos da mitologia e novos deuses ligados à tecnologia e à mídia. Ele combina Fantasia e Suspense e Mistério — excelente para o seu perfil!','18','livraria-raizes:v1','2026-09-25 11:08:05'),
(13,2,'USER','Quero um suspense bem intenso com reviravoltas psicológicas.','','','2026-09-25 11:12:00'),
(14,2,'ASSISTANT','Sugiro Clean Code de Robert C. Martin, que fala sobre boas práticas de programação.','3','livraria-raizes:v1','2026-09-25 11:12:05'),
(15,2,'USER','Quais conteúdos complementares combinam com O Senhor dos Anéis e O Hobbit?','','','2026-09-25 11:18:00'),
(16,2,'ASSISTANT','Para quem ama a construção de mundos de Tolkien, sugiro explorar: 1) O Nome do Vento (R$ 59,90) pelo sistema de magia detalhado e jornada de formação; 2) Deuses Americanos (R$ 64,90) para mergulhar em mitologia comparada contemporânea; e conteúdos complementares como mapas da Terra-média, podcasts sobre mitologia nórdica e estudos sobre a jornada do herói na literatura fantástica.','16,18','livraria-raizes:v1','2026-09-25 11:18:05'),
(17,3,'USER','Qual a diferença entre Clean Code e Arquitetura Limpa?','','','2026-09-26 14:02:00'),
(18,3,'ASSISTANT','Ambos são de Robert C. Martin (Uncle Bob) e se complementam: Clean Code (425 páginas, R$ 72,00) foca no nível tático do código — nomes claros, funções pequenas, testes e legibilidade; já Arquitetura Limpa (432 páginas, R$ 78,00) foca no nível estrutural — princípios SOLID, limites entre componentes e independência de frameworks e banco de dados.','3,13','livraria-raizes:v1','2026-09-26 14:02:05'),
(19,3,'USER','Busque livros de tecnologia e programação disponíveis no catálogo.','','','2026-09-26 14:10:00'),
(20,3,'ASSISTANT','Temos 4 títulos de Tecnologia e Programação em estoque: Clean Code (R$ 72,00), Arquitetura Limpa (R$ 78,00), O Programador Pragmático (R$ 84,90) e Refatoração (R$ 89,00). Posso detalhar qualquer um deles ou ajudar a escolher conforme seu nível atual!','3,13,14,15','livraria-raizes:v1','2026-09-26 14:10:05'),
(21,4,'USER','Quero melhorar a qualidade de um sistema legado. Qual livro ajuda mais?','','','2026-09-27 16:05:00'),
(22,4,'ASSISTANT','Para trabalhar com sistemas legados, a melhor escolha do catálogo é Refatoração (Martin Fowler, R$ 89,00, 456 páginas), pois traz um catálogo passo a passo de transformações seguras de código. Como complemento prático de dia a dia, O Programador Pragmático (Andrew Hunt, R$ 84,90) também agrega muito.','15,14','livraria-raizes:v1','2026-09-27 16:05:05'),
(23,4,'USER','Me recomende um livro de mistério clássico curto para o fim de semana.','','','2026-09-27 16:12:00'),
(24,4,'ASSISTANT','Para um fim de semana envolvente e rápido, recomendo O Cão dos Baskervilles (Arthur Conan Doyle, 240 páginas, R$ 28,90) — uma investigação clássica de Sherlock Holmes — ou O Assassinato no Expresso do Oriente (Agatha Christie, 288 páginas, R$ 29,70).','20,6','livraria-raizes:v1','2026-09-27 16:12:05'),
(25,5,'USER','Gostei muito de 1984. Qual distopia parecida você indica?','','','2026-09-28 09:32:00'),
(26,5,'ASSISTANT','Se você gostou de 1984, duas distopias essenciais do nosso catálogo são Admirável Mundo Novo (Aldous Huxley, R$ 32,90), que mostra o controle social pelo prazer e condicionamento em vez do medo, e Fahrenheit 451 (Ray Bradbury, R$ 29,90), centrado na censura e destruição de livros.','11,12','livraria-raizes:v1','2026-09-28 09:32:05'),
(27,5,'USER','Quanto custa e qual a sinopse de Orgulho e Preconceito?','','','2026-09-28 09:40:00'),
(28,5,'ASSISTANT','Orgulho e Preconceito, de Jane Austen (Companhia das Letras, 424 páginas), está disponível por R$ 34,90. A obra acompanha Elizabeth Bennet e o reservado Sr. Darcy superando julgamentos precipitados e convenções sociais na Inglaterra rural do século XIX.','19','livraria-raizes:v1','2026-09-28 09:40:05'),
(29,6,'USER','Quero recomendações de Isaac Asimov além de Fundação.','','','2026-09-29 18:02:00'),
(30,6,'ASSISTANT','Além de Fundação, temos dois excelentes títulos de Isaac Asimov disponíveis: Eu, Robô (R$ 39,90, 320 páginas), com as famosas Três Leis da Robótica, e O Fim da Eternidade (R$ 34,50, 256 páginas), uma fascinante narrativa sobre viagens no tempo e engenharia histórica.','8,10','livraria-raizes:v1','2026-09-29 18:02:05'),
(31,6,'USER','Me indique livros baratos de ficção científica.','','','2026-09-29 18:10:00'),
(32,6,'ASSISTANT','Recomendo Duna por R$ 69,90 e O Programador Pragmático por R$ 84,90.','7,14','livraria-raizes:v1','2026-09-29 18:10:05');

INSERT INTO `chat_feedback` (`id`, `mensagem_id`, `cliente_id`, `avaliacao`, `comentario`, `incorporado_treino`, `data_avaliacao`) VALUES
(1,2,14,'UTIL','Recomendações certeiras para meu perfil de Sci-Fi e programação!',1,'2026-09-25 10:02:00'),
(2,4,14,'NAO_UTIL','Pedi romance leve e sugeriu livro de programação.',1,'2026-09-25 10:06:00'),
(3,6,14,'UTIL','Filtro de preço e categoria muito preciso, ainda lembrou o que eu já comprei.',1,'2026-09-25 10:11:00'),
(4,8,14,'UTIL','Ótima trilha de leitura complementar!',1,'2026-09-25 10:16:00'),
(5,10,15,'UTIL','Adorei as sugestões de fantasia e suspense, bem diferentes e alinhadas ao meu gosto.',1,'2026-09-25 11:02:00'),
(6,12,15,'UTIL','Respondeu exatamente o número de páginas, preço e sinopse.',1,'2026-09-25 11:09:00'),
(7,14,15,'NAO_UTIL','Resposta fora do tema: pedi thriller psicológico e indicou Clean Code.',1,'2026-09-25 11:13:00'),
(8,16,15,'UTIL','Gostei das sugestões de conteúdos complementares sobre mitologia.',1,'2026-09-25 11:19:00'),
(9,18,1,'UTIL','Explicação clara da diferença entre os dois livros.',1,'2026-09-26 14:03:00'),
(10,20,1,'UTIL','Listou todos os livros de tecnologia em estoque corretamente.',1,'2026-09-26 14:11:00'),
(11,22,2,'UTIL','Indicação excelente para manutenção de legado.',1,'2026-09-27 16:06:00'),
(12,24,2,'UTIL','Ótimas opções curtas de mistério clássico.',1,'2026-09-27 16:13:00'),
(13,26,10,'UTIL','Comparação muito boa com 1984.',1,'2026-09-28 09:33:00'),
(14,28,10,'UTIL','Sinopse e preço corretos.',0,'2026-09-28 09:41:00'),
(15,30,11,'UTIL','Excelentes opções de Asimov que eu ainda não li.',0,'2026-09-29 18:03:00'),
(16,32,11,'NAO_UTIL','Pedi livros baratos de ficção científica e sugeriu livros caros e fora da categoria.',0,'2026-09-29 18:11:00');

-- Registro inicial de versão do modelo ajustado (QLoRA)
INSERT INTO `ia_versoes_modelo` (`id`, `versao`, `modelo_base`, `nome_modelo_ollama`, `total_exemplos_treino`, `qtd_vendas_usadas`, `qtd_feedbacks_usados`, `loss_inicial`, `loss_final`, `observacoes`, `ativo`, `data_treinamento`) VALUES
(1,'v1.0-qlora','Qwen2.5-1.5B-Instruct (QLoRA 4-bit)','livraria-raizes',120,54,13,2.3450,0.6120,'Primeiro ciclo de ajuste fino supervisionado (QLoRA r=16, alpha=32, 3 épocas no Google Colab T4) com histórico de vendas, catálogo completo de 21 livros e 13 feedbacks históricos.',1,'2026-10-01 12:00:00');

/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;
