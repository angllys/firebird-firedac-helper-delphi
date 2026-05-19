program ConsoleExample;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.Variants,
  Data.DB,
  FireDAC.Comp.Client,
  uConexaoFirebird in '..\..\src\uConexaoFirebird.pas',
  uDBHelper in '..\..\src\uDBHelper.pas';

procedure ExecutarExemplo;
var
  lConfig: TConexaoFirebirdConfig;
  lConexao: TConexaoFirebird;
  lDB: TDBHelper;
  lQuery: TFDQuery;
  lTotal: Variant;
begin
  lConfig := TConexaoFirebirdConfig.Default;
  lConfig.Database := 'C:\Dados\EXEMPLO.FDB';
  lConfig.Usuario := 'SYSDBA';
  lConfig.Senha := 'masterkey';
  lConfig.CharacterSet := 'UTF8';

  lConexao := TConexaoFirebird.Create(lConfig);
  try
    lConexao.Conectar;
    Writeln('Conectado ao Firebird com sucesso.');

    lDB := TDBHelper.Create(lConexao.Conexao);
    try
      lTotal := lDB.Scalar('SELECT COUNT(*) FROM RDB$RELATIONS');
      Writeln('Total de relations no banco: ' + VarToStr(lTotal));

      lQuery := lDB.OpenQuery(
        'SELECT RDB$RELATION_NAME FROM RDB$RELATIONS WHERE RDB$SYSTEM_FLAG = :SYSTEM_FLAG',
        [TDBParam.New('SYSTEM_FLAG', 0, ftInteger)]
      );
      try
        while not lQuery.Eof do
        begin
          Writeln(Trim(lQuery.Fields[0].AsString));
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

begin
  try
    ExecutarExemplo;
  except
    on E: Exception do
    begin
      Writeln('Erro: ' + E.ClassName + ' - ' + E.Message);
      ExitCode := 1;
    end;
  end;

  Writeln('Finalizado. Pressione ENTER.');
  Readln;
end.
