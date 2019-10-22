unit options;

{$MODE Delphi}

interface

uses
  LCLIntf, LCLType, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, Buttons, ColorBox, IniFiles;

type

  { TfrmOptions }

  TfrmOptions = class(TForm)
    eQRZUsername: TEdit;
    eQRZPassword: TEdit;
    gbAutoSaveOptions: TGroupBox;
    cbEnableAutoSave: TCheckBox;
    cbTimerInterval: TComboBox;
    gbQRZAuth: TGroupBox;
    lblAutoSaveT1: TLabel;
    lblAutoSaveT2: TLabel;
    gbDXClusterOptions: TGroupBox;
    cbEnableDXCluster: TCheckBox;
    gbTerminalAppearance: TGroupBox;
    lblTerminalBackColor: TLabel;
    cbTerminalBackColor: TColorBox;
    cbTerminalTextColor: TColorBox;
    lblTerminalTextColor: TLabel;
    sbOptionsSave: TSpeedButton;
    sbOptionsCancel: TSpeedButton;
    cbTerminalTextBold: TCheckBox;
    procedure ReadConfig;
    procedure WriteConfig;
    procedure WriteWindowSettings;
    procedure sbOptionsCancelClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure sbOptionsSaveClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmOptions: TfrmOptions;

implementation

uses dxterminal, main;

{$R *.lfm}

procedure TfrmOptions.FormActivate(Sender: TObject);
begin
  LastFocusedForm:=frmOptions;
end;

procedure TfrmOptions.FormShow(Sender: TObject);
begin
  //dxcluster settings
  cbEnableDXCluster.Checked:=frmMain.pmtDXCluster.Checked;
  //dx terminal settings
  cbTerminalBackColor.Selected:=frmDXTerminal.mmTerminal.Color;
  cbTerminalTextColor.Selected:=frmDXTerminal.mmTerminal.Font.Color;
  //autosave settings
  cbEnableAutoSave.Checked:=frmMain.SaveTimer.Enabled;
  cbTimerInterval.Text:=IntToStr(frmMain.SaveTimer.Interval div 1000);
end;

