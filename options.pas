unit options;

{$mode objfpc}{$H+}

interface

uses
  LCLIntf, LCLType, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, Buttons, ColorBox, IniFiles;

type

  { TfrmOptions }

  TfrmOptions = class(TForm)
    cbEnableQSOListener: TCheckBox;
    eLogFilePath: TEdit;
    eUDPServerPort: TEdit;
    eUDPServerIP: TEdit;
    eQRZUsername: TEdit;
    eQRZPassword: TEdit;
    eCountryFilePath: TEdit;
    eCountryFileURL: TEdit;
    gbAutoSaveOptions: TGroupBox;
    cbEnableAutoSave: TCheckBox;
    cbTimerInterval: TComboBox;
    gbQRZAuth: TGroupBox;
    gbCountryFile: TGroupBox;
    gbWSJTXQSOListener: TGroupBox;
    gbSysLog: TGroupBox;
    lblUDPServerPort: TLabel;
    lblUDPServerIP: TLabel;
    lblAutoSaveT1: TLabel;
    lblAutoSaveT2: TLabel;
    gbDXClusterOptions: TGroupBox;
    cbEnableDXCluster: TCheckBox;
    gbTerminalAppearance: TGroupBox;
    lblTerminalBackColor: TLabel;
    cbTerminalBackColor: TColorBox;
    cbTerminalTextColor: TColorBox;
    lblTerminalTextColor: TLabel;
    CountryFileOpenDialog: TOpenDialog;
    LogFileSaveDialog: TSaveDialog;
    sbSetLogFilePath: TSpeedButton;
    sbOptionsSave: TSpeedButton;
    sbOptionsCancel: TSpeedButton;
    cbTerminalTextBold: TCheckBox;
    sbFindCountryFile: TSpeedButton;
    procedure sbSetLogFilePathClick(Sender: TObject);
    procedure ReadConfig;
    procedure sbFindCountryFileClick(Sender: TObject);
    procedure WriteConfig;
    procedure WriteWindowSettings;
    procedure sbOptionsCancelClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure sbOptionsSaveClick(Sender: TObject);
  private
    { Private declarations }
    function GetDXClusterHostName: string;
  public
    { Public declarations }
  end;

const
  CountryFileURL: string = 'http://www.country-files.com/cty/cty.dat';
  CountryFilePath: string = 'cty.dat';

var
  frmOptions: TfrmOptions;

implementation

uses DXCluster, SysLog, dxterminal, main;

{$R *.lfm}

procedure TfrmOptions.FormShow(Sender: TObject);
begin
  //dxcluster settings
  cbEnableDXCluster.Checked := frmMain.pmtDXCluster.Checked;
  //dx terminal settings
  cbTerminalBackColor.Selected := frmDXTerminal.mmTerminal.Color;
  cbTerminalTextColor.Selected := frmDXTerminal.mmTerminal.Font.Color;
  //autosave settings
  cbEnableAutoSave.Checked := frmMain.SaveTimer.Enabled;
  cbTimerInterval.Text := IntToStr(frmMain.SaveTimer.Interval div 1000);
end;

procedure TfrmOptions.ReadConfig;
var
  cIni: TIniFile;
  i, DXCPort: Integer;
  DXCName, DXCHost: string;
