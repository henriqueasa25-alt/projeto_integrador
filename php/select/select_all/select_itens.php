<?php
require '../../conecta_bd.php';

try {
    // Consulta SQL com JOINs para buscar nomes no lugar dos IDs
    $sql = "
        SELECT 
            i.id AS id,
            i.numero_patrimonio AS numero_patrimonio,
            i.nome AS nome,
            i.descricao AS descricao,
            l.nome AS localizacao,
            c.nome AS categoria
        FROM 
            itens i
        JOIN 
            localizacoes l ON i.id_localizacao = l.id
        JOIN
            categorias c ON i.id_categoria = c.id
    ";

    $stmt = $conn->prepare($sql);
    $stmt->execute();

    // Obter os resultados como array associativo
    $itens = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Retornar os dados em formato JSON
    echo json_encode($itens);

} catch (PDOException $e) {
    // Em caso de erro na conexão ou consulta
    echo json_encode(["erro" => "Erro na conexão ou consulta: " . $e->getMessage()]);
}
?>
