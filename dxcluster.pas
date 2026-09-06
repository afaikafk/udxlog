unit DXCluster;

{$mode objfpc}{$H+}

interface

uses
  LCLIntf, LCLType, SysUtils, Variants, Classes, Graphics, Controls,
  Forms, Dialogs, ComCtrls, StdCtrls, Buttons, IdTelnet, IdGlobal, LoggedThread, SysLog;

type
  TDXDataEvent = procedure(const AText: string) of object;

  TDXClusterThread = class(TLoggedThread)
  private
    FIdTelnet: TIdTelnet;
    FHost: string;
    FPort: Integer;
    FConnected: Boolean;
    FPendingData: string;
    FErrorMsg: string;

    FOnConnected: TNotifyEvent;
    FOnDisconnected: TNotifyEvent;
    FOnDataReceived: TDXDataEvent;
    FOnError: TGetStrProc;

    { logging handled by TLoggedThread }
    procedure TelnetDataAvailable(Sender: TIdTelnet; const Buffer: TIdBytes);
    procedure DoConnected;
    procedure DoDisconnected;
    procedure DoDataReceived;
    procedure DoError;
  protected
    procedure Execute; override;
  public
    constructor Create(const AHost: string; APort: Integer);
    procedure SendData(const AData: string);
    procedure Disconnect;

    property Host: string read FHost;
    property Port: Integer read FPort;
    property Connected: Boolean read FConnected;
    property OnConnected: TNotifyEvent read FOnConnected write FOnConnected;
    property OnDisconnected: TNotifyEvent read FOnDisconnected write FOnDisconnected;
    property OnDataReceived: TDXDataEvent read FOnDataReceived write FOnDataReceived;
    property OnError: TGetStrProc read FOnError write FOnError;
  end;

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

constructor TDXClusterThread.Create(const AHost: string; APort: Integer);
begin
  inherited Create(True);
  FHost := AHost;
  FPort := APort;
  FreeOnTerminate := False;
end;

procedure TDXClusterThread.TelnetDataAvailable(Sender: TIdTelnet; const Buffer: TIdBytes);
begin
  FPendingData := BytesToString(Buffer);
  Synchronize(@DoDataReceived);
end;

procedure TDXClusterThread.SendData(const AData: string);
begin
  if Assigned(FIdTelnet) and FIdTelnet.Connected then
    FIdTelnet.SendString(AData);
end;

procedure TDXClusterThread.Disconnect;
begin
  Terminate;
  if Assigned(FIdTelnet) and FIdTelnet.Connected then
    FIdTelnet.Disconnect;
end;

procedure TDXClusterThread.DoConnected;
begin
  Log(lsInfo, Format('DXCluster connected to %s:%d', [FHost, FPort]));
  if Assigned(FOnConnected) then FOnConnected(Self);
end;

procedure TDXClusterThread.DoDisconnected;
begin
  Log(lsInfo, Format('DXCluster disconnected from %s:%d', [FHost, FPort]));
  if Assigned(FOnDisconnected) then FOnDisconnected(Self);
end;

procedure TDXClusterThread.DoDataReceived;
begin
  Log(lsInfo, 'DXCluster data received: ' + Copy(FPendingData, 1, 200));
  if Assigned(FOnDataReceived) then FOnDataReceived(FPendingData);
end;

procedure TDXClusterThread.DoError;
begin
  Log(lsError, 'DXCluster error: ' + FErrorMsg);
  if Assigned(FOnError) then FOnError(FErrorMsg);
end;

procedure TDXClusterThread.Execute;
begin
  try
    FIdTelnet := TIdTelnet.Create(nil);
    try
      FIdTelnet.Host := FHost;
      FIdTelnet.Port := FPort;
      FIdTelnet.OnDataAvailable := @TelnetDataAvailable;

      try
        LogFromThread(lsInfo, Format('Attempting DX Cluster connection to %s:%d', [FHost, FPort]));

        FIdTelnet.Connect;
        FConnected := True;
        Synchronize(@DoConnected);

        while not Terminated and FIdTelnet.Connected do
          Sleep(50);

      except
        on E: Exception do
        begin
          FErrorMsg := E.Message;
          Synchronize(@DoError);
        end;
      end;

    finally
      FConnected := False;
      if Assigned(FIdTelnet) and FIdTelnet.Connected then
        FIdTelnet.Disconnect;

      if Assigned(FIdTelnet) then
      begin
        FIdTelnet.Free;
        FIdTelnet := nil;
      end;
      LogFromThread(lsInfo, Format('DX Cluster disconnected from %s:%d', [FHost, FPort]));
      Synchronize(@DoDisconnected);
    end;
  except
    on E: Exception do
    begin
      LogFromThread(lsError, Format('DXCluster thread exception: %s: %s', [E.ClassName, E.Message]));
    end;
  end;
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
  frmMain.DXHost := HostAddr;
  frmMain.DXPort := Port;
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
