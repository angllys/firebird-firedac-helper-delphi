# Testes

Os testes usam DUnitX.

Para executar os testes que acessam banco, ajuste o caminho em `CriarConexaoMemoria` dentro de `uDBHelper.Tests.pas`:

```delphi
Result.Params.Values['Database'] := 'C:\Dados\TESTE_HELPER.FDB';
```

Recomendação: use um banco Firebird exclusivo para testes, pois alguns testes usam `RECREATE TABLE`.
