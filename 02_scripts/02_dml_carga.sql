USE projeto_bd_eventos;

INSERT INTO organizadores(nome) VALUES
('João Pedro'),
('Maria Alice'),
('Carlos Henrique');

INSERT INTO locais(endereco, limite_publico) VALUES
('Rua das Flores, 100 - São Paulo', 500),
('Avenida Brasil, 250 - Suzano', 1000),
('Rua Central, 50 - Mogi das Cruzes', 300);

INSERT INTO eventos(titulo, descricao, categoria, data_inicio, data_termino, status, fk_id_organizador, fk_id_local) VALUES
('Show de Rock', 'Apresentação de bandas de rock', 'Show', '2027-01-10 19:00:00', '2027-01-10 23:00:00', 'Agendado', 1, 1),
('Workshop de Python', 'Introdução à programação python', 'Workshop', '2027-02-05 09:00:00', '2027-02-05 17:00:00', 'Agendado', 2, 2),
('Palestra de Tecnologia', 'Novidades do mundo da tecnologia', 'Palestra', '2027-02-15 14:00:00', '2027-02-15 17:00:00', 'Agendado', 1, 3),
('Campeonato de Futebol', 'Torneio esportivo regional', 'Esporte', '2027-03-01 08:00:00', '2027-03-01 18:00:00', 'Agendado', 3, 2),
('Feira de Ciências', 'Exposição de projetos científicos', 'Workshop', '2027-03-20 10:00:00', '2027-03-20 16:00:00', 'Agendado', 2, 1),
('Festival de Música', 'Festival com artistas convidados', 'Show', '2027-04-10 16:00:00', '2027-04-10 23:00:00', 'Agendado', 3, 1),
('Palestra de Educação', 'Discussão sobre métodos de ensino', 'Palestra', '2027-04-20 13:00:00', '2027-04-20 16:00:00', 'Agendado', 1, 3),
('Corrida Beneficente', 'Evento esportivo para arrecadação de fundos', 'Esporte', '2027-05-05 07:00:00', '2027-05-05 12:00:00', 'Agendado', 2, 2),
('Workshop de Banco de Dados', 'Introdução ao MySQL', 'Workshop', '2027-05-15 09:00:00', '2027-05-15 17:00:00', 'Agendado', 3, 3),
('Show de Música Eletrônica', 'Apresentação de DJs famosos', 'Show', '2027-06-01 20:00:00', '2027-06-02 02:00:00', 'Agendado', 1, 1),
('Feira de Tecnologia', 'Exposição de novidades tecnológicas', 'Workshop', '2027-11-10 09:00:00', '2027-11-10 17:00:00', 'Agendado', 1, 2),
('Campeonato de Basquete', 'Competição entre equipes locais', 'Esporte', '2027-12-05 08:00:00', '2027-12-05 18:00:00', 'Agendado', 2, 3);

INSERT INTO participantes(cpf, email) VALUES
('42376596342', 'pedro123@gmail.com'),
('58317492610', 'ana@gmail.com'),
('71629483520', 'joao@gmail.com'),
('29468175340', 'maria@gmail.com'),
('83519264710', 'carlos@gmail.com'),
('46182739520', 'lucas@gmail.com'),
('92731568410', 'julia@gmail.com'),
('35864192720', 'bruno@gmail.com'),
('64295817310', 'camila@gmail.com'),
('17943682540', 'rafael@gmail.com'),
('58317492665', 'gabriel@gmail.com'),
('71629483592', 'souza@gmail.com');

