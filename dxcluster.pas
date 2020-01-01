unit dxcluster;

{$mode objfpc}{$H+}

interface

uses
  LCLIntf, LCLType, SysUtils, Variants, Classes, Graphics, Controls,
  Forms, Dialogs, ComCtrls, StdCtrls, Buttons;

type

  { TfrmDXClusterSetup }

  TfrmDXClusterSetup = class(TForm)
    gbRemoteHost: TGroupBox;
    lblHostAddress: TLabel;
    lblPort: TLabel;
    eHost: TEdit;
    ePort: TEdit;
    gbHostList: TGroupBox;
    lvHosts: TListView;
    eName: TEdit;
    lblHostName: TLabel;
    sbAddHost: TSpeedButton;
    sbClearHost: TSpeedButton;
    sbUseSelectedHost: TSpeedButton;
    sbCancel: TSpeedButton;
    sbDeleteHost: TSpeedButton;
    procedure LoadData(FileName: TFileName; Columns: Integer; lvName: TListView);
    procedure SaveData(FileName: TFileName; lvName: TListView);
    procedure UseHost(const HostName, HostAddr: string; Port: Integer);
    procedure sbCancelClick(Sender: TObject);
    procedure sbClearHostClick(Sender: TObject);
    procedure sbAddHostClick(Sender: TObject);
    procedure sbUseSelectedHostClick(Sender: TObject);
    procedure sbDeleteHostClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormActivate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmDXClusterSetup: TfrmDXClusterSetup;

implementation

uses StrUtils, main, options;

{$R *.lfm}

procedure TfrmDXClusterSetup.FormActivate(Sender: TObject);
begin
  LastFocusedForm := frmDXClusterSetup;
end;

procedure TfrmDXClusterSetup.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  SaveData('hosts.dat', lvHosts);
end;

procedure TfrmDXClusterSetup.FormShow(Sender: TObject);
begin
  lvHosts.Clear;
  LoadData('hosts.dat', 2, lvHosts);
end;

procedure TfrmDXClusterSetup.SaveData(FileName: TFileName; lvName: TListView);
var
  x, y: Integer;
  tmp: TStringList;
  s: string;
begin
  tmp := TStringList.Create;
  tmp.Clear;
  for y := 0 to lvName.Items.Count - 1 do
  begin
    s := lvName.Items.Item[y].Caption;
    for x := 0 to lvName.Items.Item[y].SubItems.Count - 1 do
    begin
      s := s + ';';
      s := s + lvName.Items.Item[y].SubItems.Strings[x];
    end;
    s := s + ';';
    tmp.Add(s);
  end;
  tmp.SaveToFile(FileName);
  tmp.Free;
end;

procedure TfrmDXClusterSetup.LoadData(FileName: TFileName; Columns: Integer;
  lvName: TListView);
var
  line: string;
  x, y: Integer;
  tmp: TStringList;
  tli: TListItem;
begin
  if FileExists(FileName) then
  begin
    tmp := TStringList.Create;
    tmp.Clear;
    tmp.LoadFromFile(FileName);

    for y := 0 to tmp.Count - 1 do
    begin
      line := tmp.Strings[y];
      tli := lvName.Items.Add;
      tli.Caption := ExtractDelimited(1, line, [';']);
      for x := 1 to Columns do
      begin
        tli.SubItems.Add(ExtractDelimited(x + 1, line, [';']));
      end;
    end;

    tmp.Free;
  end;
end;

procedure TfrmDXClusterSetup.UseHost(const HostName, HostAddr: string; Port: Integer);
begin
  frmMain.idTelnet.Host := HostAddr;
  frmMain.idTelnet.Port := Port;
  frmMain.gbDXDisplay.Caption :=
    'DX Display - Selected host: [ ' + HostName + ' ] - Disconnected.';
end;

procedure TfrmDXClusterSetup.sbAddHostClick(Sender: TObject);
var
  li: TListItem;
begin
  li := lvHosts.Items.Add;
  li.Caption := eName.Text;
  li.SubItems.Add(eHost.Text);
  li.SubItems.Add(ePort.Text);
  sbClearHost.Click;
end;

procedure TfrmDXClusterSetup.sbCancelClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmDXClusterSetup.sbClearHostClick(Sender: TObject);
begin
  eHost.Clear;
  ePort.Clear;
  eName.Clear;
end;

procedure TfrmDXClusterSetup.sbDeleteHostClick(Sender: TObject);
begin
  if lvHosts.SelCount > 0 then
    lvHosts.Items.Delete(lvHosts.Selected.Index);
end;

procedure TfrmDXClusterSetup.sbUseSelectedHostClick(Sender: TObject);
begin
  if lvHosts.SelCount > 0 then
  begin
    UseHost(lvHosts.Selected.Caption,
      lvHosts.Selected.SubItems.Strings[0],
      StrToIntDef(lvHosts.Selected.SubItems.Strings[1], 0));
    frmOptions.WriteConfig;
    Close;
  end;
end;

end.
