USE projeto_bd_eventos;

CREATE VIEW vw_resumo_financeiro_eventos AS SELECT e.titulo AS evento, o.nome AS organizador, SUM(ip.quantidade) AS total_vendido, SUM(ip.quantidade * l.preco_unitario) AS receita_bruta,
SUM(ip.quantidade * l.preco_unitario) - SUM(p.taxa_de_servico *(ip.quantidade * l.preco_unitario / p.valor_total)) AS receita_liquida
FROM eventos e
INNER JOIN organizadores o
    ON e.fk_id_organizador = o.id_organizador
INNER JOIN lotes l
    ON e.id_evento = l.fk_id_evento
INNER JOIN itens_pedidos ip
    ON l.id_lote = ip.fk_id_lote
INNER JOIN pedidos p
    ON ip.fk_id_pedido = p.id_pedido
WHERE p.status = 'Pago'
GROUP BY e.id_evento, e.titulo, o.nome;

CREATE VIEW vw_detalhe_ingressos_participante AS SELECT pa.cpf, pa.email, e.titulo AS evento, l.tipo_lote, pe.status
FROM participantes pa
INNER JOIN pedidos pe
    ON pa.id_participante = pe.fk_id_participante
INNER JOIN itens_pedidos ip 
    ON pe.id_pedido = ip.fk_id_pedido
INNER JOIN lotes l
    ON ip.fk_id_lote = l.id_lote
INNER JOIN eventos e 
    ON l.fk_id_evento = e.id_evento;

DELIMITER //

