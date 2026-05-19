# Guia de uso

## 1. Configurando a conexão

```delphi
var
  lConfig: TConexaoFirebirdConfig;
begin
  lConfig := TConexaoFirebirdConfig.Default;
  lConfig.Host := 'localhost';
  lConfig.Porta := 3050;
  lConfig.Database := 'C:\Dados\APP.FDB';
  lConfig.Usuario := 'SYSDBA';
  lConfig.Senha := 'masterkey';
  lConfig.Dialect := 3;
  lConfig.CharacterSet := 'UTF8';
end;
```

## 2. Abrindo uma consulta

```delphi
lQuery := lDB.OpenQuery(
  'SELECT ID, NOME FROM CLIENTES WHERE ATIVO = :ATIVO',
  [TDBParam.New('ATIVO', 'S', ftString)]
);
```

## 3. Executando INSERT, UPDATE ou DELETE

```delphi
lLinhas := lDB.ExecuteSQL(
  'UPDATE CLIENTES SET NOME = :NOME WHERE ID = :ID',
  [
    TDBParam.New('NOME', 'Maria Silva', ftString),
    TDBParam.New('ID', 10, ftInteger)
  ]
);
```

## 4. Usando transação

```delphi
lDB.StartTransaction;
try
  lDB.ExecuteSQL('INSERT INTO LOG_OPERACAO (DESCRICAO) VALUES (:DESCRICAO)',
    [TDBParam.New('DESCRICAO', 'Operação iniciada', ftString)]);

  lDB.ExecuteSQL('UPDATE CLIENTES SET ATIVO = :ATIVO WHERE ID = :ID',
    [
      TDBParam.New('ATIVO', 'S', ftString),
      TDBParam.New('ID', 1, ftInteger)
    ]);

  lDB.Commit;
except
  lDB.Rollback;
  raise;
end;
```

## 5. Retorno escalar

```delphi
lTotal := lDB.Scalar('SELECT COUNT(*) FROM CLIENTES');
```

## 6. Verificando existência

```delphi
if lDB.Exists('SELECT 1 FROM CLIENTES WHERE ID = :ID',
  [TDBParam.New('ID', 1, ftInteger)]) then
begin
  // registro encontrado
end;
```

## 7. Boas práticas

- Nunca concatene valores vindos do usuário direto no SQL.
- Prefira parâmetros sempre.
- Use transação em operações compostas.
- Libere manualmente as queries retornadas por `OpenQuery` e `RetornaQuery`.
- Não publique senha real no repositório.
- Use variáveis de ambiente, arquivo `.ini` fora do Git ou secret manager.
