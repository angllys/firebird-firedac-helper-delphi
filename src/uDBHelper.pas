{******************************************************************************}
{ Projeto : Firebird FireDAC Helper                                             }
{ Autor   : Angllys Bandeira Soares                                             }
{ Licença : MIT                                                                 }
{                                                                              }
{ Descrição:                                                                    }
{   Helper de acesso a dados com FireDAC, com suporte a consultas parametrizadas,}
{   comandos SQL, transações, retorno escalar e compatibilidade com métodos      }
{   legados usados em projetos Delphi.                                          }
{******************************************************************************}

unit uDBHelper;

interface

uses
  System.SysUtils,
  System.Variants,
  Data.DB,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  FireDAC.Stan.Error,
  FireDAC.Stan.Intf,
  FireDAC.Stan.Option,
  FireDAC.Stan.Pool,
  FireDAC.Stan.Async,
  FireDAC.DApt,
  FireDAC.Phys,
  FireDAC.Phys.FB,
  FireDAC.UI.Intf,
  FireDAC.VCLUI.Wait;

type
  EDBHelper = class(Exception);

  TDBParam = record
    Nome: string;
    Valor: Variant;
    Tipo: TFieldType;

    class function New(
      const ANome: string;
      const AValor: Variant;
      const ATipo: TFieldType = ftUnknown
    ): TDBParam; static;
  end;

  TDBParams = array of TDBParam;

  /// <summary>
  ///   Classe utilitária para operações de banco de dados com FireDAC.
  /// </summary>
  TDBHelper = class
  private
    FConexao: TFDConnection;
    FOwnsConnection: Boolean;

    procedure ValidarConexao;
    procedure AplicarParametros(const AQuery: TFDQuery; const AParams: TDBParams);
  public
    constructor Create(const AConexao: TFDConnection; const AOwnsConnection: Boolean = False);
    destructor Destroy; override;

    function NewQuery: TFDQuery;

    function OpenQuery(
      const ASQL: string;
      const AParams: TDBParams = nil;
      const AFetchAll: Boolean = True
    ): TFDQuery;

    function ExecuteSQL(
      const ASQL: string;
      const AParams: TDBParams = nil
    ): Integer;

    function ExecuteQuery(const ASQL: string): Boolean;
    function RetornaQuery(const ASQL: string): TFDQuery;
    function RetornaTable(const ATabela: string; const AIndexFieldNames: string = ''): TFDTable;

    function Exists(const ASQL: string; const AParams: TDBParams = nil): Boolean;
    function Scalar(const ASQL: string; const AParams: TDBParams = nil): Variant;
    function TestaConexao: Boolean;

    procedure StartTransaction;
    procedure Commit;
    procedure Rollback;

    property Conexao: TFDConnection read FConexao;
    property OwnsConnection: Boolean read FOwnsConnection;
  end;

implementation

{ TDBParam }

class function TDBParam.New(
  const ANome: string;
  const AValor: Variant;
  const ATipo: TFieldType
): TDBParam;
begin
  Result.Nome := ANome;
  Result.Valor := AValor;
  Result.Tipo := ATipo;
end;

{ TDBHelper }

constructor TDBHelper.Create(const AConexao: TFDConnection; const AOwnsConnection: Boolean);
begin
  inherited Create;

  if not Assigned(AConexao) then
    raise EDBHelper.Create('A conexão FireDAC não foi informada.');

  FConexao := AConexao;
  FOwnsConnection := AOwnsConnection;
end;

destructor TDBHelper.Destroy;
begin
  if FOwnsConnection then
    FreeAndNil(FConexao);

  inherited Destroy;
end;

procedure TDBHelper.ValidarConexao;
begin
  if not Assigned(FConexao) then
    raise EDBHelper.Create('Conexão FireDAC não atribuída.');

  if not FConexao.Connected then
    raise EDBHelper.Create('Conexão FireDAC não está aberta.');
end;

function TDBHelper.NewQuery: TFDQuery;
begin
  ValidarConexao;

  Result := TFDQuery.Create(nil);
  Result.Connection := FConexao;
end;