begin
  cIni := TIniFile.Create(ChangeFileExt(Application.Exename, '.ini'));
  with cIni do
  begin
    //main form settings
    cbEnableDXCluster.Checked := ReadBool('WindowSettings', 'DXCluster', False);
    frmMain.pmtDXCluster.Checked := cbEnableDXCluster.Checked;
    frmMain.ShowDXCluster(frmMain.pmtDXCluster.Checked);
    frmMain.pssDXLog.Height :=
      ReadInteger('WindowSettings', 'DXLogHeight', frmMain.pssDXLog.Height);
    frmMain.pssDXCluster.Height :=
      ReadInteger('WindowSettings', 'DXClusterHeight', frmMain.pssDXCluster.Height);
    // logger visibility
    frmMain.pmtLogger.Checked := ReadBool('WindowSettings', 'Logger', False);
    if frmMain.pmtLogger.Checked then
    begin
      if Assigned(LogForm) then
      begin
        LogForm.Show;
        LogForm.BringToFront;
      end;
    end
    else
      if Assigned(LogForm) then
        LogForm.Hide;
    // window settings
    if ReadBool('WindowSettings', 'StartMaximized', False) then
      frmMain.WindowState := wsMaximized
    else
    begin
      frmMain.WindowState := wsNormal;
      frmMain.Top := ReadInteger('WindowSettings', 'Top', frmMain.Top);
      frmMain.Left := ReadInteger('WindowSettings', 'Left', frmMain.Left);
      frmMain.Height := ReadInteger('WindowSettings', 'Height', frmMain.Height);
      frmMain.Width := ReadInteger('WindowSettings', 'Width', frmMain.Width);
    end;
    //logwin column widths
    for i := 0 to frmMain.lvList.Columns.Count - 1 do
    begin
      frmMain.lvList.Columns.Items[i].Width :=
        ReadInteger('WindowSettings', 'LogCol' + IntToStr(i) + 'Width',
        frmMain.lvList.Columns.Items[i].Width);
    end;
    //dxdisplay column widths
    for i := 0 to frmMain.lvDXDisplay.Columns.Count - 1 do
    begin
      frmMain.lvDXDisplay.Columns.Items[i].Width :=
        ReadInteger('WindowSettings', 'DXDCol' + IntToStr(i) + 'Width',
        frmMain.lvDXDisplay.Columns.Items[i].Width);
    end;
    //dx cluster default host
    DXCName := ReadString('DXCluster', 'Name', '');
    DXCHost := ReadString('DXCluster', 'Host', '');
    DXCPort := ReadInteger('DXCluster', 'Port', 23);
    if not DXCHost.IsEmpty then
    begin
      frmDXClusterSetup.UseHost(DXCName, DXCHost, DXCPort);
    end;
    //dx terminal settings
    if ReadBool('DXTerminalSettings', 'StartMaximized', False) then
      frmDXTerminal.WindowState := wsMaximized
    else
    begin
      frmDXTerminal.WindowState := wsNormal;
      frmDXTerminal.Top := ReadInteger('DXTerminalSettings', 'Top', frmDXTerminal.Top);
      frmDXTerminal.Left := ReadInteger('DXTerminalSettings', 'Left',
        frmDXTerminal.Left);
      frmDXTerminal.Height := ReadInteger('DXTerminalSettings', 'Height',
        frmDXTerminal.Height);
      frmDXTerminal.Width := ReadInteger('DXTerminalSettings', 'Width',
        frmDXTerminal.Width);
    end;
    frmDXTerminal.mmTerminal.Color :=
      ReadInteger('DXTermianlSettings', 'BackColor', frmDXTerminal.mmTerminal.Color);
    frmDXTerminal.mmTerminal.Font.Color :=
      ReadInteger('DXTermianlSettings', 'TextColor',
      frmDXTerminal.mmTerminal.Font.Color);
    frmDXTerminal.eCommand.Color := frmDXTerminal.mmTerminal.Color;
    frmDXTerminal.eCommand.Font.Color := frmDXTerminal.mmTerminal.Font.Color;
    if ReadBool('DXTerminalSettings', 'BoldText', False) then
    begin
      frmDXTerminal.mmTerminal.Font.Style :=
        frmDXTerminal.mmTerminal.Font.Style + [fsBold];
      frmDXTerminal.eCommand.Font.Style := frmDXTerminal.eCommand.Font.Style + [fsBold];
      cbTerminalTextBold.Checked := True;
    end
    else
    begin
      frmDXTerminal.mmTerminal.Font.Style :=
        frmDXTerminal.mmTerminal.Font.Style - [fsBold];
      frmDXTerminal.eCommand.Font.Style := frmDXTerminal.eCommand.Font.Style - [fsBold];
      cbTerminalTextBold.Checked := False;
    end;
    //wsjt-x settings
    cbEnableQSOListener.Checked := ReadBool('WSJTXQSOListenerSettings', 'QSOListenerEnabled', False);
    eUDPServerIP.Text := ReadString('WSJTXQSOListenerSettings', 'UDPServerIP', '127.0.0.1');
    eUDPServerPort.Text := ReadString('WSJTXQSOListenerSettings', 'UDPServerPort', '2237');
    if cbEnableQSOListener.Checked then
      frmMain.WSJTXListenerStart(eUDPServerIP.Text, StrToIntDef(eUDPServerPort.Text, 2237));

    // log file path
    eLogFilePath.Text := ReadString('WindowSettings', 'LogFilePath', '');
    if eLogFilePath.Text <> '' then
      SetLogFilePath(eLogFilePath.Text);

    // log auto-scroll
    if Assigned(LogForm) then
      LogForm.pmlAutoScroll.Checked := ReadBool('WindowSettings', 'LogAutoScroll', True);

    //autosave settings
    frmMain.SaveTimer.Enabled := ReadBool('AutoSaveSettings', 'AutoSaveEnabled', False);
    frmMain.SaveTimer.Interval :=
      ReadInteger('AutoSaveSettings', 'AutoSaveInterval', frmMain.SaveTimer.Interval);
    //country file
    eCountryFileURL.Text := ReadString('DXCC', 'CountryFileURL', CountryFileURL);
    eCountryFilePath.Text := ReadString('DXCC', 'CountryFilePath', CountryFilePath);
    //qrz.com login
    eQRZUsername.Text := ReadString('QRZ', 'Username', '');
    eQRZPassword.Text := ReadString('QRZ', 'Password', '');
    frmMain.sbQRZ.Enabled := not (eQRZUsername.Text = '') and not
      (eQRZPassword.Text = '');
    Free;
  end;