CREATE FUNCTION fn_calcular_taxa_servico (valor_base DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC 
BEGIN 

    DECLARE taxa DECIMAL(10,2);

    IF valor_base <= 200 THEN
        SET taxa = valor_base * 0.10;
    ELSE 
        SET taxa = valor_base *0.08;
    END IF;

    RETURN taxa;

END//

DELIMITER ;

DELIMITER //

CREATE FUNCTION fn_lotacao_percentual_evento(p_id_evento INT)
RETURNS DECIMAL(5,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN

    DECLARE ingressos_vendidos INT;
    DECLARE capacidade_local INT;
    DECLARE ocupacao_atual DECIMAL(5,2);
    
    SELECT l.limite_publico
    INTO capacidade_local
    FROM eventos e
    INNER JOIN locais l
        ON e.fk_id_local = l.id_local
    WHERE e.id_evento = p_id_evento;

    SELECT IFNULL(SUM(ip.quantidade), 0)
    INTO ingressos_vendidos
    FROM lotes l
    INNER JOIN itens_pedidos ip
        ON ip.fk_id_lote = l.id_lote
    INNER JOIN pedidos p
        ON ip.fk_id_pedido = p.id_pedido
    WHERE l.fk_id_evento = p_id_evento
    AND p.status = 'Pago';

    SET ocupacao_atual = (ingressos_vendidos / capacidade_local) * 100;
    RETURN ocupacao_atual;

END//

DELIMITER ;


DELIMITER //

CREATE PROCEDURE sp_registrar_item_pedido(
    IN p_id_pedido INT, 
    IN p_id_lote INT, 
    IN p_quantidade INT
)
BEGIN
    DECLARE v_estoque INT;
    DECLARE v_comeco_venda DATETIME;
    DECLARE v_fim_venda DATETIME;
    DECLARE v_preco DECIMAL(10,2);
    DECLARE v_valor_total DECIMAL(10,2);
    DECLARE v_novo_total DECIMAL(10,2);

    SELECT qtd_disponivel, comeco_venda, fim_venda
    INTO v_estoque, v_comeco_venda, v_fim_venda
    FROM lotes
    WHERE id_lote = p_id_lote;
    
    IF CURRENT_TIMESTAMP < v_comeco_venda
    OR CURRENT_TIMESTAMP > v_fim_venda THEN

    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Lote fora do prazo de venda';

END IF;
    IF p_quantidade <= 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quantidade invalida';

    END IF;

    IF v_estoque < p_quantidade THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Estoque insuficiente';

    END IF;

    SELECT preco_unitario
    INTO v_preco
    FROM lotes
    WHERE id_lote = p_id_lote;

    SELECT valor_total
    INTO v_valor_total
    FROM pedidos
    WHERE id_pedido = p_id_pedido;

    SET v_novo_total = v_valor_total + (v_preco * p_quantidade);

    INSERT INTO itens_pedidos(quantidade, fk_id_pedido, fk_id_lote) VALUES(p_quantidade, p_id_pedido, p_id_lote);
    
    UPDATE pedidos 
    SET valor_total = v_novo_total, taxa_de_servico = fn_calcular_taxa_servico(v_novo_total)
    WHERE id_pedido = p_id_pedido;

END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE sp_cancelar_pedido(
    IN p_id_pedido INT
)
BEGIN

    DECLARE v_status VARCHAR(10);

    SELECT status
    INTO v_status
    FROM pedidos
    WHERE id_pedido = p_id_pedido;

    IF v_status IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Pedido nao encontrado';

    END IF;

    IF v_status = 'Cancelado' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Pedido ja cancelado';

    END IF;

    UPDATE lotes l
    INNER JOIN (
        SELECT fk_id_lote, SUM(quantidade) AS total_devolver
        FROM itens_pedidos
        WHERE fk_id_pedido = p_id_pedido
        GROUP BY fk_id_lote
    ) ip
        ON l.id_lote = ip.fk_id_lote
    SET l.qtd_disponivel = l.qtd_disponivel + ip.total_devolver;

    UPDATE pedidos
    SET status = 'Cancelado'
    WHERE id_pedido = p_id_pedido;

END //

DELIMITER ; 

DELIMITER //

CREATE TRIGGER trg_atualizar_estoque_apos_venda
AFTER INSERT ON itens_pedidos
FOR EACH ROW
BEGIN

    UPDATE lotes
    SET qtd_disponivel = qtd_disponivel - NEW.quantidade
    WHERE id_lote = NEW.fk_id_lote;

END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER trg_auditoria_preco_lote
AFTER UPDATE ON lotes
FOR EACH ROW
BEGIN 

    IF OLD.preco_unitario <> NEW.preco_unitario THEN

        INSERT INTO log_alteracao_preco(usuario, preco_antigo, preco_novo, fk_log_lote) 
        VALUES (USER(), OLD.preco_unitario, NEW.preco_unitario, NEW.id_lote);
    
    END IF;

END // 

DELIMITER ;

DELIMITER // 

CREATE TRIGGER trg_validar_capacidade_local
BEFORE INSERT ON lotes
FOR EACH ROW
BEGIN 

    DECLARE v_limite INT;
    DECLARE v_total_existente INT;

    SELECT lc.limite_publico
    INTO v_limite
    FROM eventos e
    INNER JOIN locais lc
        ON e.fk_id_local = lc.id_local
    WHERE e.id_evento = NEW.fk_id_evento;

    SELECT IFNULL(SUM(quantidade_total), 0)
    INTO v_total_existente
    FROM lotes
    WHERE fk_id_evento = NEW.fk_id_evento;

    IF v_total_existente + NEW.quantidade_total > v_limite THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Capacidade do local excedida';

    END IF;

END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER trg_validar_capacidade_update
BEFORE UPDATE ON lotes
FOR EACH ROW
BEGIN

    DECLARE v_limite INT;
    DECLARE v_total_existente INT;

    IF NEW.quantidade_total <> OLD.quantidade_total
    OR NEW.fk_id_evento <> OLD.fk_id_evento THEN

        SELECT lc.limite_publico
        INTO v_limite
        FROM eventos e
        INNER JOIN locais lc
            ON e.fk_id_local = lc.id_local
        WHERE e.id_evento = NEW.fk_id_evento;

        SELECT IFNULL(SUM(quantidade_total), 0)
        INTO v_total_existente
        FROM lotes
        WHERE fk_id_evento = NEW.fk_id_evento
        AND id_lote <> OLD.id_lote;

        IF v_total_existente + NEW.quantidade_total > v_limite THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Capacidade do local excedida';

        END IF;

    END IF;

END //

DELIMITER ;