INSERT INTO lotes(tipo_lote, preco_unitario, quantidade_total, qtd_disponivel, comeco_venda, fim_venda, fk_id_evento) VALUES
('Pista', 120.00, 100, 97, '2026-12-01 00:00:00', '2027-01-10 18:00:00', 1),
('Inteira', 80.00, 100, 98, '2026-12-01 00:00:00', '2027-02-05 08:00:00', 2),
('Inteira', 50.00, 100, 99, '2026-12-01 00:00:00', '2027-02-15 13:00:00', 3),
('Arquibancada', 30.00, 100, 98, '2026-12-01 00:00:00', '2027-03-01 07:00:00', 4),
('Inteira', 40.00, 100, 97, '2026-12-01 00:00:00', '2027-03-20 09:00:00', 5),
('Pista', 150.00, 100, 99, '2026-12-01 00:00:00', '2027-04-10 15:00:00', 6),
('Inteira', 60.00, 100, 99, '2026-12-01 00:00:00', '2027-04-20 12:00:00', 7),
('Inscrição', 35.00, 100, 98, '2026-12-01 00:00:00', '2027-05-05 06:00:00', 8),
('Inteira', 90.00, 100, 99, '2026-12-01 00:00:00', '2027-05-15 08:00:00', 9),
('Pista', 100.00, 100, 99, '2026-12-01 00:00:00', '2027-06-01 19:00:00', 10),
('VIP promocional', 180.00, 50, 50, '2026-12-01 00:00:00', '2027-01-10 18:00:00', 11),
('VIP extra', 120.00, 50, 50, '2026-12-01 00:00:00', '2027-02-05 08:00:00', 12),
('Inteira', 75.00, 100, 99, '2027-10-01 00:00:00', '2027-11-10 08:00:00', 11),
('Arquibancada', 90.00, 100, 99, '2027-11-01 00:00:00', '2027-12-05 07:00:00', 12);


INSERT INTO pedidos(status, valor_total, taxa_de_servico, fk_id_participante) VALUES
('Pago', 320.00, 25.60, 1),
('Pago', 110.00, 11.00, 2),
('Pago', 80.00, 8.00, 3),
('Pago', 150.00, 15.00, 4),
('Pago', 60.00, 6.00, 5),
('Pago', 70.00, 7.00, 6),
('Pago', 90.00, 9.00, 7),
('Pendente', 100.00, 10.00, 8),
('Pago', 120.00, 12.00, 9),
('Pendente', 120.00, 12.00, 10),
('Pendente', 75.00, 7.50, 11),
('Pendente', 90.00, 9.00, 12);

INSERT INTO itens_pedidos(quantidade, fk_id_pedido, fk_id_lote) VALUES
(2, 1, 1),
(1, 1, 2),
(1, 2, 3),
(2, 2, 4),
(2, 3, 5),
(1, 4, 6),
(1, 5, 7),
(2, 6, 8),
(1, 7, 9),
(1, 8, 10),
(1, 9, 2),
(1, 9, 5),
(1, 10, 1),
(1, 11, 13),
(1, 12, 14);

INSERT INTO pagamentos(forma_pagamento, data_pagamento, valor_liquido, fk_pagamentos_pedido) VALUES
('PIX', '2026-12-20 10:30:00', 294.40, 1),
('Cartão de Crédito', '2027-01-20 14:00:00', 99.00, 2),
('Boleto', '2027-02-10 11:15:00', 72.00, 3),
('PIX', '2027-02-25 09:20:00', 135.00, 4),
('Cartão de Crédito', '2027-03-15 16:40:00', 54.00, 5),
('PIX', '2027-03-20 13:30:00', 63.00, 6),
('Boleto', '2027-04-01 10:00:00', 81.00, 7),
('Cartão de Crédito', '2026-12-22 15:00:00', 108.00, 9);

UPDATE eventos
SET descricao = 'Apresentação de bandas de rock famosos'
WHERE id_evento = 1;
-- Atualiza a descrição de um evento

UPDATE participantes
SET cpf = '71629483591'
WHERE id_participante = 12;
-- Atualiza o CPF de um participante

DELETE FROM lotes
WHERE tipo_lote = 'VIP promocional'
AND fk_id_evento = 11;
-- Exclui um lote que não possui itens associados

DELETE FROM lotes
WHERE tipo_lote = 'VIP extra'
AND fk_id_evento = 12;
-- Exclui um lote que não possui itens associados