end;

procedure TfrmOptions.sbFindCountryFileClick(Sender: TObject);
begin
  if CountryFileOpenDialog.Execute then
    eCountryFilePath.Text := CountryFileOpenDialog.Filename;
end;

procedure TfrmOptions.sbSetLogFilePathClick(Sender: TObject);
begin
  if LogFileSaveDialog.Execute then
  begin
    eLogFilePath.Text := LogFileSaveDialog.FileName;
    SetLogFilePath(eLogFilePath.Text);
  end;
end;

procedure TfrmOptions.sbOptionsCancelClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmOptions.sbOptionsSaveClick(Sender: TObject);
begin
  //dxcluster settings
  frmMain.pmtDXCluster.Checked := cbEnableDXCluster.Checked;
  frmMain.ShowDXCluster(frmMain.pmtDXCluster.Checked);
  //dx terminal settings
  frmDXTerminal.mmTerminal.Color := cbTerminalBackColor.Selected;
  frmDXTerminal.mmTerminal.Font.Color := cbTerminalTextColor.Selected;
  frmDXTerminal.eCommand.Color := frmDXTerminal.mmTerminal.Color;
  frmDXTerminal.eCommand.Font.Color := frmDXTerminal.mmTerminal.Font.Color;
  if cbTerminalTextBold.Checked then
  begin
    frmDXTerminal.mmTerminal.Font.Style :=
      frmDXTerminal.mmTerminal.Font.Style + [fsBold];
    frmDXTerminal.eCommand.Font.Style := frmDXTerminal.eCommand.Font.Style + [fsBold];
  end
  else
  begin
    frmDXTerminal.mmTerminal.Font.Style :=
      frmDXTerminal.mmTerminal.Font.Style - [fsBold];
    frmDXTerminal.eCommand.Font.Style := frmDXTerminal.eCommand.Font.Style - [fsBold];
  end;
  //wsjt-x
  if cbEnableQSOListener.Checked then
    frmMain.WSJTXListenerStart(eUDPServerIP.Text, StrToIntDef(eUDPServerPort.Text, 2237))
  else
    frmMain.WSJTXListenerStop;

  //autosave settings
  frmMain.SaveTimer.Enabled := cbEnableAutoSave.Checked;
  frmMain.SaveTimer.Interval := StrToInt(cbTimerInterval.Text) * 1000;
  frmMain.sbQRZ.Enabled := not (eQRZUsername.Text = '') and not (eQRZPassword.Text = '');
  WriteConfig;
  Log(lsInfo, 'Options saved');
  Close;
end;

procedure TfrmOptions.WriteWindowSettings;
var
  cIni: TIniFile;
  i: Integer;
