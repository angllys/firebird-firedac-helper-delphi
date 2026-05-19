{******************************************************************************}
{ Projeto : Firebird FireDAC Helper                                             }
{ Autor   : Angllys Bandeira Soares                                             }
{ Licença : MIT                                                                 }
{                                                                              }
{ Descrição:                                                                    }
{   Classe de conexão Firebird usando FireDAC, preparada para uso em aplicações  }
{   Delphi modernas, com configuração centralizada, validação básica e conexão   }
{   segura contra parâmetros incompletos.                                        }
{******************************************************************************}

unit uConexaoFirebird;

interface

uses
  System.SysUtils,
  FireDAC.Comp.Client,
  FireDAC.Phys.FB,
  FireDAC.Stan.Def,
  FireDAC.Stan.Error,
  FireDAC.Stan.Intf,
  FireDAC.Stan.Option,
  FireDAC.Stan.Pool,
  FireDAC.Stan.Async,
  FireDAC.Phys,
  FireDAC.UI.Intf,
  FireDAC.VCLUI.Wait;

type
  EConexaoFirebird = class(Exception);

  TConexaoFirebirdConfig = record
    DriverID: string;
    Host: string;
    Porta: Integer;
    Database: string;
    Usuario: string;
    Senha: string;
    Dialect: Integer;
    VendorLib: string;
    CharacterSet: string;

    class function Default: TConexaoFirebirdConfig; static;
  end;

  /// <summary>
  ///   Gerencia uma conexão Firebird via FireDAC.
  /// </summary>
  TConexaoFirebird = class
  private
    FConexao: TFDConnection;
    FConfig: TConexaoFirebirdConfig;

    procedure ValidarConfiguracao;
    procedure AplicarParametros;
  public
    constructor Create; overload;
    constructor Create(const AConfig: TConexaoFirebirdConfig); overload;
    destructor Destroy; override;

    procedure Configurar(const AConfig: TConexaoFirebirdConfig);
    procedure Conectar;
    procedure Desconectar;

    function EstaConectado: Boolean;
    function TestarConexao: Boolean;

    property Conexao: TFDConnection read FConexao;
    property Config: TConexaoFirebirdConfig read FConfig write Configurar;
  end;

implementation

{ TConexaoFirebirdConfig }

class function TConexaoFirebirdConfig.Default: TConexaoFirebirdConfig;
begin
  Result.DriverID := 'FB';
  Result.Host := 'localhost';
  Result.Porta := 3050;
  Result.Database := '';
  Result.Usuario := 'SYSDBA';
  Result.Senha := 'masterkey';
  Result.Dialect := 3;
  Result.VendorLib := 'fbclient.dll';
  Result.CharacterSet := 'UTF8';
end;

{ TConexaoFirebird }

constructor TConexaoFirebird.Create;
begin
  inherited Create;

  FConfig := TConexaoFirebirdConfig.Default;
  FConexao := TFDConnection.Create(nil);
  FConexao.LoginPrompt := False;
end;

constructor TConexaoFirebird.Create(const AConfig: TConexaoFirebirdConfig);
begin
  Create;
  Configurar(AConfig);
end;

destructor TConexaoFirebird.Destroy;
begin
  Desconectar;
  FreeAndNil(FConexao);
  inherited Destroy;
end;

procedure TConexaoFirebird.Configurar(const AConfig: TConexaoFirebirdConfig);
begin
  if EstaConectado then
    raise EConexaoFirebird.Create('Não é permitido alterar a configuração com a conexão aberta.');

  FConfig := AConfig;
end;

procedure TConexaoFirebird.ValidarConfiguracao;
begin
  if Trim(FConfig.DriverID) = '' then
    raise EConexaoFirebird.Create('DriverID não informado.');

  if Trim(FConfig.Database) = '' then
    raise EConexaoFirebird.Create('Database não informado.');

  if Trim(FConfig.Usuario) = '' then
    raise EConexaoFirebird.Create('Usuário não informado.');

  if FConfig.Porta <= 0 then
    raise EConexaoFirebird.Create('Porta inválida para conexão Firebird.');

  if not (FConfig.Dialect in [1, 3]) then
    raise EConexaoFirebird.Create('Dialect inválido. Utilize 1 ou 3.');
end;

procedure TConexaoFirebird.AplicarParametros;
begin
  FConexao.Params.Clear;
  FConexao.Params.Values['DriverID'] := FConfig.DriverID;
  FConexao.Params.Values['Server'] := FConfig.Host;
  FConexao.Params.Values['Port'] := IntToStr(FConfig.Porta);
  FConexao.Params.Values['Database'] := FConfig.Database;
  FConexao.Params.Values['User_Name'] := FConfig.Usuario;
  FConexao.Params.Values['Password'] := FConfig.Senha;
  FConexao.Params.Values['SQLDialect'] := IntToStr(FConfig.Dialect);

  if Trim(FConfig.VendorLib) <> '' then
    FConexao.Params.Values['VendorLib'] := FConfig.VendorLib;

  if Trim(FConfig.CharacterSet) <> '' then
    FConexao.Params.Values['CharacterSet'] := FConfig.CharacterSet;
end;

procedure TConexaoFirebird.Conectar;
begin
  if EstaConectado then
    Exit;

  ValidarConfiguracao;
  AplicarParametros;

  try
    FConexao.Connected := True;
  except
    on E: Exception do
      raise EConexaoFirebird.CreateFmt('Falha ao conectar ao banco Firebird: %s', [E.Message]);
  end;
end;

procedure TConexaoFirebird.Desconectar;
begin
  if Assigned(FConexao) and FConexao.Connected then
    FConexao.Connected := False;
end;

function TConexaoFirebird.EstaConectado: Boolean;
begin
  Result := Assigned(FConexao) and FConexao.Connected;
end;

function TConexaoFirebird.TestarConexao: Boolean;
begin
  Result := False;

  try
    Conectar;
    FConexao.ExecSQLScalar('SELECT 1 FROM RDB$DATABASE');
    Result := True;
  except
    Result := False;
  end;
end;

end.
