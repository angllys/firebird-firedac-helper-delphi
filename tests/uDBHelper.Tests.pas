unit uDBHelper.Tests;

interface

uses
  DUnitX.TestFramework,
  System.SysUtils,
  Data.DB,
  FireDAC.Comp.Client,
  uConexaoFirebird,
  uDBHelper;

type
  [TestFixture]
  TConexaoFirebirdConfigTests = class
  public
    [Test]
    procedure Default_DeveRetornarConfiguracaoBase;

    [Test]
    procedure Conectar_SemDatabase_DeveGerarExcecao;
  end;

  [TestFixture]
  TDBParamTests = class
  public
    [Test]
    procedure New_DevePreencherNomeValorETipo;
  end;

  [TestFixture]
  TDBHelperTests = class
  private
    function CriarConexaoMemoria: TFDConnection;
  public
    [Test]
    procedure Create_SemConexao_DeveGerarExcecao;

    [Test]
    procedure Scalar_DeveRetornarValor;

    [Test]
    procedure ExecuteSQL_ComParametro_DeveInserirRegistro;

    [Test]
    procedure Rollback_DeveDesfazerAlteracao;
  end;

implementation

procedure TConexaoFirebirdConfigTests.Default_DeveRetornarConfiguracaoBase;
var
  lConfig: TConexaoFirebirdConfig;
begin
  lConfig := TConexaoFirebirdConfig.Default;

  Assert.AreEqual('FB', lConfig.DriverID);
  Assert.AreEqual('localhost', lConfig.Host);
  Assert.AreEqual(3050, lConfig.Porta);
  Assert.AreEqual(3, lConfig.Dialect);
  Assert.AreEqual('UTF8', lConfig.CharacterSet);
end;

procedure TConexaoFirebirdConfigTests.Conectar_SemDatabase_DeveGerarExcecao;
var
  lConfig: TConexaoFirebirdConfig;
  lConexao: TConexaoFirebird;
begin
  lConfig := TConexaoFirebirdConfig.Default;
  lConfig.Database := '';

  lConexao := TConexaoFirebird.Create(lConfig);
  try
    Assert.WillRaise(
      procedure
      begin
        lConexao.Conectar;
      end,
      EConexaoFirebird
    );
  finally
    lConexao.Free;
  end;
end;

procedure TDBParamTests.New_DevePreencherNomeValorETipo;
var
  lParam: TDBParam;
begin
  lParam := TDBParam.New('ID', 10, ftInteger);

  Assert.AreEqual('ID', lParam.Nome);
  Assert.AreEqual(10, Integer(lParam.Valor));
  Assert.AreEqual(ftInteger, lParam.Tipo);
end;

function TDBHelperTests.CriarConexaoMemoria: TFDConnection;
begin
  Result := TFDConnection.Create(nil);
  Result.LoginPrompt := False;

  // Ajuste estes parâmetros para um banco Firebird de teste local.
  // A intenção é manter o teste explícito e seguro, sem banco real hardcoded no repositório.
  Result.Params.Values['DriverID'] := 'FB';
  Result.Params.Values['Server'] := 'localhost';
  Result.Params.Values['Port'] := '3050';
  Result.Params.Values['Database'] := 'C:\Dados\TESTE_HELPER.FDB';
  Result.Params.Values['User_Name'] := 'SYSDBA';
  Result.Params.Values['Password'] := 'masterkey';
  Result.Params.Values['CharacterSet'] := 'UTF8';
  Result.Params.Values['SQLDialect'] := '3';
  Result.Connected := True;
end;

procedure TDBHelperTests.Create_SemConexao_DeveGerarExcecao;
begin
  Assert.WillRaise(
    procedure
    var
      lDB: TDBHelper;
    begin
      lDB := TDBHelper.Create(nil);
      try
      finally
        lDB.Free;
      end;
    end,
    EDBHelper
  );
end;

procedure TDBHelperTests.Scalar_DeveRetornarValor;
var
  lConexao: TFDConnection;
  lDB: TDBHelper;
  lValor: Variant;
begin
  lConexao := CriarConexaoMemoria;
  try
    lDB := TDBHelper.Create(lConexao);
    try
      lValor := lDB.Scalar('SELECT 1 FROM RDB$DATABASE');
      Assert.AreEqual(1, Integer(lValor));
    finally
      lDB.Free;
    end;
  finally
    lConexao.Free;
  end;
end;

procedure TDBHelperTests.ExecuteSQL_ComParametro_DeveInserirRegistro;
var
  lConexao: TFDConnection;
  lDB: TDBHelper;
  lTotal: Variant;
begin
  lConexao := CriarConexaoMemoria;
  try
    lDB := TDBHelper.Create(lConexao);
    try
      lDB.ExecuteSQL('RECREATE TABLE TEST_HELPER (ID INTEGER NOT NULL, NOME VARCHAR(80))');
      lDB.ExecuteSQL('INSERT INTO TEST_HELPER (ID, NOME) VALUES (:ID, :NOME)',
        [
          TDBParam.New('ID', 1, ftInteger),
          TDBParam.New('NOME', 'Teste', ftString)
        ]);

      lTotal := lDB.Scalar('SELECT COUNT(*) FROM TEST_HELPER WHERE ID = :ID',
        [TDBParam.New('ID', 1, ftInteger)]);

      Assert.AreEqual(1, Integer(lTotal));
    finally
      lDB.Free;
    end;
  finally
    lConexao.Free;
  end;
end;

procedure TDBHelperTests.Rollback_DeveDesfazerAlteracao;
var
  lConexao: TFDConnection;
  lDB: TDBHelper;
  lTotal: Variant;
begin
  lConexao := CriarConexaoMemoria;
  try
    lDB := TDBHelper.Create(lConexao);
    try
      lDB.ExecuteSQL('RECREATE TABLE TEST_ROLLBACK (ID INTEGER NOT NULL)');

      lDB.StartTransaction;
      try
        lDB.ExecuteSQL('INSERT INTO TEST_ROLLBACK (ID) VALUES (:ID)',
          [TDBParam.New('ID', 1, ftInteger)]);
        lDB.Rollback;
      except
        lDB.Rollback;
        raise;
      end;

      lTotal := lDB.Scalar('SELECT COUNT(*) FROM TEST_ROLLBACK');
      Assert.AreEqual(0, Integer(lTotal));
    finally
      lDB.Free;
    end;
  finally
    lConexao.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TConexaoFirebirdConfigTests);
  TDUnitX.RegisterTestFixture(TDBParamTests);
  TDUnitX.RegisterTestFixture(TDBHelperTests);

end.