procedure TDBHelper.AplicarParametros(const AQuery: TFDQuery; const AParams: TDBParams);
var
  lIndice: Integer;
  lParam: TFDParam;
begin
  if Length(AParams) = 0 then
    Exit;

  for lIndice := Low(AParams) to High(AParams) do
  begin
    lParam := AQuery.Params.FindParam(AParams[lIndice].Nome);

    if not Assigned(lParam) then
      raise EDBHelper.CreateFmt('Parâmetro não encontrado no SQL: %s', [AParams[lIndice].Nome]);

    if AParams[lIndice].Tipo <> ftUnknown then
      lParam.DataType := AParams[lIndice].Tipo;

    lParam.Value := AParams[lIndice].Valor;
  end;
end;

function TDBHelper.OpenQuery(
  const ASQL: string;
  const AParams: TDBParams;
  const AFetchAll: Boolean
): TFDQuery;
begin
  if Trim(ASQL) = '' then
    raise EDBHelper.Create('SQL não informado.');

  Result := NewQuery;
  try
    Result.SQL.Text := ASQL;
    Result.Prepare;
    AplicarParametros(Result, AParams);
    Result.Open;

    if AFetchAll then
    begin
      Result.FetchAll;
      Result.First;
    end;
  except
    FreeAndNil(Result);
    raise;
  end;
end;

function TDBHelper.ExecuteSQL(const ASQL: string; const AParams: TDBParams): Integer;
var
  lQuery: TFDQuery;
begin
  if Trim(ASQL) = '' then
    raise EDBHelper.Create('SQL não informado.');

  lQuery := NewQuery;
  try
    lQuery.SQL.Text := ASQL;
    lQuery.Prepare;
    AplicarParametros(lQuery, AParams);
    lQuery.ExecSQL;
    Result := lQuery.RowsAffected;
  finally
    FreeAndNil(lQuery);
  end;
end;

function TDBHelper.ExecuteQuery(const ASQL: string): Boolean;
begin
  try
    ExecuteSQL(ASQL);
    Result := True;
  except
    Result := False;
  end;
end;

function TDBHelper.RetornaQuery(const ASQL: string): TFDQuery;
begin
  Result := OpenQuery(ASQL);
end;

function TDBHelper.RetornaTable(const ATabela: string; const AIndexFieldNames: string): TFDTable;
begin
  ValidarConexao;

  if Trim(ATabela) = '' then
    raise EDBHelper.Create('Nome da tabela não informado.');

  Result := TFDTable.Create(nil);
  try
    Result.Connection := FConexao;
    Result.TableName := ATabela;

    if Trim(AIndexFieldNames) <> '' then
      Result.IndexFieldNames := AIndexFieldNames;

    Result.Open;
  except
    FreeAndNil(Result);
    raise;
  end;
end;

function TDBHelper.Exists(const ASQL: string; const AParams: TDBParams): Boolean;
var
  lQuery: TFDQuery;
begin
  lQuery := OpenQuery(ASQL, AParams, False);
  try
    Result := not lQuery.IsEmpty;
  finally
    FreeAndNil(lQuery);
  end;
end;

function TDBHelper.Scalar(const ASQL: string; const AParams: TDBParams): Variant;
var
  lQuery: TFDQuery;
begin
  lQuery := OpenQuery(ASQL, AParams, False);
  try
    if lQuery.IsEmpty or (lQuery.FieldCount = 0) then
      Result := Null
    else
      Result := lQuery.Fields[0].Value;
  finally
    FreeAndNil(lQuery);
  end;
end;

function TDBHelper.TestaConexao: Boolean;
begin
  try
    Result := Scalar('SELECT 1 FROM RDB$DATABASE') = 1;
  except
    Result := False;
  end;
end;

procedure TDBHelper.StartTransaction;
begin
  ValidarConexao;

  if not FConexao.InTransaction then
    FConexao.StartTransaction;
end;

procedure TDBHelper.Commit;
begin
  ValidarConexao;

  if FConexao.InTransaction then
    FConexao.Commit;
end;

procedure TDBHelper.Rollback;
begin
  ValidarConexao;

  if FConexao.InTransaction then
    FConexao.Rollback;
end;

end.
