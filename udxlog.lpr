program udxlog;

{$mode objfpc}{$H+}

uses
  Forms,
  Interfaces,
  main in 'main.pas' {frmMain},
  add in 'add.pas' {frmAdd},
  saveas in 'saveas.pas' {frmSaveAs},
  qrz in 'qrz.pas' {frmQRZ},
  about in 'about.pas' {frmAbout},
  exporter in 'exporter.pas' {frmEditor},
  adif in 'adif.pas',
  dxcc in 'dxcc.pas' {frmDXCC},
  DXCluster in 'dxcluster.pas' {frmDXClusterSetup},
  dxterminal in 'dxterminal.pas' {frmDXTerminal},
  functions in 'functions.pas',
  options in 'options.pas' {frmOptions},
  Statistics in 'statistics.pas' {frmStatistics},
  LoggedThread in 'loggedthread.pas',
  syslog in 'syslog.pas' {LogForm};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := ProdName;
  Application.CreateForm(TfrmMain, frmMain);
  Application.CreateForm(TfrmAdd, frmAdd);
  Application.CreateForm(TfrmSaveAs, frmSaveAs);
  Application.CreateForm(TfrmQRZ, frmQRZ);
  Application.CreateForm(TfrmAbout, frmAbout);
  Application.CreateForm(TfrmEditor, frmEditor);
  Application.CreateForm(TfrmDXCC, frmDXCC);
  Application.CreateForm(TfrmDXClusterSetup, frmDXClusterSetup);
  Application.CreateForm(TfrmDXTerminal, frmDXTerminal);
  Application.CreateForm(TLogForm, LogForm);
  if Assigned(LogForm) then
    LogForm.Hide;
  Application.CreateForm(TfrmOptions, frmOptions);
  Application.CreateForm(TfrmStatistics, frmStatistics);
  // install global exception handler and log application start
  Application.OnException := @frmMain.ApplicationException;
  Log(lsInfo, 'Application started');
  Application.Run;
end.
