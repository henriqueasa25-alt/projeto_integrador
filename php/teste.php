<!doctype html>
<html lang="pt-BR">
<head>
  <meta charset="utf-8">
  <title>Testar redefinição</title>
</head>
<body>
  <h2>1️⃣ Enviar código</h2>
  <form action="update/update_senha_usuario.php" method="post">
    <input type="email" name="email" placeholder="Email" required>
    <button type="submit" name="enviar_codigo">Enviar código</button>
  </form>

  <hr>

  <h2>2️⃣ Validar código</h2>
  <form action="seu_arquivo.php" method="post">
    <input type="email" name="email" placeholder="Email" required>
    <input type="text" name="codigo" placeholder="Código recebido" required>
    <button type="submit" name="validar_codigo">Validar</button>
  </form>

  <hr>

  <h2>3️⃣ Atualizar senha</h2>
  <form action="seu_arquivo.php" method="post">
    <input type="email" name="email" placeholder="Email" required>
    <input type="password" name="senha" placeholder="Nova senha" required>
    <input type="password" name="confirma_senha" placeholder="Confirmar senha" required>
    <button type="submit" name="update_senha">Atualizar senha</button>
  </form>
</body>
</html>
