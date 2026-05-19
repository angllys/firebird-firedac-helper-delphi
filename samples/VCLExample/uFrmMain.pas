unit uFrmMain;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
  System.Classes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Data.DB,
  FireDAC.Comp.Client,
  uConexaoFirebird,
  uDBHelper;

type
  TfrmMain = class(TForm)
    btnTestarConexao: TButton;
    btnListarTabelas: TButton;
    MemoLog: TMemo;
    procedure btnTestarConexaoClick(Sender: TObject);
    procedure btnListarTabelasClick(Sender: TObject);
  private
    procedure Log(const AMensagem: string);
    function CriarConfig: TConexaoFirebirdConfig;
  end;

var
  frmMain: TfrmMain;

implementation

{$R *.dfm}

function TfrmMain.CriarConfig: TConexaoFirebirdConfig;
begin
  Result := TConexaoFirebirdConfig.Default;
  Result.Database := 'C:\Dados\EXEMPLO.FDB';
  Result.Usuario := 'SYSDBA';
  Result.Senha := 'masterkey';
  Result.CharacterSet := 'UTF8';
end;

procedure TfrmMain.Log(const AMensagem: string);
begin
  MemoLog.Lines.Add(FormatDateTime('hh:nn:ss', Now) + ' - ' + AMensagem);
end;

procedure TfrmMain.btnTestarConexaoClick(Sender: TObject);
var
  lConexao: TConexaoFirebird;
begin
  lConexao := TConexaoFirebird.Create(CriarConfig);
  try
    if lConexao.TestarConexao then
      Log('Conexão testada com sucesso.')
    else
      Log('Falha ao testar conexão.');
  finally
    lConexao.Free;
  end;
end;

procedure TfrmMain.btnListarTabelasClick(Sender: TObject);
var
  lConexao: TConexaoFirebird;
  lDB: TDBHelper;
  lQuery: TFDQuery;
begin
  lConexao := TConexaoFirebird.Create(CriarConfig);
  try
    lConexao.Conectar;

    lDB := TDBHelper.Create(lConexao.Conexao);
    try
      lQuery := lDB.OpenQuery(
        'SELECT RDB$RELATION_NAME FROM RDB$RELATIONS WHERE RDB$SYSTEM_FLAG = :FLAG ORDER BY 1',
        [TDBParam.New('FLAG', 0, ftInteger)]
      );
      try
        while not lQuery.Eof do
        begin
          Log('Tabela: ' + Trim(lQuery.Fields[0].AsString));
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

end.
