-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Tempo de geração: 24/10/2025 às 01:11
-- Versão do servidor: 10.4.32-MariaDB
-- Versão do PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Banco de dados: `db_inventario`
--

-- --------------------------------------------------------

--
-- Estrutura para tabela `categorias`
--

CREATE TABLE `categorias` (
  `id` int(11) NOT NULL,
  `nome` varchar(100) NOT NULL,
  `descricao` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Classificação dos itens do inventário';

--
-- Despejando dados para a tabela `categorias`
--

INSERT INTO `categorias` (`id`, `nome`, `descricao`) VALUES
(1, 'Informática', 'Computadores, notebooks, impressoras'),
(2, 'Móveis', 'Cadeiras, mesas, armários'),
(3, 'Eletrônicos', 'Telefones, tablets, equipamentos');

-- --------------------------------------------------------

--
-- Estrutura para tabela `itens`
--

CREATE TABLE `itens` (
  `id` int(11) NOT NULL,
  `nome` varchar(100) NOT NULL,
  `descricao` text DEFAULT NULL,
  `numero_patrimonio` varchar(50) NOT NULL,
  `id_categoria` int(11) NOT NULL,
  `id_localizacao` int(11) DEFAULT NULL COMMENT 'Localização atual do item',
  `status` enum('Disponível','Em Uso','Manutenção','Descartado') DEFAULT 'Disponível',
  `data_aquisicao` date DEFAULT NULL,
  `observacoes` text DEFAULT NULL,
  `data_cadastro` datetime DEFAULT current_timestamp(),
  `id_usuario_cadastro` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Itens de patrimônio/inventário';

--
-- Despejando dados para a tabela `itens`
--

INSERT INTO `itens` (`id`, `nome`, `descricao`, `numero_patrimonio`, `id_categoria`, `id_localizacao`, `status`, `data_aquisicao`, `observacoes`, `data_cadastro`, `id_usuario_cadastro`) VALUES
(1, 'Notebook Dell Latitude', 'i5, 8GB RAM, SSD 256GB', 'PAT001', 1, 2, 'Em Uso', '2024-01-15', NULL, '2025-10-22 23:10:02', 1),
(2, 'Impressora HP LaserJet', 'Laser Jet Pro MFP', 'PAT002', 1, 1, 'Disponível', '2024-02-20', NULL, '2025-10-22 23:10:02', 1),
(3, 'Cadeira Executiva', 'Cadeira giratória ergonômica', 'PAT003', 2, NULL, 'Em Uso', '2024-01-10', NULL, '2025-10-22 23:10:02', 1);

-- --------------------------------------------------------

--
-- Estrutura para tabela `localizacoes`
--

CREATE TABLE `localizacoes` (
  `id` int(11) NOT NULL,
  `nome` varchar(100) NOT NULL,
  `descricao` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Locais físicos de armazenamento e uso';

--
-- Despejando dados para a tabela `localizacoes`
--

INSERT INTO `localizacoes` (`id`, `nome`, `descricao`) VALUES
(1, 'Almoxarifado Central', 'Estoque principal'),
(2, 'Sala 101 - Administração', 'Setor administrativo'),
(3, 'Sala 102 - Recepção', 'Área de recepção');

-- --------------------------------------------------------

--
-- Estrutura para tabela `movimentacoes`
--

CREATE TABLE `movimentacoes` (
  `id` int(11) NOT NULL,
  `id_item` int(11) NOT NULL,
  `id_usuario` int(11) NOT NULL,
  `tipo_movimentacao` enum('Entrada','Saída','Transferência') NOT NULL,
  `id_local_origem` int(11) DEFAULT NULL,
  `id_local_destino` int(11) DEFAULT NULL,
  `data_movimentacao` datetime DEFAULT current_timestamp(),
  `observacoes` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Registro de todas as movimentações dos itens';

--
-- Despejando dados para a tabela `movimentacoes`
--

INSERT INTO `movimentacoes` (`id`, `id_item`, `id_usuario`, `tipo_movimentacao`, `id_local_origem`, `id_local_destino`, `data_movimentacao`, `observacoes`) VALUES
(1, 1, 1, 'Entrada', NULL, 1, '2025-10-22 23:10:02', 'Aquisição inicial - NF 001'),
(2, 2, 1, 'Entrada', NULL, 1, '2025-10-22 23:10:02', 'Compra nova - NF 002'),
(3, 3, 1, 'Entrada', NULL, 1, '2025-10-22 23:10:02', 'Mobiliário - NF 003'),
(4, 1, 1, 'Transferência', 1, 2, '2025-10-22 23:10:02', 'Alocação para administração'),
(5, 3, 1, 'Saída', 3, NULL, '2025-10-22 23:10:02', 'Item entregue para uso do setor de Recepção');

--
-- Acionadores `movimentacoes`
--
DELIMITER $$
CREATE TRIGGER `after_movimentacao_insert_location_update` AFTER INSERT ON `movimentacoes` FOR EACH ROW BEGIN
  -- Para Entrada ou Transferência: atualiza localização para o destino
  IF NEW.tipo_movimentacao IN ('Entrada', 'Transferência') THEN
    UPDATE itens SET id_localizacao = NEW.id_local_destino WHERE id = NEW.id_item;
  -- Para Saída: remove localização (item sai do controle)
  ELSEIF NEW.tipo_movimentacao = 'Saída' THEN
    UPDATE itens SET id_localizacao = NULL WHERE id = NEW.id_item;
  END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `before_movimentacao_insert_validation` BEFORE INSERT ON `movimentacoes` FOR EACH ROW BEGIN
    -- Para Entrada: deve ter destino, não pode ter origem
    IF NEW.tipo_movimentacao = 'Entrada' AND (NEW.id_local_destino IS NULL OR NEW.id_local_origem IS NOT NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ENTRADA exige Destino e não pode ter Origem.';
    -- Para Saída: deve ter origem, não pode ter destino
    ELSEIF NEW.tipo_movimentacao = 'Saída' AND (NEW.id_local_origem IS NULL OR NEW.id_local_destino IS NOT NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SAÍDA exige Origem e não pode ter Destino.';
    -- Para Transferência: deve ter origem e destino
    ELSEIF NEW.tipo_movimentacao = 'Transferência' AND (NEW.id_local_origem IS NULL OR NEW.id_local_destino IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TRANSFERÊNCIA exige Origem e Destino.';
    -- Para Transferência: origem e destino não podem ser iguais
    ELSEIF NEW.tipo_movimentacao = 'Transferência' AND NEW.id_local_origem = NEW.id_local_destino THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TRANSFERÊNCIA não pode ter Origem e Destino iguais.';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estrutura para tabela `usuarios`
--

CREATE TABLE `usuarios` (
  `id` int(11) NOT NULL,
  `siape` varchar(20) NOT NULL,
  `nome` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `senha` varchar(255) NOT NULL,
  `tipo` enum('admin','usuario') DEFAULT 'usuario',
  `ativo` tinyint(1) DEFAULT 1,
  `data_cadastro` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Usuários do sistema com tipo de acesso simples';

--
-- Despejando dados para a tabela `usuarios`
--

INSERT INTO `usuarios` (`id`, `siape`, `nome`, `email`, `senha`, `tipo`, `ativo`, `data_cadastro`) VALUES
(1, '123456789', 'Administrador', 'admin@empresa.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin', 1, '2025-10-22 23:10:02');

-- --------------------------------------------------------

--
-- Estrutura stand-in para view `vw_dashboard`
-- (Veja abaixo para a visão atual)
--
CREATE TABLE `vw_dashboard` (
`total_itens` bigint(21)
,`itens_disponiveis` bigint(21)
,`itens_em_uso` bigint(21)
,`movimentacoes_hoje` bigint(21)
);

-- --------------------------------------------------------

--
-- Estrutura stand-in para view `vw_historico_movimentacoes`
-- (Veja abaixo para a visão atual)
--
CREATE TABLE `vw_historico_movimentacoes` (
`id` int(11)
,`item` varchar(100)
,`numero_patrimonio` varchar(50)
,`usuario` varchar(100)
,`tipo` enum('Entrada','Saída','Transferência')
,`origem` varchar(100)
,`destino` varchar(100)
,`data_movimentacao` datetime
,`observacoes` text
);

-- --------------------------------------------------------

--
-- Estrutura stand-in para view `vw_inventario_atual`
-- (Veja abaixo para a visão atual)
--
CREATE TABLE `vw_inventario_atual` (
`id` int(11)
,`nome` varchar(100)
,`numero_patrimonio` varchar(50)
,`categoria` varchar(100)
,`localizacao` varchar(100)
,`status` enum('Disponível','Em Uso','Manutenção','Descartado')
,`data_aquisicao` date
,`qr_code_item_url` varchar(49)
,`qr_code_local_url` varchar(56)
);

-- --------------------------------------------------------

--
-- Estrutura stand-in para view `vw_itens_por_localizacao`
-- (Veja abaixo para a visão atual)
--
CREATE TABLE `vw_itens_por_localizacao` (
`localizacao_id` int(11)
,`localizacao` varchar(100)
,`total_itens` bigint(21)
,`lista_itens` mediumtext
);

-- --------------------------------------------------------

--
-- Estrutura para view `vw_dashboard`
--
DROP TABLE IF EXISTS `vw_dashboard`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_dashboard`  AS SELECT (select count(0) from `itens` where `itens`.`status` <> 'Descartado') AS `total_itens`, (select count(0) from `itens` where `itens`.`status` = 'Disponível') AS `itens_disponiveis`, (select count(0) from `itens` where `itens`.`status` = 'Em Uso') AS `itens_em_uso`, (select count(0) from `movimentacoes` where cast(`movimentacoes`.`data_movimentacao` as date) = curdate()) AS `movimentacoes_hoje` ;

-- --------------------------------------------------------

--
-- Estrutura para view `vw_historico_movimentacoes`
--
DROP TABLE IF EXISTS `vw_historico_movimentacoes`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_historico_movimentacoes`  AS SELECT `m`.`id` AS `id`, `i`.`nome` AS `item`, `i`.`numero_patrimonio` AS `numero_patrimonio`, `u`.`nome` AS `usuario`, `m`.`tipo_movimentacao` AS `tipo`, `lo`.`nome` AS `origem`, `ld`.`nome` AS `destino`, `m`.`data_movimentacao` AS `data_movimentacao`, `m`.`observacoes` AS `observacoes` FROM ((((`movimentacoes` `m` join `itens` `i` on(`m`.`id_item` = `i`.`id`)) join `usuarios` `u` on(`m`.`id_usuario` = `u`.`id`)) left join `localizacoes` `lo` on(`m`.`id_local_origem` = `lo`.`id`)) left join `localizacoes` `ld` on(`m`.`id_local_destino` = `ld`.`id`)) ORDER BY `m`.`data_movimentacao` DESC ;

-- --------------------------------------------------------

--
-- Estrutura para view `vw_inventario_atual`
--
DROP TABLE IF EXISTS `vw_inventario_atual`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_inventario_atual`  AS SELECT `i`.`id` AS `id`, `i`.`nome` AS `nome`, `i`.`numero_patrimonio` AS `numero_patrimonio`, `c`.`nome` AS `categoria`, `l`.`nome` AS `localizacao`, `i`.`status` AS `status`, `i`.`data_aquisicao` AS `data_aquisicao`, concat('https://seusistema.com/qr/item.php?id=',`i`.`id`) AS `qr_code_item_url`, concat('https://seusistema.com/qr/local.php?local_id=',`i`.`id_localizacao`) AS `qr_code_local_url` FROM ((`itens` `i` left join `categorias` `c` on(`i`.`id_categoria` = `c`.`id`)) left join `localizacoes` `l` on(`i`.`id_localizacao` = `l`.`id`)) WHERE `i`.`status` <> 'Descartado' ;

-- --------------------------------------------------------

--
-- Estrutura para view `vw_itens_por_localizacao`
--
DROP TABLE IF EXISTS `vw_itens_por_localizacao`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_itens_por_localizacao`  AS SELECT `l`.`id` AS `localizacao_id`, `l`.`nome` AS `localizacao`, count(`i`.`id`) AS `total_itens`, group_concat(concat(`i`.`nome`,' (',`i`.`numero_patrimonio`,')') separator '; ') AS `lista_itens` FROM (`localizacoes` `l` left join `itens` `i` on(`l`.`id` = `i`.`id_localizacao` and `i`.`status` <> 'Descartado')) GROUP BY `l`.`id`, `l`.`nome` ORDER BY `l`.`nome` ASC ;

--
-- Índices para tabelas despejadas
--

--
-- Índices de tabela `categorias`
--
ALTER TABLE `categorias`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `nome` (`nome`);

--
-- Índices de tabela `itens`
--
ALTER TABLE `itens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `numero_patrimonio` (`numero_patrimonio`),
  ADD KEY `id_categoria` (`id_categoria`),
  ADD KEY `id_usuario_cadastro` (`id_usuario_cadastro`),
  ADD KEY `idx_itens_status` (`status`),
  ADD KEY `idx_itens_id_localizacao` (`id_localizacao`),
  ADD KEY `idx_itens_patrimonio` (`numero_patrimonio`);

--
-- Índices de tabela `localizacoes`
--
ALTER TABLE `localizacoes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `nome` (`nome`);

--
-- Índices de tabela `movimentacoes`
--
ALTER TABLE `movimentacoes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `id_usuario` (`id_usuario`),
  ADD KEY `id_local_origem` (`id_local_origem`),
  ADD KEY `id_local_destino` (`id_local_destino`),
  ADD KEY `idx_movimentacoes_data` (`data_movimentacao`),
  ADD KEY `idx_movimentacoes_id_item` (`id_item`);

--
-- Índices de tabela `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `siape` (`siape`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT para tabelas despejadas
--

--
-- AUTO_INCREMENT de tabela `categorias`
--
ALTER TABLE `categorias`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de tabela `itens`
--
ALTER TABLE `itens`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de tabela `localizacoes`
--
ALTER TABLE `localizacoes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de tabela `movimentacoes`
--
ALTER TABLE `movimentacoes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Restrições para tabelas despejadas
--

--
-- Restrições para tabelas `itens`
--
ALTER TABLE `itens`
  ADD CONSTRAINT `itens_ibfk_1` FOREIGN KEY (`id_categoria`) REFERENCES `categorias` (`id`),
  ADD CONSTRAINT `itens_ibfk_2` FOREIGN KEY (`id_localizacao`) REFERENCES `localizacoes` (`id`),
  ADD CONSTRAINT `itens_ibfk_3` FOREIGN KEY (`id_usuario_cadastro`) REFERENCES `usuarios` (`id`);

--
-- Restrições para tabelas `movimentacoes`
--
ALTER TABLE `movimentacoes`
  ADD CONSTRAINT `movimentacoes_ibfk_1` FOREIGN KEY (`id_item`) REFERENCES `itens` (`id`),
  ADD CONSTRAINT `movimentacoes_ibfk_2` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id`),
  ADD CONSTRAINT `movimentacoes_ibfk_3` FOREIGN KEY (`id_local_origem`) REFERENCES `localizacoes` (`id`),
  ADD CONSTRAINT `movimentacoes_ibfk_4` FOREIGN KEY (`id_local_destino`) REFERENCES `localizacoes` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
