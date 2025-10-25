<?php
require '../../conecta_bd.php';

try {
    // Consulta SQL com JOINs para buscar nomes no lugar dos IDs
    $sql = "
        SELECT 
            item.id_item AS id_item,
            item.numero_tombamento AS numero_tombamento,
            item.nome_item AS nome_item,
            item.descricao_item AS descricao_item,
            item.unidade_de_medida AS unidade_de_medida,
            item.status_item AS status_item,
            item.data_aquisicao AS data_aquisicao,
            localizacao.nome_local AS id_localizacao,
            categoria.nome_categoria AS id_categoria
        FROM 
            item
        JOIN 
            localizacao ON item.id_localizacao = localizacao.id_localizacao
        JOIN
            categoria ON item.id_categoria = categoria.id_categoria
    ";

    $stmt = $conn->prepare($sql);
    $stmt->execute();

    // Obter os resultados como array associativo
    $item = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Retornar os dados em formato JSON
    echo json_encode($item);

} catch (PDOException $e) {
    // Em caso de erro na conexão ou consulta
    echo json_encode(["erro" => "Erro na conexão ou consulta: " . $e->getMessage()]);
}
?>
