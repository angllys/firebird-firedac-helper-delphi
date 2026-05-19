program FirebirdHelperTests;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  DUnitX.Loggers.Console,
  DUnitX.Loggers.Xml.NUnit,
  DUnitX.TestFramework,
  uConexaoFirebird in '..\src\uConexaoFirebird.pas',
  uDBHelper in '..\src\uDBHelper.pas',
  uDBHelper.Tests in 'uDBHelper.Tests.pas';

var
  lRunner: ITestRunner;
  lResults: IRunResults;
  lLogger: ITestLogger;
begin
  ReportMemoryLeaksOnShutdown := True;

  TDUnitX.CheckCommandLine;
  lRunner := TDUnitX.CreateRunner;
  lRunner.UseRTTI := True;

  lLogger := TDUnitXConsoleLogger.Create(True);
  lRunner.AddLogger(lLogger);

  lResults := lRunner.Execute;

  if not lResults.AllPassed then
    ExitCode := 1;
end.