procedure TfrmOptions.ReadConfig;
var cIni:TIniFile;
begin
  cIni:=TIniFile.Create(ChangeFileExt(Application.Exename,'.ini'));
  with cIni do begin
    //main form settings
    frmMain.pmtDXCluster.Checked:=ReadBool('WindowSettings','DXCluster',False);
    frmMain.ShowDXCluster(frmMain.pmtDXCluster.Checked);
    if ReadBool('WindowSettings','StartMaximized',False) then frmMain.WindowState:=wsMaximized
    else begin
      frmMain.WindowState:=wsNormal;
      frmMain.Top:=ReadInteger('WindowSettings','Top',frmMain.Top);
      frmMain.Left:=ReadInteger('WindowSettings','Left',frmMain.Left);
      frmMain.Height:=ReadInteger('WindowSettings','Height',frmMain.Height);
      frmMain.Width:=ReadInteger('WindowSettings','Width',frmMain.Width);
    end;
    //logwin column widths
    frmMain.lvList.Columns.Items[0].Width:=ReadInteger('WindowSettings','LogCol0Width',frmMain.lvList.Columns.Items[0].Width);
    frmMain.lvList.Columns.Items[1].Width:=ReadInteger('WindowSettings','LogCol1Width',frmMain.lvList.Columns.Items[1].Width);
    frmMain.lvList.Columns.Items[2].Width:=ReadInteger('WindowSettings','LogCol2Width',frmMain.lvList.Columns.Items[2].Width);
    frmMain.lvList.Columns.Items[3].Width:=ReadInteger('WindowSettings','LogCol3Width',frmMain.lvList.Columns.Items[3].Width);
    frmMain.lvList.Columns.Items[4].Width:=ReadInteger('WindowSettings','LogCol4Width',frmMain.lvList.Columns.Items[4].Width);
    frmMain.lvList.Columns.Items[5].Width:=ReadInteger('WindowSettings','LogCol5Width',frmMain.lvList.Columns.Items[5].Width);
    frmMain.lvList.Columns.Items[6].Width:=ReadInteger('WindowSettings','LogCol6Width',frmMain.lvList.Columns.Items[6].Width);
    frmMain.lvList.Columns.Items[7].Width:=ReadInteger('WindowSettings','LogCol7Width',frmMain.lvList.Columns.Items[7].Width);
    frmMain.lvList.Columns.Items[8].Width:=ReadInteger('WindowSettings','LogCol8Width',frmMain.lvList.Columns.Items[8].Width);
    frmMain.lvList.Columns.Items[9].Width:=ReadInteger('WindowSettings','LogCol9Width',frmMain.lvList.Columns.Items[9].Width);
    frmMain.lvList.Columns.Items[10].Width:=ReadInteger('WindowSettings','LogCol10Width',frmMain.lvList.Columns.Items[10].Width);
    frmMain.lvList.Columns.Items[11].Width:=ReadInteger('WindowSettings','LogCol11Width',frmMain.lvList.Columns.Items[11].Width);
    frmMain.lvList.Columns.Items[12].Width:=ReadInteger('WindowSettings','LogCol12Width',frmMain.lvList.Columns.Items[12].Width);
    //dxdisplay column widths
    frmMain.lvDXDisplay.Columns.Items[0].Width:=ReadInteger('WindowSettings','DXDCol0Width',frmMain.lvDXDisplay.Columns.Items[0].Width);
    frmMain.lvDXDisplay.Columns.Items[1].Width:=ReadInteger('WindowSettings','DXDCol1Width',frmMain.lvDXDisplay.Columns.Items[1].Width);
    frmMain.lvDXDisplay.Columns.Items[2].Width:=ReadInteger('WindowSettings','DXDCol2Width',frmMain.lvDXDisplay.Columns.Items[2].Width);
    frmMain.lvDXDisplay.Columns.Items[3].Width:=ReadInteger('WindowSettings','DXDCol3Width',frmMain.lvDXDisplay.Columns.Items[3].Width);
    frmMain.lvDXDisplay.Columns.Items[4].Width:=ReadInteger('WindowSettings','DXDCol4Width',frmMain.lvDXDisplay.Columns.Items[4].Width);
    //dx terminal settings
    if ReadBool('DXTerminalSettings','StartMaximized',False) then frmDXTerminal.WindowState:=wsMaximized
    else begin
      frmDXTerminal.WindowState:=wsNormal;
      frmDXTerminal.Top:=ReadInteger('DXTerminalSettings','Top',frmDXTerminal.Top);
      frmDXTerminal.Left:=ReadInteger('DXTerminalSettings','Left',frmDXTerminal.Left);
      frmDXTerminal.Height:=ReadInteger('DXTerminalSettings','Height',frmDXTerminal.Height);
      frmDXTerminal.Width:=ReadInteger('DXTerminalSettings','Width',frmDXTerminal.Width);
    end;
    frmDXTerminal.mmTerminal.Color:=ReadInteger('DXTermianlSettings','BackColor',frmDXTerminal.mmTerminal.Color);
    frmDXTerminal.mmTerminal.Font.Color:=ReadInteger('DXTermianlSettings','TextColor',frmDXTerminal.mmTerminal.Font.Color);
    frmDXTerminal.eCommand.Color:=frmDXTerminal.mmTerminal.Color;
    frmDXTerminal.eCommand.Font.Color:=frmDXTerminal.mmTerminal.Font.Color;
    if ReadBool('DXTerminalSettings','BoldText',False) then begin
      frmDXTerminal.mmTerminal.Font.Style:=frmDXTerminal.mmTerminal.Font.Style+[fsBold];
      frmDXTerminal.eCommand.Font.Style:=frmDXTerminal.eCommand.Font.Style+[fsBold];
      cbTerminalTextBold.Checked:=True;
    end else begin
      frmDXTerminal.mmTerminal.Font.Style:=frmDXTerminal.mmTerminal.Font.Style-[fsBold];
      frmDXTerminal.eCommand.Font.Style:=frmDXTerminal.eCommand.Font.Style-[fsBold];
      cbTerminalTextBold.Checked:=False;
    end;
    //autosave settings
    frmMain.SaveTimer.Enabled:=ReadBool('AutoSaveSettings','AutoSaveEnabled',False);
    frmMain.SaveTimer.Interval:=ReadInteger('AutoSaveSettings','AutoSaveInterval',frmMain.SaveTimer.Interval);
    //qrz.com login
    eQRZUsername.Text:=ReadString('QRZ','Username','');
    eQRZPassword.Text:=ReadString('QRZ','Password','');
    frmMain.sbQRZ.Enabled:=not(eQRZUsername.Text = '') and not(eQRZPassword.Text = '');
    Free;
  end;
end;

procedure TfrmOptions.sbOptionsCancelClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmOptions.sbOptionsSaveClick(Sender: TObject);
begin
  //dxcluster settings
  frmMain.pmtDXCluster.Checked:=cbEnableDXCluster.Checked;
  frmMain.ShowDXCluster(frmMain.pmtDXCluster.Checked);
  //dx terminal settings
  frmDXTerminal.mmTerminal.Color:=cbTerminalBackColor.Selected;
  frmDXTerminal.mmTerminal.Font.Color:=cbTerminalTextColor.Selected;
  frmDXTerminal.eCommand.Color:=frmDXTerminal.mmTerminal.Color;
  frmDXTerminal.eCommand.Font.Color:=frmDXTerminal.mmTerminal.Font.Color;
  if cbTerminalTextBold.Checked then begin
    frmDXTerminal.mmTerminal.Font.Style:=frmDXTerminal.mmTerminal.Font.Style+[fsBold];
    frmDXTerminal.eCommand.Font.Style:=frmDXTerminal.eCommand.Font.Style+[fsBold];
  end else begin
    frmDXTerminal.mmTerminal.Font.Style:=frmDXTerminal.mmTerminal.Font.Style-[fsBold];
    frmDXTerminal.eCommand.Font.Style:=frmDXTerminal.eCommand.Font.Style-[fsBold];
  end;
  //autosave settings
  frmMain.SaveTimer.Enabled:=cbEnableAutoSave.Checked;
  frmMain.SaveTimer.Interval:=StrToInt(cbTimerInterval.Text)*1000;
  frmMain.sbQRZ.Enabled:=not(eQRZUsername.Text = '') and not(eQRZPassword.Text = '');
  WriteConfig;
  Close;
