unit main;

{$mode objfpc}{$H+}

interface

uses
  LCLIntf, LCLType, Messages, SysUtils, Variants, Classes, Graphics, Controls,
  Forms, Dialogs, Menus, ExtCtrls, ComCtrls, StdCtrls, Buttons,
  PairSplitter, StrUtils, fileutil, DXDataSQLite, DXCluster, WSJTXListener, WSJTXParser, SysLog;

type

  { TfrmMain }

  TfrmMain = class(TForm)
    cbFilterByQSLReceived: TCheckBox;
    cbFilterByQSLSent: TCheckBox;
    eDXCCLookup: TEdit;
    eSearchFor: TEdit;
    gbCustomFilter: TGroupBox;
    lblDXCCLookup: TLabel;
    mComment: TMemo;
    N6: TMenuItem;
    pmdxcQRZLookup: TMenuItem;
    pmdxcFillQuickInput: TMenuItem;
    pmdxcSelected: TMenuItem;
    mmMain: TMainMenu;
    pmtStatistics: TMenuItem;
    pSendDXSpot: TPanel;
    psMainAreaSplitter: TPairSplitter;
    pssDXLog: TPairSplitterSide;
    pssDXCluster: TPairSplitterSide;
    pmTools: TPopupMenu;
    pTBar: TPanel;
    mmFile: TMenuItem;
    mmAbout: TMenuItem;
    mmExit: TMenuItem;
    gbOpen: TGroupBox;
    cbOpen: TComboBox;
    rbFilterByCallsign: TRadioButton;
    rbFilterByName: TRadioButton;
    rbFilterByQTH: TRadioButton;
    rbFilterByComment: TRadioButton;
    sbOpen: TSpeedButton;
    lblItemCount: TLabel;
    stItemCount: TStaticText;
    sbSave: TSpeedButton;
    gbQSLFilter: TGroupBox;
    gbDetails: TGroupBox;
    lvList: TListView;
    stSplit1: TStaticText;
    sbAdd: TSpeedButton;
    sbDelete: TSpeedButton;
    sbQSLs: TSpeedButton;
    stSplit2: TStaticText;
    eCallsign: TEdit;
    sbQSLns: TSpeedButton;
    sbQSLr: TSpeedButton;
    sbQSLnr: TSpeedButton;
    sbQRZ: TSpeedButton;
    stSplit3: TStaticText;
    sbTools: TSpeedButton;
    sbNew: TSpeedButton;
    gbQuickInput: TGroupBox;
    eQICallsign: TEdit;
    cbQIMHz: TComboBox;
    cbQIMode: TComboBox;
    gbDXCC: TGroupBox;
    lvDXCC: TListView;
    lblCallsign: TLabel;
    lblMHz: TLabel;
    lblMode: TLabel;
    eQIRSTs: TEdit;
    lblRSTs: TLabel;
    eQIRSTr: TEdit;
    lblRSTr: TLabel;
    sbInput: TSpeedButton;
    pmtExport: TMenuItem;
    pmtSelectAll: TMenuItem;
    pmtEPS: TMenuItem;
    pmtEADIF: TMenuItem;
    pmtImport: TMenuItem;
    pmtIADIF: TMenuItem;
    N1: TMenuItem;
    N2: TMenuItem;
    sbExpandDXCC: TSpeedButton;
    pmtDXCluster: TMenuItem;
    pmtLogger: TMenuItem;
    gbDXDisplay: TGroupBox;
    gbSendDXSpot: TGroupBox;
    lvDXDisplay: TListView;
    lblSpotFreq: TLabel;
    lblSpotDX: TLabel;
    lbxSpotComment: TLabel;
    eSpotFreq: TEdit;
    eSpotDX: TEdit;
    eSpotComment: TEdit;
    sbDXSend: TSpeedButton;
    sbDXClear: TSpeedButton;
    pmtNewSpot: TMenuItem;
    pmDXCluster: TPopupMenu;
    pmdxcTelnetSetup: TMenuItem;
    pmdxcDisconnect: TMenuItem;
    N3: TMenuItem;
    pmdxcConnect: TMenuItem;
    N4: TMenuItem;
    pmdxcShowTerminal: TMenuItem;
    N5: TMenuItem;
    pmtDownloadDXCCFile: TMenuItem;
    SaveTimer: TTimer;
    pmtOptions: TMenuItem;
    pmtSaveWindowSettings: TMenuItem;
    procedure cbFilterByCallsignChange(Sender: TObject);
    procedure cbFilterByCommentChange(Sender: TObject);
    procedure cbFilterByNameChange(Sender: TObject);
    procedure cbFilterByQSLReceivedChange(Sender: TObject);
    procedure cbFilterByQSLSentChange(Sender: TObject);
    procedure cbFilterByQTHChange(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormCreate(Sender: TObject);
    procedure ApplicationException(Sender: TObject; E: Exception);
    procedure FormDestroy(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure cbOpenChange(Sender: TObject);
    procedure eDXCCLookupChange(Sender: TObject);
    procedure eQICallsignChange(Sender: TObject);
    procedure eQICallsignKeyPress(Sender: TObject; var Key: Char);
    procedure eSearchForChange(Sender: TObject);
    procedure lvListColumnClick(Sender: TObject; Column: TListColumn);
    procedure lvListData(Sender: TObject; Item: TListItem);
    procedure lvListDblClick(Sender: TObject);
    procedure lvListSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure mmAboutClick(Sender: TObject);
    procedure mmExitClick(Sender: TObject);
    procedure pmdxcFillQuickInputClick(Sender: TObject);
    procedure pmDXClusterPopup(Sender: TObject);
    procedure pmdxcQRZLookupClick(Sender: TObject);
    procedure pmtDownloadDXCCFileClick(Sender: TObject);
    procedure pmtDXClusterClick(Sender: TObject);
    procedure pmtLoggerClick(Sender: TObject);
    procedure pmtStatisticsClick(Sender: TObject);
    procedure pmtEADIFClick(Sender: TObject);
    procedure pmtEPSClick(Sender: TObject);
    procedure pmtIADIFClick(Sender: TObject);
    procedure pmtNewSpotClick(Sender: TObject);
    procedure pmtOptionsClick(Sender: TObject);
    procedure pmtSaveWindowSettingsClick(Sender: TObject);
    procedure pmtSelectAllClick(Sender: TObject);
    procedure pmdxcConnectClick(Sender: TObject);
    procedure pmdxcDisconnectClick(Sender: TObject);
    procedure pmdxcShowTerminalClick(Sender: TObject);
    procedure pmdxcTelnetSetupClick(Sender: TObject);
    procedure rgDisplaySelectionChanged(Sender: TObject);
    procedure sbAddClick(Sender: TObject);
    procedure sbDeleteClick(Sender: TObject);
    procedure sbDXClearClick(Sender: TObject);
    procedure sbDXSendClick(Sender: TObject);
    procedure sbExpandDXCCClick(Sender: TObject);
    procedure sbInputClick(Sender: TObject);
    procedure sbNewClick(Sender: TObject);
    procedure sbOpenClick(Sender: TObject);
    procedure sbQRZClick(Sender: TObject);
    procedure sbQSLsClick(Sender: TObject);
    procedure sbQSLnsClick(Sender: TObject);
    procedure sbQSLrClick(Sender: TObject);
    procedure sbQSLnrClick(Sender: TObject);
    procedure sbSaveClick(Sender: TObject);
    procedure sbToolsClick(Sender: TObject);
    procedure SaveTimerTimer(Sender: TObject);

  public
    procedure ShowDXCluster(DXWindowVisible: Boolean);
    procedure SendDXClusterCommand(const ACmd: string);
    procedure WSJTXListenerStart(IP: string; Port: Integer);
    procedure WSJTXListenerStop;

  private
    procedure LockDatabaseUI(Locked: Boolean);
    procedure LoadDatabaseList;
    procedure SelectDatabase(Path: TFileName);
    procedure LoadDataSet;
    procedure ResetFilters;
    procedure ResetQuickInput;
    procedure FillQuickInputWithLastEntry;
    procedure AddFromQuickInput;
    procedure FindDuplicates(Callsign: string);
    procedure UpdateItemCount;
    procedure UpdateQSLReceived(Received: Boolean);
    procedure UpdateQSLSent(Sent: Boolean);
    function AskToSaveDatabase: TModalResult;
    procedure DXThreadConnected(Sender: TObject);
    procedure DXThreadDisconnected(Sender: TObject);
    procedure DXThreadDataReceived(const AText: string);
    procedure DXThreadError(const AError: string);
    procedure WSJTXListenerOnPacket(Sender: TObject; MsgType: Cardinal; const ClientID: String; const PacketData: TBytes);

  private
    FDatabase: TDXDatabase;
    FCurrentDataSet: TDXDataSet;
    FLastFoundIndex: SizeInt;
    FDXThread: TDXClusterThread;
    FDXHost: string;
    FDXPort: Integer;
    FWSJTXListenerThread: TWSJTXListenerThread;

  public
    property DXHost: string read FDXHost write FDXHost;
    property DXPort: Integer read FDXPort write FDXPort;

  end;

const
  ProdName: string = 'uDXLogger';
  ProdVer: string = '1.3.1';

var
  frmMain: TfrmMain;

implementation

uses LazSysUtils, add, saveas, qrz, about, exporter, adif, dxcc,
  dxterminal, functions, options, Statistics;

{$R *.lfm}

procedure TfrmMain.LockDatabaseUI(Locked: Boolean);
begin
  sbInput.Enabled := not (Locked);
  lvList.Enabled := not (Locked);
  gbQSLFilter.Enabled := not (Locked);
  gbCustomFilter.Enabled := not (Locked);
  sbSave.Enabled := not (Locked);
  sbAdd.Enabled := not (Locked);
  sbDelete.Enabled := not (Locked);
  sbQSLs.Enabled := not (Locked);
  sbQSLns.Enabled := not (Locked);
  sbQSLr.Enabled := not (Locked);
  sbQSLnr.Enabled := not (Locked);
  sbQRZ.Enabled := not (Locked);
  pmtExport.Enabled := not (Locked);
  pmtImport.Enabled := not (Locked);
  pmtSelectAll.Enabled := not (Locked);
  pmtNewSpot.Enabled := not (Locked);
end;

procedure TfrmMain.LoadDatabaseList;
var
  Pattern: string;
  Match: TSearchRec;
begin
  Pattern := '';
  GetDir(0, Pattern);
  Pattern := Pattern + '\*.sqlite';
  cbOpen.Clear;
  if FindFirst(Pattern, faAnyFile, Match) = 0 then
  begin
    repeat
      cbOpen.Items.Add(Match.Name);
    until FindNext(Match) <> 0;
    FindClose(Match);
    cbOpen.ItemIndex := 0;
  end;
end;

procedure TfrmMain.SelectDatabase(Path: TFileName);
var
  Index: Integer;
begin
  for Index := 0 to cbOpen.Items.Count - 1 do
  begin
    if cbOpen.Items[Index] = Path then
    begin
      cbOpen.ItemIndex := Index;
      Break;
    end;
  end;
end;

procedure TfrmMain.eQICallsignChange(Sender: TObject);
begin
  if eQICallsign.GetTextLen > 1 then
    frmDXCC.FindDXCCInfo(eQICallsign.Text);
end;

procedure TfrmMain.eDXCCLookupChange(Sender: TObject);
begin
  frmDXCC.FindDXCCInfo(eDXCCLookup.Text);
end;

procedure TfrmMain.eQICallsignKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
    sbInput.Click;
end;

procedure TfrmMain.eSearchForChange(Sender: TObject);
begin
  LoadDataSet;
end;

procedure TfrmMain.UpdateItemCount;
begin
  lvList.Items.Count := FCurrentDataSet.Size;
  stItemCount.Caption := IntToStr(FCurrentDataSet.Size);
end;

procedure TfrmMain.mmAboutClick(Sender: TObject);
begin
  frmAbout.ShowModal;
end;

procedure TfrmMain.mmExitClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmMain.pmdxcFillQuickInputClick(Sender: TObject);
begin
  eQICallsign.Text := lvDXDisplay.Selected.SubItems[1];
  cbQIMHz.Text := FloatToStr(StrToFloat(lvDXDisplay.Selected.SubItems[0]) / 1000);
  cbQIMode.SetFocus;
end;

procedure TfrmMain.pmDXClusterPopup(Sender: TObject);
begin
  pmdxcSelected.Enabled := (lvDXDisplay.Selected <> nil);
end;

procedure TfrmMain.pmdxcQRZLookupClick(Sender: TObject);
begin
  frmQRZ.eCallsign.Text := lvDXDisplay.Selected.SubItems[1];
  frmQRZ.Show;
end;

procedure TfrmMain.pmtEADIFClick(Sender: TObject);
var
  SaveDialog: TSaveDialog;
begin
  SaveDialog := TSaveDialog.Create(Self);
  try
    SaveDialog.Title := 'Save';
    SaveDialog.InitialDir := GetCurrentDir;
    SaveDialog.Filter := 'ADIF file|*.adi';
    SaveDialog.DefaultExt := 'adi';
    SaveDialog.FilterIndex := 1;
    SaveDialog.Options := SaveDialog.Options + [ofOverwritePrompt];
    if SaveDialog.Execute then
    begin
      try
        Log(lsInfo, 'Export ADIF to ' + SaveDialog.FileName);
        SaveToADIF(SaveDialog.FileName, FCurrentDataSet, FDatabase.FormatSettings,
          ProdName, ProdVer);
        Log(lsInfo, 'Export ADIF completed');
      except
        on E: Exception do
        begin
          Log(lsError, 'Export ADIF failed: ' + E.Message);
          raise;
        end;
      end;
    end;
  finally
  end;
end;

procedure TfrmMain.pmtEPSClick(Sender: TObject);
begin
  frmEditor.ShowModal;
end;

procedure TfrmMain.SaveTimerTimer(Sender: TObject);
begin
  Log(lsInfo, 'Auto-save triggered');
  sbSave.Click;
end;

procedure TfrmMain.ResetFilters;
begin
  cbFilterByQSLSent.State := cbGrayed;
  cbFilterByQSLReceived.State := cbGrayed;
  eSearchFor.Clear;
  rbFilterByCallsign.Checked := True;
  rbFilterByName.Checked := False;
  rbFilterByQTH.Checked := False;
  rbFilterByComment.Checked := False;
end;

procedure TfrmMain.ResetQuickInput;
begin
  cbQIMHz.Text := '';
  cbQIMode.Text := '';
  eQIRSTs.Text := '599';
  eQIRSTr.Text := '599';
end;

procedure TfrmMain.FillQuickInputWithLastEntry;
begin
  if lvList.Items.Count > 0 then
  begin
    with lvList.Items.Item[lvList.Items.Count - 1].SubItems do
    begin
      cbQIMHz.Text := Strings[2];
      cbQIMode.Text := Strings[3];
      eQIRSTs.Text := Strings[5];
      eQIRSTr.Text := Strings[6];
    end;
  end;
end;

procedure TfrmMain.lvListDblClick(Sender: TObject);
var
  Id: TDXDataRecordId;
  DataRecord, UpdatedRecord: TDXDataRecord;
  ViewNeedsReload: Boolean;
  SearchText: string;
begin
  if lvList.Selected <> nil then
  begin
    Id := FCurrentDataSet.GetId(lvList.Selected.Index);
    DataRecord := FDatabase.Get(Id);
    frmAdd.SetupForModify;
    frmAdd.PopulateFields(DataRecord);
    if frmAdd.ShowModal = mrOk then
    begin
      UpdatedRecord := frmAdd.CollectFields;
      ViewNeedsReload := False;
      case lvList.SortColumn of
        1: ViewNeedsReload := (DataRecord.Date <> UpdatedRecord.Date) or
          (DataRecord.Time <> UpdatedRecord.Time);
        2: ViewNeedsReload := DataRecord.Time <> UpdatedRecord.Time;
        3: ViewNeedsReload := DataRecord.MHz <> UpdatedRecord.MHz;
        4: ViewNeedsReload := DataRecord.Mode <> UpdatedRecord.Mode;
        5: ViewNeedsReload := DataRecord.Callsign <> UpdatedRecord.Callsign;
        6: ViewNeedsReload := DataRecord.RSTs <> UpdatedRecord.RSTs;
        7: ViewNeedsReload := DataRecord.RSTr <> UpdatedRecord.RSTr;
        8: ViewNeedsReload := DataRecord.QSLSent <> UpdatedRecord.QSLSent;
        9: ViewNeedsReload := DataRecord.QSLReceived <> UpdatedRecord.QSLReceived;
        10: ViewNeedsReload := DataRecord.Name <> UpdatedRecord.Name;
        11: ViewNeedsReload := DataRecord.QTH <> UpdatedRecord.QTH;
        12: ViewNeedsReload := DataRecord.Comment <> UpdatedRecord.Comment;
      end;

      if not ViewNeedsReload and
         ((cbFilterByQSLSent.State <> cbGrayed) or
          (cbFilterByQSLReceived.State <> cbGrayed)) then
        ViewNeedsReload := (DataRecord.QSLSent <> UpdatedRecord.QSLSent) or
          (DataRecord.QSLReceived <> UpdatedRecord.QSLReceived);

      SearchText := eSearchFor.Text;
      if not ViewNeedsReload and (SearchText <> '') then
      begin
        if rbFilterByCallsign.Checked then
          ViewNeedsReload := DataRecord.Callsign <> UpdatedRecord.Callsign
        else if rbFilterByName.Checked then
          ViewNeedsReload := DataRecord.Name <> UpdatedRecord.Name
        else if rbFilterByQTH.Checked then
          ViewNeedsReload := DataRecord.QTH <> UpdatedRecord.QTH
        else if rbFilterByComment.Checked then
          ViewNeedsReload := DataRecord.Comment <> UpdatedRecord.Comment;
      end;

      lvList.BeginUpdate;
      try
        FDatabase.Update(Id, UpdatedRecord);
        if ViewNeedsReload then
          LoadDataSet
        else
        begin
          eCallsign.Text := UpdatedRecord.Callsign;
          mComment.Text := UpdatedRecord.Comment;
          frmDXCC.FindDXCCInfo(eCallsign.Text);
        end;
      finally
        lvList.EndUpdate;
      end;
      lvList.Invalidate;
    end;
  end;
end;

procedure TfrmMain.lvListSelectItem(Sender: TObject; Item: TListItem;
  Selected: Boolean);
begin
  if Selected and (Item <> nil) then
  begin
    gbDetails.Caption := 'Details [' + IntToStr(Item.Index + 1) + ']';
    eCallsign.Text := Item.SubItems[4];
    mComment.Text := Item.SubItems[11];
    frmDXCC.FindDXCCInfo(eCallsign.Text);
  end;
end;

procedure TfrmMain.DXThreadConnected(Sender: TObject);
begin
  gbDXDisplay.Caption := StringReplace(gbDXDisplay.Caption, 'Disconnected', 'Connected', []);
  frmDXTerminal.Show;
  if Assigned(FDXThread) then
    Log(lsInfo, Format('DX Cluster connected to %s:%d', [FDXThread.Host, FDXThread.Port]));
end;

procedure TfrmMain.DXThreadDisconnected(Sender: TObject);
begin
  gbDXDisplay.Caption := StringReplace(gbDXDisplay.Caption, 'Connected', 'Disconnected', []);
  if Assigned(FDXThread) then
    Log(lsInfo, Format('DX Cluster disconnected from %s:%d', [FDXThread.Host, FDXThread.Port]));
end;

procedure TfrmMain.DXThreadError(const AError: string);
begin
  ShowMessage(Format('Cannot connect to telnet host: %s:%d (Error: %s)',
    [FDXThread.Host, FDXThread.Port, AError]));
  if Assigned(FDXThread) then
    Log(lsError, Format('DX Cluster error on %s:%d - %s', [FDXThread.Host, FDXThread.Port, AError]));
end;

procedure TfrmMain.DXThreadDataReceived(const AText: string);
const
  CR = #13;
  LF = #10;
var
  Start, Stop: Integer;
  Data: string;
  SavedFocusedControl: TWinControl;
  CommandEditWasActive: Boolean;
  SavedCommandSelStart, SavedCommandSelLength: Integer;
begin
  // Record the exact control currently holding input focus across the entire application
  SavedFocusedControl := Screen.ActiveControl;
  CommandEditWasActive := Assigned(frmDXTerminal) and
    (SavedFocusedControl = frmDXTerminal.eCommand);
  if CommandEditWasActive then
  begin
    SavedCommandSelStart := frmDXTerminal.eCommand.SelStart;
    SavedCommandSelLength := frmDXTerminal.eCommand.SelLength;
  end;

  Data := AText;

  with frmDXTerminal do
  begin
    if mmTerminal.Lines.Count = 0 then
      mmTerminal.Lines.Add('');

    Start := 1;
    Stop := Pos(CR, Data);
    if Stop = 0 then
      Stop := Length(Data) + 1;

    while Start <= Length(Data) do
    begin
      mmTerminal.Lines.Strings[mmTerminal.Lines.Count - 1] :=
        mmTerminal.Lines.Strings[mmTerminal.Lines.Count - 1] +
        Copy(Data, Start, Stop - Start);

      if (Stop <= Length(Data)) and (Data[Stop] = CR) then
      begin
        mmTerminal.Lines.Add('');
        {$IFNDEF Linux}
        SendMessage(mmTerminal.Handle, WM_KEYDOWN, VK_UP, 1);
        {$ENDIF}
      end;

      Start := Stop + 1;
      if Start > Length(Data) then
        Break;
      if Data[Start] = LF then
        Start := Start + 1;

      Stop := Start;
      while (Stop <= Length(Data)) and (Data[Stop] <> CR) do
        Stop := Stop + 1;
    end;

    if (Length(Data) > 2) and (Data[1] = 'D') and (Data[2] = 'X') then
      DisplayNews(Data);
  end;

  // Restore focus to whatever control the user was actively using
  if Assigned(SavedFocusedControl) and SavedFocusedControl.CanFocus
     and (Screen.ActiveControl <> SavedFocusedControl) then
  begin
    SavedFocusedControl.SetFocus;
  end;

  if CommandEditWasActive then
  begin
    frmDXTerminal.eCommand.SelStart := SavedCommandSelStart;
    frmDXTerminal.eCommand.SelLength := SavedCommandSelLength;
  end;
end;

procedure TfrmMain.SendDXClusterCommand(const ACmd: string);
begin
  if Assigned(FDXThread) and FDXThread.Connected then
  begin
    FDXThread.SendData(ACmd + #13#10);
    frmDXTerminal.eCommand.Clear;
  end;
end;

procedure TfrmMain.lvListColumnClick(Sender: TObject; Column: TListColumn);
begin
  { The first column is a display position, not a database field. }
  if Column.Index = 0 then
    Exit;
  if Column.Index = lvList.SortColumn then
  begin
    { Flip sort direction }
    if lvList.SortDirection = sdAscending then
      lvList.SortDirection := sdDescending
    else
      lvList.SortDirection := sdAscending;
  end
  else
  begin
    lvList.SortColumn := Column.Index;
    lvList.SortDirection := sdAscending;
  end;

  LoadDataSet;
end;

function TfrmMain.AskToSaveDatabase: TModalResult;
begin
  Result := MessageDlg('Save', 'Database has been modified. Save Changes?',
    mtConfirmation, [mbYes, mbNo, mbIgnore], 0);

  if Result = mrYes then
    sbSave.Click;
end;

procedure TfrmMain.cbFilterByQSLSentChange(Sender: TObject);
begin
  LoadDataSet;
end;

procedure TfrmMain.cbFilterByQTHChange(Sender: TObject);
begin
  LoadDataSet;
end;

procedure TfrmMain.cbFilterByQSLReceivedChange(Sender: TObject);
begin
  LoadDataSet;
end;

procedure TfrmMain.cbFilterByCallsignChange(Sender: TObject);
begin
  LoadDataSet;
end;

procedure TfrmMain.cbFilterByCommentChange(Sender: TObject);
begin
  LoadDataSet;
end;

procedure TfrmMain.cbFilterByNameChange(Sender: TObject);
begin
  LoadDataSet;
end;

procedure TfrmMain.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  if Assigned(FDXThread) then
  begin
    FDXThread.Disconnect;
    FDXThread.WaitFor;
    FreeAndNil(FDXThread);
  end;
end;

procedure TfrmMain.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
var
  Result: TModalResult;
begin
  if (FDatabase <> nil) and FDatabase.Modified then
  begin
    Result := MessageDlg('Save', 'Database has been modified. Save Changes?',
      mtConfirmation, [mbYes, mbNo, mbCancel], 0);
    if Result = mrYes then
      sbSave.Click;
    CanClose := (Result <> mrCancel);
  end;
end;

procedure TfrmMain.FormCreate(Sender: TObject);
begin
  frmMain.Caption := ProdName + ' ' + ProdVer;
  FLastFoundIndex := -1;
  lvList.SortColumn := 1;
  lvList.SortDirection := sdAscending;
end;

procedure TfrmMain.ApplicationException(Sender: TObject; E: Exception);
begin
  try
    Log(lsError, Format('Unhandled exception: %s - %s', [E.ClassName, E.Message]));
  except
    // ignore logging failures
  end;
  try
    ShowMessage('An unexpected error occurred: ' + E.Message);
  except
  end;
end;

procedure TfrmMain.FormDestroy(Sender: TObject);
begin
  WSJTXListenerStop;
  FreeAndNil(FCurrentDataSet);
  FreeAndNil(FDatabase);
end;

procedure TfrmMain.FormShow(Sender: TObject);
begin
  LockDatabaseUI(True);
  frmOptions.ReadConfig;
  eQICallsign.SetFocus;
  frmMain.Constraints.MinHeight := gbDetails.Top + gbDetails.Height + 34;
  frmMain.Constraints.MinWidth := gbDXCC.Left + gbDXCC.Width + 10;

  LoadDatabaseList;
  try
    frmDXCC.LoadDXCCFile(frmOptions.eCountryFilePath.Text);
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
end;

procedure TfrmMain.WSJTXListenerStart(IP: string; Port: Integer);
begin
  FWSJTXListenerThread := TWSJTXListenerThread.Create(IP, Port);
  FWSJTXListenerThread.OnPacket := @WSJTXListenerOnPacket;
  Log(lsInfo, Format('WSJTX listener started on %s:%d', [IP, Port]));
end;

procedure TfrmMain.WSJTXListenerStop;
begin
  if Assigned(FWSJTXListenerThread) then
  begin
    FWSJTXListenerThread.Stop;
    FWSJTXListenerThread.WaitFor;
    FreeAndNil(FWSJTXListenerThread);
  end;
  Log(lsInfo, 'WSJTX listener stopped');
end;

procedure TfrmMain.WSJTXListenerOnPacket(Sender: TObject; MsgType: Cardinal; const ClientID: String; const PacketData: TBytes);
var
  QSO: TQSOData;
  DataRecord: TDXDataRecord;
begin
  if FDatabase = nil then
    Exit;

  { 12 is the ADIF Logged message type }
  if MsgType <> 12 then
    Exit;

  QSO := ParseADIFPacket(PacketData);

  Log(lsInfo, Format('WSJTX ADIF logged: %s %s %.3fMHz', [QSO.Callsign, QSO.Mode, QSO.MHz]));

  DataRecord := TDXDataRecord.Create;
  DataRecord.Date := QSO.Date;
  DataRecord.Time := QSO.Time;
  DataRecord.MHz := QSO.MHz;
  DataRecord.Mode := QSO.Mode;
  DataRecord.Callsign := QSO.Callsign;
  DataRecord.RSTsFromString(QSO.RSTs);
  DataRecord.RSTrFromString(QSO.RSTr);
  DataRecord.QSLSent := False;
  DataRecord.QSLReceived := False;
  DataRecord.Name := QSO.Name;
  DataRecord.QTH := QSO.QTH;

  FDatabase.Add(DataRecord);
  LoadDataSet;
end;

procedure TfrmMain.pmdxcConnectClick(Sender: TObject);
begin
  if Assigned(FDXThread) then
  begin
    FDXThread.Disconnect;
    FDXThread.WaitFor;
    FreeAndNil(FDXThread);
  end;

  if Trim(FDXHost) <> '' then
  begin
    Log(lsInfo, Format('Attempting DX Cluster connection to %s:%d', [FDXHost, FDXPort]));
    FDXThread := TDXClusterThread.Create(FDXHost, FDXPort);
    FDXThread.OnConnected := @DXThreadConnected;
    FDXThread.OnDisconnected := @DXThreadDisconnected;
    FDXThread.OnDataReceived := @DXThreadDataReceived;
    FDXThread.OnError := @DXThreadError;
    FDXThread.Start;
  end;
end;

procedure TfrmMain.pmdxcDisconnectClick(Sender: TObject);
begin
  Log(lsInfo, 'DX Cluster disconnect requested');
  if Assigned(FDXThread) then
    FDXThread.Disconnect;
end;

procedure TfrmMain.pmdxcTelnetSetupClick(Sender: TObject);
begin
  frmDXClusterSetup.ShowModal;
end;

procedure TfrmMain.ShowDXCluster(DXWindowVisible: Boolean);
begin
  pssDXCluster.Visible := DXWindowVisible;
  if DXWindowVisible then
  begin
    pssDXCluster.Constraints.MinHeight := gbSendDXSpot.Height;
    pssDXLog.Height := psMainAreaSplitter.Height - pssDXCluster.Height - 5;
  end
  else
  begin
    pssDXCluster.Constraints.MinHeight := 0;
    pssDXCluster.Height := 0;
    pssDXLog.Height := psMainAreaSplitter.Height;

    if Assigned(FDXThread) and FDXThread.Connected then
      pmdxcDisconnect.Click;
  end;
end;

procedure TfrmMain.FormResize(Sender: TObject);
begin
  if not (pssDXCluster.Visible) then
  begin
    pssDXLog.Height := psMainAreaSplitter.Height;
  end;
end;

procedure TfrmMain.lvListData(Sender: TObject; Item: TListItem);
var
  Id: TDXDataRecordId;
  DataRecord: TDXDataRecord;
begin
  Id := FCurrentDataSet.GetId(Item.Index);
  DataRecord := FCurrentDataSet.GetData(Item.Index);

  Item.Caption := IntToStr(Item.Index + 1);
  Item.SubItems.Add(DataRecord.DateToString(FDatabase.FormatSettings));
  Item.SubItems.Add(DataRecord.TimeToString(FDatabase.FormatSettings));
  Item.SubItems.Add(DataRecord.MHzToString);
  Item.SubItems.Add(DataRecord.ModeToString);
  Item.SubItems.Add(DataRecord.CallsignToString);
  Item.SubItems.Add(DataRecord.RSTsToString);
  Item.SubItems.Add(DataRecord.RSTrToString);
  Item.SubItems.Add(IfThen(DataRecord.QSLSent, 'Yes', 'No'));
  Item.SubItems.Add(IfThen(DataRecord.QSLReceived, 'Yes', 'No'));
  Item.SubItems.Add(DataRecord.NameToString);
  Item.SubItems.Add(DataRecord.QTHToString);
  Item.SubItems.Add(DataRecord.CommentToString);
end;

procedure TfrmMain.pmtDXClusterClick(Sender: TObject);
begin
  pmtDXCluster.Checked := not (pmtDXCluster.Checked);
  ShowDXCluster(pmtDXCluster.Checked);
end;

procedure TfrmMain.pmtLoggerClick(Sender: TObject);
begin
  pmtLogger.Checked := not pmtLogger.Checked;
  if pmtLogger.Checked then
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
end;

procedure TfrmMain.pmtStatisticsClick(Sender: TObject);
begin
  if not Assigned(FDatabase) then
  begin
    ShowMessage('Open a log before viewing statistics.');
    Exit;
  end;
  frmStatistics.ShowFor(FDatabase, frmOptions.eCountryFilePath.Text);
end;

procedure TfrmMain.pmtIADIFClick(Sender: TObject);
var
  Result: TModalResult;
  OpenDialog: TOpenDialog;
begin
  if FDatabase.Modified then
  begin
    Result := MessageDlg('Save', 'Database has been modified. Save Changes?',
      mtConfirmation, [mbYes, mbNo, mbCancel], 0);
    if Result = mrYes then
      sbSave.Click
    else if Result = mrCancel then
      Exit;
  end;

  OpenDialog := TOpenDialog.Create(Self);
  try
    OpenDialog.Title := 'Open';
    OpenDialog.InitialDir := GetCurrentDir;
    OpenDialog.Filter := 'ADIF file|*.adi';
    OpenDialog.DefaultExt := 'adi';
    OpenDialog.FilterIndex := 1;
    if OpenDialog.Execute then
    begin
      try
        Log(lsInfo, 'Import ADIF from ' + OpenDialog.FileName);
        ImportFromADIF(OpenDialog.FileName, FDatabase);
        Log(lsInfo, 'Import ADIF completed');
      except
        on E: Exception do
        begin
          Log(lsError, 'Import ADIF failed: ' + E.Message);
          raise;
        end;
      end;
      LoadDataSet;
    end;
  finally
    OpenDialog.Free;
  end;
end;

procedure TfrmMain.pmtNewSpotClick(Sender: TObject);
begin
  if lvList.SelCount = 1 then
  begin
    eSpotFreq.Text := FormatDXFreq(lvList.Selected.SubItems.Strings[2]);
    eSpotDX.Text := lvList.Selected.SubItems.Strings[4];
  end;
end;

procedure TfrmMain.cbOpenChange(Sender: TObject);
var
  Result: TModalResult;
begin
  if (FDatabase <> nil) and FDatabase.Modified then
  begin
    Result := MessageDlg('Save', 'Database has been modified. Save Changes?',
      mtConfirmation, [mbYes, mbNo, mbCancel], 0);
    if Result = mrYes then
      sbSave.Click;
  end;
end;

procedure TfrmMain.pmtSaveWindowSettingsClick(Sender: TObject);
begin
  frmOptions.WriteWindowSettings;
end;

procedure TfrmMain.pmtSelectAllClick(Sender: TObject);
begin
  lvList.SelectAll;
  lvList.SetFocus;
end;

procedure TfrmMain.pmdxcShowTerminalClick(Sender: TObject);
begin
  frmDXTerminal.Show;
end;

procedure TfrmMain.rgDisplaySelectionChanged(Sender: TObject);
begin
  LoadDataSet;
end;

function CheckBoxToTernary(State: TCheckBoxState): TTernary;
begin
  case State of
    cbGrayed: Result := TTernary.TYEither;
    cbUnchecked: Result := TTernary.TYFalse;
    cbChecked: Result := TTernary.TYTrue;
  end;
end;

procedure TfrmMain.LoadDataSet;
var
  DatabaseFilter: TDXDatabaseFilter;
  NoFilters: Boolean;
  TextFilter: string;
begin
  FreeAndNil(FCurrentDataSet);

  DatabaseFilter.QSLSent := CheckBoxToTernary(cbFilterByQSLSent.State);
  DatabaseFilter.QSLReceived := CheckBoxToTernary(cbFilterByQSLReceived.State);

  TextFilter := eSearchFor.Text;
  if rbFilterByCallsign.Checked then
    DatabaseFilter.Callsign := TextFilter;

  if rbFilterByName.Checked then
    DatabaseFilter.Name := TextFilter;

  if rbFilterByQTH.Checked then
    DatabaseFilter.QTH := TextFilter;

  if rbFilterByComment.Checked then
    DatabaseFilter.Comment := TextFilter;

  NoFilters := True;
  NoFilters := NoFilters and (DatabaseFilter.QSLSent = TTernary.TYEither);
  NoFilters := NoFilters and (DatabaseFilter.QSLReceived = TTernary.TYEither);
  NoFilters := NoFilters and TextFilter.IsEmpty;

  if NoFilters then
    FCurrentDataSet := FDatabase.List(lvList.SortColumn,
      lvList.SortDirection = sdAscending)
  else
    FCurrentDataSet := FDatabase.Filter(DatabaseFilter, lvList.SortColumn,
      lvList.SortDirection = sdAscending);

  UpdateItemCount;
end;

procedure TfrmMain.sbAddClick(Sender: TObject);
var
  DataRecord: TDXDataRecord;
begin
  frmAdd.SetupForAdd;
  if frmAdd.ShowModal = mrOk then
  begin
    DataRecord := frmAdd.CollectFields;
    frmAdd.ResetFields;
    FindDuplicates(DataRecord.Callsign);
    FDatabase.Add(DataRecord);
    LoadDataSet;
    FillQuickInputWithLastEntry;
  end;
end;

procedure TfrmMain.pmtOptionsClick(Sender: TObject);
begin
  frmOptions.ShowModal;
end;

procedure TfrmMain.pmtDownloadDXCCFileClick(Sender: TObject);
begin
  if not (DownloadFile(frmOptions.eCountryFileURL.Text,
    frmOptions.eCountryFilePath.Text)) then
    ShowMessage('Country file update failed.')
  else
  begin
    ShowMessage('Country file update completed.');
    try
      frmDXCC.LoadDXCCFile(frmOptions.eCountryFilePath.Text);
    except
      on E: Exception do
        ShowMessage(E.Message);
    end;
  end;
end;

procedure TfrmMain.sbDeleteClick(Sender: TObject);
var
  Index, SelectedCount: SizeInt;
  Ids: TDXDataRecordIdArray;
begin
  if (FCurrentDataSet = nil) or (lvList.SelCount = 0) then Exit;
  SetLength(Ids, lvList.SelCount);
  SelectedCount := 0;
  for Index := 0 to lvList.Items.Count - 1 do
    if lvList.Items.Item[Index].Selected then
    begin
      Ids[SelectedCount] := FCurrentDataSet.GetId(Index);
      Inc(SelectedCount);
    end;
  SetLength(Ids, SelectedCount);
  FDatabase.RemoveRecords(Ids);
  LoadDataSet;
end;

procedure TfrmMain.sbDXClearClick(Sender: TObject);
begin
  eSpotFreq.Clear;
  eSpotDX.Clear;
  eSpotComment.Clear;
end;

procedure TfrmMain.sbDXSendClick(Sender: TObject);
var
  sf: string;
begin
  sf := FormatDXFreq(eSpotFreq.Text);
  if (not (sf = '')) and (not (eSpotDX.Text = '')) then
  begin
    frmDXTerminal.SendCommand('dx ' + sf + ' ' + eSpotDX.Text + ' ' + eSpotComment.Text);
  end;
end;

procedure TfrmMain.sbExpandDXCCClick(Sender: TObject);
begin
  frmDXCC.Top := Mouse.CursorPos.Y;
  frmDXCC.Left := Mouse.CursorPos.X - frmDXCC.Width;
  frmDXCC.Show;
end;

procedure TfrmMain.sbToolsClick(Sender: TObject);
begin
  pmTools.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
end;

procedure TfrmMain.sbInputClick(Sender: TObject);
begin
  AddFromQuickInput;
  eQICallsign.Text := '';
  eQICallsign.SetFocus;
end;

procedure TfrmMain.sbNewClick(Sender: TObject);
var
  Result: TModalResult;
begin
  if (FDatabase <> nil) and FDatabase.Modified then
  begin
    Result := MessageDlg('Save', 'Database has been modified. Save Changes?',
      mtConfirmation, [mbYes, mbNo, mbCancel], 0);
    if Result = mrYes then
      sbSave.Click
    else if Result = mrCancel then
      Exit;
  end;

  if frmSaveAs.ShowModal = mrOk then
  begin
    FreeAndNil(FDatabase);
    FDatabase := TDXDatabase.Create(frmSaveAs.FileName);
    FDatabase.Save;
    LoadDatabaseList;
    SelectDatabase(FDatabase.Path);
    LoadDataSet;
    LockDatabaseUI(False);
    ResetQuickInput;
  end;
end;

procedure TfrmMain.sbOpenClick(Sender: TObject);
var
  DatabasePath: TFileName;
begin
  DatabasePath := cbOpen.Text;

  if FileExists(DatabasePath) then
  begin
    FreeAndNil(FDatabase);
    FDatabase := TDXDatabase.Create(DatabasePath);
    try
      Log(lsInfo, 'Opening database ' + DatabasePath);
      FDatabase.Open;
      Log(lsInfo, 'Database opened');
    except
      on E: Exception do
      begin
        Log(lsError, 'Database open failed: ' + E.Message);
        MessageDlg('Error', E.Message, mtError, [mbOK], 0);
        Exit;
      end;
    end;

    ResetFilters;
    LoadDataSet;
    LockDatabaseUI(False);
    FillQuickInputWithLastEntry;
  end;
end;

procedure TfrmMain.sbQRZClick(Sender: TObject);
begin
  frmQRZ.LookupCallsign(eCallsign.Text);
end;

procedure TfrmMain.UpdateQSLReceived(Received: Boolean);
var
  SelectedCount: SizeInt;
  Item: TListItem;
  Ids: TDXDataRecordIdArray;
begin
  if (FCurrentDataSet = nil) or (lvList.SelCount = 0) then Exit;
  SetLength(Ids, lvList.SelCount);
  SelectedCount := 0;
  Item := lvList.GetNextItem(nil, sdAll, [lisSelected]);
  while Item <> nil do
  begin
    Ids[SelectedCount] := FCurrentDataSet.GetId(Item.Index);
    Inc(SelectedCount);
    Item := lvList.GetNextItem(Item, sdAll, [lisSelected]);
  end;
  SetLength(Ids, SelectedCount);
  FDatabase.UpdateQSLStatus(Ids, False, False, True, Received);
  if (cbFilterByQSLSent.State <> cbGrayed) or
     (cbFilterByQSLReceived.State <> cbGrayed) then
    LoadDataSet;
  lvList.Invalidate;
end;

procedure TfrmMain.UpdateQSLSent(Sent: Boolean);
var
  SelectedCount: SizeInt;
  Item: TListItem;
  Ids: TDXDataRecordIdArray;
begin
  if (FCurrentDataSet = nil) or (lvList.SelCount = 0) then Exit;
  SetLength(Ids, lvList.SelCount);
  SelectedCount := 0;
  Item := lvList.GetNextItem(nil, sdAll, [lisSelected]);
  while Item <> nil do
  begin
    Ids[SelectedCount] := FCurrentDataSet.GetId(Item.Index);
    Inc(SelectedCount);
    Item := lvList.GetNextItem(Item, sdAll, [lisSelected]);
  end;
  SetLength(Ids, SelectedCount);
  FDatabase.UpdateQSLStatus(Ids, True, Sent, False, False);
  if (cbFilterByQSLSent.State <> cbGrayed) or
     (cbFilterByQSLReceived.State <> cbGrayed) then
    LoadDataSet;
  lvList.Invalidate;
end;

procedure TfrmMain.sbQSLnrClick(Sender: TObject);
begin
  UpdateQSLReceived(False);
end;

procedure TfrmMain.sbQSLrClick(Sender: TObject);
begin
  UpdateQSLReceived(True);
end;

procedure TfrmMain.sbQSLnsClick(Sender: TObject);
begin
  UpdateQSLSent(False);
end;

procedure TfrmMain.sbQSLsClick(Sender: TObject);
begin
  UpdateQSLSent(True);
end;

procedure TfrmMain.sbSaveClick(Sender: TObject);
var
  BackupName: TFileName;
begin
  if FDatabase = nil then
    Exit;

  { Create database backup before saving changes }
  if FileExists(FDatabase.Path) then
  begin
    if not (DirectoryExists('bak')) then
      MkDir('bak');
    BackupName := 'bak\' + ExtractFileName(FDatabase.Path)[1] +
      FormatDateTime('yyyy.mm.dd', Date) + '-' +
      FormatDateTime('hh.mm.ss', Time) + '.sqlite';
    CopyFile(FDatabase.Path, BackupName, [cffOverwriteFile]);
  end;

  try
    Log(lsInfo, 'Saving database to ' + FDatabase.Path);
    FDatabase.Save;
    Log(lsInfo, 'Database saved');
  except
    on E: Exception do
    begin
      Log(lsError, 'Database save failed: ' + E.Message);
      raise;
    end;
  end;
  LoadDatabaseList;
  SelectDatabase(FDatabase.Path);
end;

procedure TfrmMain.AddFromQuickInput;
var
  DataRecord: TDXDataRecord;
  Timestamp: TDateTime;
begin
  FindDuplicates(eQICallsign.Text);

  Timestamp := NowUTC;
  DataRecord := TDXDataRecord.Create;
  DataRecord.Date := Trunc(Timestamp);
  DataRecord.Time := Frac(Timestamp);
  DataRecord.MHzFromString(cbQIMHz.Text);
  DataRecord.Mode := cbQIMode.Text;
  DataRecord.Callsign := eQICallsign.Text;
  DataRecord.RSTsFromString(eQIRSTs.Text);
  DataRecord.RSTrFromString(eQIRSTr.Text);
  DataRecord.QSLSent := False;
  DataRecord.QSLReceived := False;
  DataRecord.Name := '';
  DataRecord.QTH := '';
  DataRecord.Comment := '';
  FDatabase.Add(DataRecord);

  LoadDataSet;
end;

procedure TfrmMain.FindDuplicates(Callsign: string);
var
  Message: string;
  Duplicates: TDXDataSet;
  DatabaseFilter: TDXDatabaseFilter;
  DataRecord: TDXDataRecord;
begin
  Message := 'Callsign found in database on dates: ' + LineEnding;
  DatabaseFilter.QSLSent := TTernary.TYEither;
  DatabaseFilter.QSLReceived := TTernary.TYEither;
  DatabaseFilter.Callsign := Callsign;
  Duplicates := FDatabase.Filter(DatabaseFilter);
  try
    for DataRecord in Duplicates do
    begin
      { Filter may return partial matches, so double check }
      if DataRecord.Callsign = Callsign then
        Message := Message + DateToStr(DataRecord.Date, FDatabase.FormatSettings) +
          LineEnding;
    end;

    if Duplicates.Size > 0 then
      ShowMessage(Message);
  finally
    Duplicates.Free;
  end;
end;

end.