begin
  cIni := TIniFile.Create(ChangeFileExt(Application.Exename, '.ini'));
  with cIni do
  begin
    WriteBool('WindowSettings', 'StartMaximized', (frmMain.WindowState = wsMaximized));
    WriteInteger('WindowSettings', 'Top', frmMain.Top);
    WriteInteger('WindowSettings', 'Left', frmMain.Left);
    WriteInteger('WindowSettings', 'Height', frmMain.Height);
    WriteInteger('WindowSettings', 'Width', frmMain.Width);

    for i := 0 to frmMain.lvList.Columns.Count - 1 do
    begin
      WriteInteger('WindowSettings', 'LogCol' + IntToStr(i) + 'Width',
        frmMain.lvList.Columns.Items[i].Width);
    end;

    WriteBool('WindowSettings', 'DXCluster', frmMain.pmtDXCluster.Checked);
    WriteInteger('WindowSettings', 'DXLogHeight', frmMain.pssDXLog.Height);
    WriteInteger('WindowSettings', 'DXClusterHeight', frmMain.pssDXCluster.Height);
    WriteBool('WindowSettings', 'Logger', frmMain.pmtLogger.Checked);

    for i := 0 to frmMain.lvDXDisplay.Columns.Count - 1 do
    begin
      WriteInteger('WindowSettings', 'DXDCol' + IntToStr(i) + 'Width',
        frmMain.lvDXDisplay.Columns.Items[i].Width);
    end;
    //dx terminal settings
    WriteBool('DXTerminalSettings', 'StartMaximized',
      (frmDXTerminal.WindowState = wsMaximized));
    WriteInteger('DXTerminalSettings', 'Top', frmDXTerminal.Top);
    WriteInteger('DXTerminalSettings', 'Left', frmDXTerminal.Left);
    WriteInteger('DXTerminalSettings', 'Height', frmDXTerminal.Height);
    WriteInteger('DXTerminalSettings', 'Width', frmDXTerminal.Width);
    Free;
  end;
end;

function TfrmOptions.GetDXClusterHostName: string;
var
  LeftIndex, RightIndex: Integer;
  Data: string;
begin
  Data := frmMain.gbDXDisplay.Caption;
  LeftIndex := Data.IndexOf('[', 0);
  RightIndex := Data.LastIndexOf(']', Data.Length - 1);
  { Trim by 2 on both sides to strip the whitespace off }
  Result := Data.Substring(LeftIndex + 2, RightIndex - LeftIndex - 2);
end;

procedure TfrmOptions.WriteConfig;
var
  cIni: TIniFile;
begin
  cIni := TIniFile.Create(ChangeFileExt(Application.Exename, '.ini'));
  with cIni do
  begin
    //dx cluster settings
    WriteBool('WindowSettings', 'DXCluster', cbEnableDXCluster.Checked);
    WriteString('DXCluster', 'Name', GetDXClusterHostName);
    WriteString('DXCluster', 'Host', frmMain.DXHost);
    WriteInteger('DXCluster', 'Port', frmMain.DXPort);
    // wsjt-x settings
    WriteBool('WSJTXQSOListenerSettings', 'QSOListenerEnabled', cbEnableQSOListener.Checked);
    WriteString('WSJTXQSOListenerSettings', 'UDPServerIP', eUDPServerIP.Text);
    WriteString('WSJTXQSOListenerSettings', 'UDPServerPort', eUDPServerPort.Text);
    //main form settings
    WriteInteger('DXTermianlSettings', 'BackColor', frmDXTerminal.mmTerminal.Color);
    WriteInteger('DXTermianlSettings', 'TextColor', frmDXTerminal.mmTerminal.Font.Color);
    WriteBool('DXTerminalSettings', 'BoldText', cbTerminalTextBold.Checked);
    //autosave settings
    WriteBool('AutoSaveSettings', 'AutoSaveEnabled', frmMain.SaveTimer.Enabled);
    WriteInteger('AutoSaveSettings', 'AutoSaveInterval', frmMain.SaveTimer.Interval);
    //country file settings
    WriteString('DXCC', 'CountryFileURL', eCountryFileURL.Text);
    WriteString('DXCC', 'CountryFilePath', eCountryFilePath.Text);
    //qrz login
    WriteString('QRZ', 'Username', eQRZUsername.Text);
    WriteString('QRZ', 'Password', eQRZPassword.Text);
    // log file path
    WriteString('WindowSettings', 'LogFilePath', eLogFilePath.Text);
    // log auto-scroll
    if Assigned(LogForm) then
      WriteBool('WindowSettings', 'LogAutoScroll', LogForm.pmlAutoScroll.Checked);
    Free;
  end;
end;

end.
