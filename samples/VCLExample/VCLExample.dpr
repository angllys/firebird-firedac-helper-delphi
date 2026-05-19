program VCLExample;

uses
  Vcl.Forms,
  uFrmMain in 'uFrmMain.pas' {frmMain},
  uConexaoFirebird in '..\..\src\uConexaoFirebird.pas',
  uDBHelper in '..\..\src\uDBHelper.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TfrmMain, frmMain);
  Application.Run;
end.
