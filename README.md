# Firebird FireDAC Helper for Delphi

Camada simples, limpa e reutilizável para conexão e acesso a dados Firebird usando FireDAC em Delphi.

O objetivo deste projeto é entregar uma base pequena, legível e fácil de adaptar para aplicações desktop, serviços, APIs e ferramentas internas que precisam conversar com Firebird com segurança, parâmetros, transações e baixo acoplamento.

## Recursos

- Conexão Firebird centralizada via `TConexaoFirebird`
- Helper de acesso a dados via `TDBHelper`
- Consultas parametrizadas
- Execução de comandos SQL
- Retorno escalar
- Métodos de compatibilidade para projetos legados
- Controle básico de transações
- Exemplos console e VCL
- Testes com DUnitX
- Estrutura pronta para GitHub público

## Estrutura

```text
/src      Units principais
/samples  Projetos de exemplo
/tests    Testes automatizados com DUnitX
/docs     Documentação complementar
```

## Compatibilidade

Projeto preparado para Delphi moderno com FireDAC, especialmente Delphi 12/13, podendo ser adaptado para versões anteriores que já tenham suporte adequado ao FireDAC.

Banco principal: Firebird 2.5+ / 3 / 4 / 5.  
A classe também pode ser usada com Firebird 2.1 em ambientes legados, respeitando limitações do banco e do cliente instalado.

## Exemplo rápido

```delphi
var
  lConfig: TConexaoFirebirdConfig;
  lConexao: TConexaoFirebird;
  lDB: TDBHelper;
  lQuery: TFDQuery;
begin
  lConfig := TConexaoFirebirdConfig.Default;
  lConfig.Database := 'C:\Dados\MEU_BANCO.FDB';
  lConfig.Usuario := 'SYSDBA';
  lConfig.Senha := 'masterkey';

  lConexao := TConexaoFirebird.Create(lConfig);
  try
    lConexao.Conectar;

    lDB := TDBHelper.Create(lConexao.Conexao);
    try
      lQuery := lDB.OpenQuery(
        'SELECT * FROM CLIENTES WHERE ID = :ID',
        [TDBParam.New('ID', 1, ftInteger)]
      );
      try
        while not lQuery.Eof do
        begin
          Writeln(lQuery.FieldByName('NOME').AsString);
          lQuery.Next;
        end;
      finally
        lQuery.Free;
      end;
    finally
      lDB.Free;
    end;
  finally
    lConexao.Free;
  end;
end;
```

## Transação

```delphi
lDB.StartTransaction;
try
  lDB.ExecuteSQL('INSERT INTO LOG_OPERACAO (DESCRICAO) VALUES (:DESCRICAO)',
    [TDBParam.New('DESCRICAO', 'Processamento iniciado', ftString)]);

  lDB.Commit;
except
  lDB.Rollback;
  raise;
end;
```

## Testes

Os testes ficam em `/tests` e usam DUnitX. Eles estão preparados para validar:

- criação de configuração padrão;
- validação de conexão;
- parâmetros obrigatórios;
- SQL parametrizado;
- commit e rollback;
- retorno escalar.

Veja: [`tests/uDBHelper.Tests.pas`](tests/uDBHelper.Tests.pas)

## Documentação

- [Guia de uso](docs/USAGE.md)
- [Roadmap](docs/ROADMAP.md)
- [Changelog](docs/CHANGELOG.md)
- [Post LinkedIn](docs/linkedin-post.md)

## Aviso importante

Este projeto não tenta ser um ORM. A proposta é ser uma camada leve, direta e previsível para projetos Delphi que precisam executar SQL com controle total.

## Licença

MIT License.