end;

procedure TfrmOptions.WriteWindowSettings;
var cIni:TIniFile;
    Maximized:Boolean;
begin
  cIni:=TIniFile.Create(ChangeFileExt(Application.Exename,'.ini'));
  with cIni do begin
    Maximized:=False;
    if frmMain.WindowState=wsMaximized then Maximized:=True;
    WriteBool('WindowSettings','StartMaximized',Maximized);
    WriteInteger('WindowSettings','Top',frmMain.Top);
    WriteInteger('WindowSettings','Left',frmMain.Left);
    WriteInteger('WindowSettings','Height',frmMain.Height);
    WriteInteger('WindowSettings','Width',frmMain.Width);
    WriteInteger('WindowSettings','LogCol0Width',frmMain.lvList.Columns.Items[0].Width);
    WriteInteger('WindowSettings','LogCol1Width',frmMain.lvList.Columns.Items[1].Width);
    WriteInteger('WindowSettings','LogCol2Width',frmMain.lvList.Columns.Items[2].Width);
    WriteInteger('WindowSettings','LogCol3Width',frmMain.lvList.Columns.Items[3].Width);
    WriteInteger('WindowSettings','LogCol4Width',frmMain.lvList.Columns.Items[4].Width);
    WriteInteger('WindowSettings','LogCol5Width',frmMain.lvList.Columns.Items[5].Width);
    WriteInteger('WindowSettings','LogCol6Width',frmMain.lvList.Columns.Items[6].Width);
    WriteInteger('WindowSettings','LogCol7Width',frmMain.lvList.Columns.Items[7].Width);
    WriteInteger('WindowSettings','LogCol8Width',frmMain.lvList.Columns.Items[8].Width);
    WriteInteger('WindowSettings','LogCol9Width',frmMain.lvList.Columns.Items[9].Width);
    WriteInteger('WindowSettings','LogCol10Width',frmMain.lvList.Columns.Items[10].Width);
    WriteInteger('WindowSettings','LogCol11Width',frmMain.lvList.Columns.Items[11].Width);
    WriteInteger('WindowSettings','LogCol12Width',frmMain.lvList.Columns.Items[12].Width);

    WriteBool('WindowSettings','DXCluster',frmMain.pmtDXCluster.Checked);
    WriteInteger('WindowSettings','DXDCol0Width',frmMain.lvDXDisplay.Columns.Items[0].Width);
    WriteInteger('WindowSettings','DXDCol1Width',frmMain.lvDXDisplay.Columns.Items[1].Width);
    WriteInteger('WindowSettings','DXDCol2Width',frmMain.lvDXDisplay.Columns.Items[2].Width);
    WriteInteger('WindowSettings','DXDCol3Width',frmMain.lvDXDisplay.Columns.Items[3].Width);
    WriteInteger('WindowSettings','DXDCol4Width',frmMain.lvDXDisplay.Columns.Items[4].Width);
    //dx terminal settings
    Maximized:=False;
    if frmDXTerminal.WindowState=wsMaximized then Maximized:=True;
    WriteBool('DXTerminalSettings','StartMaximized',Maximized);
    WriteInteger('DXTerminalSettings','Top',frmDXTerminal.Top);
    WriteInteger('DXTerminalSettings','Left',frmDXTerminal.Left);
    WriteInteger('DXTerminalSettings','Height',frmDXTerminal.Height);
    WriteInteger('DXTerminalSettings','Width',frmDXTerminal.Width);
    Free;
  end;
end;


procedure TfrmOptions.WriteConfig;
var cIni:TIniFile;
begin
  cIni:=TIniFile.Create(ChangeFileExt(Application.Exename,'.ini'));
  with cIni do begin
    //dx cluster settings
    WriteBool('WindowSettings','DXCluster',cbEnableDXCluster.Checked);
    //main form settings
    WriteInteger('DXTermianlSettings','BackColor',frmDXTerminal.mmTerminal.Color);
    WriteInteger('DXTermianlSettings','TextColor',frmDXTerminal.mmTerminal.Font.Color);
    WriteBool('DXTerminalSettings','BoldText',cbTerminalTextBold.Checked);
    //autosave settings
    WriteBool('AutoSaveSettings','AutoSaveEnabled',frmMain.SaveTimer.Enabled);
    WriteInteger('AutoSaveSettings','AutoSaveInterval',frmMain.SaveTimer.Interval);
    //qrz login
    WriteString('QRZ','Username',eQRZUsername.Text);
    WriteString('QRZ','Password',eQRZPassword.Text);
    Free;
  end;
end;

end.
