unit main;

{$mode objfpc}{$H+}

interface

uses
  LCLIntf, LCLType, Messages, SysUtils, Variants, Classes, Graphics, Controls,
  Forms, Dialogs, Menus, ExtCtrls, Grids, ComCtrls, StdCtrls, Buttons,
  PairSplitter, StrUtils, IdComponent, IdTCPConnection, IdTCPClient, IdTelnet,
  fileutil, IdGlobal;

type

  { TfrmMain }

  TfrmMain = class(TForm)
    mComment: TMemo;
    mmMain: TMainMenu;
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
    sbOpen: TSpeedButton;
    rgDisplay: TRadioGroup;
    lblItemCount: TLabel;
    stItemCount: TStaticText;
    sbSave: TSpeedButton;
    gbSearch: TGroupBox;
    eSearch: TEdit;
    cbSearch: TComboBox;
    sbSearch: TSpeedButton;
    gbDetails: TGroupBox;
    lvList: TListView;
    stSplit1: TStaticText;
    sbAdd: TSpeedButton;
    sbDelete: TSpeedButton;
    sgData: TStringGrid;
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
    idTelnet: TIdTelnet;
    procedure FormResize(Sender: TObject);
    procedure ShowDXCluster(DXWindowVisible: Boolean);
    procedure RefreshQuickInput;
    procedure ChangeQSL(item: Integer; Flag: string);
    function SaveWarn: Integer;
    procedure DeleteFromBase(index: Integer);
    procedure LV_FindAndSelectItems(lv: TListView; const S: string; column: Integer);
    procedure ChangeItemCount(Increment: Boolean);
    function QSLSent(index: Integer): Boolean;
    function QSLReceived(index: Integer): Boolean;
    procedure ChangeData(ListIndex, ItemIndex: Integer; NewItem: string);
    procedure ShowDetails(index: Integer);
    procedure ChangeDisplay(ToWhat: Byte);
    procedure FillList(index: Integer);
    procedure ClearData;
    procedure LoadData(FileName: TFileName);
    procedure SaveData(FileName: TFileName);
    function GetMyData(line: string; iData: Integer): string;
    procedure LoadFNames;
    procedure sbAddClick(Sender: TObject);
    procedure lvListSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure sbOpenClick(Sender: TObject);
    procedure lvListColumnClick(Sender: TObject; Column: TListColumn);
    procedure rgDisplayClick(Sender: TObject);
    procedure sbSaveClick(Sender: TObject);
    procedure lvListDblClick(Sender: TObject);
    procedure sbQSLsClick(Sender: TObject);
    procedure eSearchChange(Sender: TObject);
    procedure sbSearchClick(Sender: TObject);
    procedure sbQSLnsClick(Sender: TObject);
    procedure sbQSLrClick(Sender: TObject);
    procedure sbQSLnrClick(Sender: TObject);
    procedure sbDeleteClick(Sender: TObject);
    procedure mmExitClick(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure cbOpenChange(Sender: TObject);
    procedure sbQRZClick(Sender: TObject);
    procedure mmAboutClick(Sender: TObject);
    procedure sbToolsClick(Sender: TObject);
    procedure sbNewClick(Sender: TObject);
    procedure eQICallsignKeyPress(Sender: TObject; var Key: Char);
    procedure sbInputClick(Sender: TObject);
    procedure pmtSelectAllClick(Sender: TObject);
    procedure pmtEPSClick(Sender: TObject);
    procedure pmtEADIFClick(Sender: TObject);
    procedure pmtIADIFClick(Sender: TObject);
    procedure sbExpandDXCCClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure eQICallsignChange(Sender: TObject);
    procedure pmtDXClusterClick(Sender: TObject);
    procedure pmdxcTelnetSetupClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure pmdxcConnectClick(Sender: TObject);
    procedure pmdxcDisconnectClick(Sender: TObject);
    procedure pmdxcShowTerminalClick(Sender: TObject);
    procedure sbDXClearClick(Sender: TObject);
    procedure sbDXSendClick(Sender: TObject);
    procedure pmtDownloadDXCCFileClick(Sender: TObject);
    procedure pmtNewSpotClick(Sender: TObject);
    procedure SaveTimerTimer(Sender: TObject);
    procedure pmtOptionsClick(Sender: TObject);
    procedure pmtSaveWindowSettingsClick(Sender: TObject);
    procedure idTelnetConnected(Sender: TObject);
    procedure idTelnetDataAvailable(Sender: TIdTelnet; const Buffer: TIdBytes);
    procedure idTelnetDisconnected(Sender: TObject);
    procedure FormActivate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

const
  ProdName: string = 'uDXLogger';
  ProdVer: string = '1.1.2';
  CrLf: string = Chr(13) + Chr(10);

var
  frmMain: TfrmMain;
  cID: string;
  LastIndex: Integer = 0;
  CFName: string;
  Modified: Boolean;
  LastSortedColumn: Integer;
  Ascending: Boolean;
  LastFocusedForm: TForm;

implementation

uses add, saveas, qrz, about, exporter, adif, dxcc, dxcluster,
  dxterminal, functions, options;

{$R *.lfm}

procedure TfrmMain.LoadFNames;
var
  cDir: Ansistring;
  sInfo: TSearchRec;
begin
  GetDir(0, cDir);
  cDir := cDir + '\*.dxb';
  cbOpen.Clear;
  if FindFirst(cDir, faAnyFile, sInfo) = 0 then
  begin
    repeat
      cbOpen.Items.Add(sInfo.Name);
    until FindNext(sInfo) <> 0;
    FindClose(sInfo);
    cbOpen.ItemIndex := 0;
  end;
end;

procedure TfrmMain.ClearData;
var
  x, y: Integer;
begin
  for y := 0 to sgData.RowCount - 1 do
  begin
    for x := 0 to sgData.ColCount - 1 do
    begin
      sgData.Cells[x, y] := '';
    end;
  end;
end;

procedure TfrmMain.eQICallsignChange(Sender: TObject);
begin
  if eQICallsign.GetTextLen > 1 then frmDXCC.FindDXCCInfo(eQICallsign.Text);
end;

procedure TfrmMain.eQICallsignKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    frmAdd.QuickInput;
    eQICallsign.Text := '';
  end;
end;

procedure TfrmMain.eSearchChange(Sender: TObject);
begin
  if eSearch.Text <> '' then
  begin
    LV_FindAndSelectItems(lvList, eSearch.Text, cbSearch.ItemIndex);
    lvList.SetFocus;
    eSearch.SetFocus;
    eSearch.SelStart := Length(eSearch.Text);
  end;
end;

procedure TfrmMain.LV_FindAndSelectItems(lv: TListView; const S: string;
  column: Integer);
var
  i: Integer;
  found: Boolean;
  lvItem: TListItem;
begin
  Assert(Assigned(lv));
  Assert((lv.ViewStyle = vsReport) or (column = 0));
  Assert(S <> '');
  for i := LastIndex to lv.Items.Count - 1 do
  begin
    lvItem := lv.Items[i];
    if column = 0 then
      found := AnsiContainsText(lvItem.Caption, S)
    else if column > 0 then
    begin
      if lvItem.SubItems.Count >= Column then
      begin
        found := AnsiContainsText(lvItem.SubItems[column - 1], S);
      end
      else
      begin
        found := False;
        LastIndex := 0;
        Break;
      end;
    end
    else
    begin
      found := False;
      LastIndex := 0;
      Break;
    end;
    if found then
    begin
      lv.ClearSelection;
      lvItem.MakeVisible(False);
      lv.Selected := lvItem;
      LastIndex := lv.Selected.Index + 1;
      Exit;
    end;
  end;
  LastIndex := 0;
end;

procedure TfrmMain.mmAboutClick(Sender: TObject);
begin
  frmAbout.ShowModal;
end;

procedure TfrmMain.mmExitClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmMain.pmtEADIFClick(Sender: TObject);
begin
  SaveToADIF;
end;

procedure TfrmMain.pmtEPSClick(Sender: TObject);
begin
  frmEditor.ShowModal;
end;

procedure TfrmMain.SaveData(FileName: TFileName);
var
  x, y: Integer;
  tmp: TStringList;
  s: string;
begin
  tmp := TStringList.Create;
  tmp.Clear;
  for y := 0 to sgData.RowCount - 1 do
  begin
    s := '';
    for x := 0 to sgData.ColCount - 1 do
    begin
      s := s + sgData.Cells[x, y];
      s := s + ';';
    end;
    // If all cells of a row are empty, the string will contain only the
    // delimiters, and it's length is the column count in only that case
    if not (s.Length = sgData.ColCount) then
    begin
      tmp.Add(s);
    end;
  end;
  tmp.SaveToFile(FileName);
  tmp.Free;
end;

procedure TfrmMain.SaveTimerTimer(Sender: TObject);
begin
  sbSave.Click;
  ShowMessage('saved.');
end;

procedure TfrmMain.LoadData(FileName: TFileName);
var
  line: string;
  i, k, x, y: Integer;
  tmp: TStringList;
begin
  ClearData;
  sgData.RowCount := 0;
  lvList.Clear;
  CFName := FileName;
  if FileExists(FileName) then
  begin
    tmp := TStringList.Create;
    tmp.Clear;
    tmp.LoadFromFile(FileName);
    x := 0;
    y := 0;
    for k := 0 to tmp.Count - 1 do
    begin
      line := tmp.Strings[k];
      sgData.RowCount := sgData.RowCount + 1;
      for i := 0 to sgData.ColCount - 1 do
      begin
        sgData.Cells[x, y] := GetMyData(line, i);
        Inc(x);
      end;
      Inc(y);
      x := 0;
    end;
    tmp.Free;
    rgDisplay.ItemIndex := 0;
    ChangeDisplay(0);
    RefreshQuickInput;
  end;
end;

function SortByColumn(Item1, Item2: TListItem; Data: Int64): Integer; stdcall;
begin
  if Data = 0 then
    Result := AnsiCompareText(Item1.Caption, Item2.Caption)
  else
    Result := AnsiCompareText(Item1.SubItems[Data - 1], Item2.SubItems[Data - 1]);
  if not Ascending then
    Result := -Result;
end;

procedure TfrmMain.RefreshQuickInput;
begin
  if lvList.Items.Count > 0 then
  begin
    cbQIMHz.Text := lvList.Items.Item[lvList.Items.Count - 1].SubItems.Strings[2];
    cbQIMode.Text := lvList.Items.Item[lvList.Items.Count - 1].SubItems.Strings[3];
    eQIRSTs.Text := lvList.Items.Item[lvList.Items.Count - 1].SubItems.Strings[5];
    eQIRSTr.Text := lvList.Items.Item[lvList.Items.Count - 1].SubItems.Strings[6];
  end;
end;

procedure TfrmMain.lvListColumnClick(Sender: TObject; Column: TListColumn);
begin
  if Column.Index = LastSortedColumn then
    Ascending := not Ascending
  else
    LastSortedColumn := Column.Index;
  TListView(Sender).CustomSort(@SortByColumn, Column.Index);
end;

procedure TfrmMain.lvListDblClick(Sender: TObject);
var
  index: Integer;
begin
  if lvList.ItemIndex > -1 then
  begin
    index := StrToInt(lvList.Selected.Caption) - 1;

    eCallsign.Text := sgData.Cells[4, index];
    mComment.Text := sgData.Cells[11, index];

    frmDXCC.FindDXCCInfo(eCallsign.Text);

    frmAdd.Caption := 'Modify';
    frmAdd.sbAdd.Caption := 'Modify';
    frmAdd.eDate.Text := sgData.Cells[0, index];
    frmAdd.eUTC.Text := sgData.Cells[1, index];
    frmAdd.cbMHz.Text := sgData.Cells[2, index];
    frmAdd.cbMode.Text := sgData.Cells[3, index];
    frmAdd.eCallsign.Text := sgData.Cells[4, index];
    frmAdd.eRSTs.Text := sgData.Cells[5, index];
    frmAdd.eRSTr.Text := sgData.Cells[6, index];
    frmAdd.cbQSLs.Checked := QSLSent(index);
    frmAdd.cbQSLr.Checked := QSLReceived(index);
    frmAdd.eName.Text := sgData.Cells[9, index];
    frmAdd.eQTH.Text := sgData.Cells[10, index];
    frmAdd.eComment.Text := sgData.Cells[11, index];
    frmAdd.ShowModal;
  end;
end;

procedure TfrmMain.ChangeItemCount(Increment: Boolean);
var
  ItemCnt: Integer;
begin
  ItemCnt := StrToInt(stItemCount.Caption);
  if Increment then
    Inc(ItemCnt)
  else
    Dec(ItemCnt);
  stItemCount.Caption := IntToStr(ItemCnt);
end;

procedure TfrmMain.lvListSelectItem(Sender: TObject; Item: TListItem;
  Selected: Boolean);
begin
  if Selected then
    ShowDetails(StrToInt(Item.Caption) - 1);
end;

function TfrmMain.GetMyData(line: string; iData: Integer): string;
begin
  Result := ExtractDelimited(iData + 1, line, [';']);
end;

procedure TfrmMain.idTelnetConnected(Sender: TObject);
begin
  gbDXDisplay.Caption := StringReplace(gbDXDisplay.Caption, 'Disconnected',
    'Connected', []);
  frmDXTerminal.Show;
end;

procedure TfrmMain.idTelnetDataAvailable(Sender: TIdTelnet; const Buffer: TIdBytes);
const
  CR = #13;
  LF = #10;
var
  Start, Stop: Integer;
  Data: string;
begin
  Data := BytesToString(Buffer);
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
        mmTerminal.Lines.Strings[mmTerminal.Lines.Count - 1] + Copy(Data, Start, Stop - Start);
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
      while ((Stop <= Length(Data)) and (Data[Stop] <> CR)) do
        Stop := Stop + 1;
    end;
    if (Length(Data) > 2) and (Data[1] = 'D') and (Data[2] = 'X') then
      DisplayNews(Data);
    if Visible then
    begin
      eCommand.SetFocus;
    end
    else
    begin
      LastFocusedForm.SetFocus;
    end;
  end;
end;

procedure TfrmMain.idTelnetDisconnected(Sender: TObject);
begin
  gbDXDisplay.Caption := StringReplace(gbDXDisplay.Caption, 'Connected',
    'Disconnected', []);
end;

procedure TfrmMain.FillList(index: Integer);
var
  li: TListItem;
begin
  if sgData.Cells[0, index] <> '' then
  begin
    with lvList do
    begin
      li := Items.Add;
      li.Caption := frmAdd.IDGen(10, index + 1);
      li.SubItems.Add(sgData.Cells[0, index]);
      li.SubItems.Add(sgData.Cells[1, index]);
      li.SubItems.Add(sgData.Cells[2, index]);
      li.SubItems.Add(sgData.Cells[3, index]);
      li.SubItems.Add(sgData.Cells[4, index]);
      li.SubItems.Add(sgData.Cells[5, index]);
      li.SubItems.Add(sgData.Cells[6, index]);
      if QSLSent(index) then
        li.SubItems.Add('Yes')
      else
        li.SubItems.Add('Not');
      if QSLReceived(index) then
        li.SubItems.Add('Yes')
      else
        li.SubItems.Add('Not');
      li.SubItems.Add(sgData.Cells[9, index]);
      li.SubItems.Add(sgData.Cells[10, index]);
      li.SubItems.Add(sgData.Cells[11, index]);
      li.MakeVisible(False);
    end;
  end;
end;

function TfrmMain.SaveWarn: Integer;
var
  r: Integer;
begin
  r := MessageDlg('Save', 'Base is modified. Save Changes?', mtConfirmation,
    [mbYes, mbNo, mbIgnore], 0);
  if r = mrYes then
  begin
    Result := idYes;
    sbSave.Click;
    lvList.Clear;
    Exit;
  end
  else if r = mrNo then
  begin
    Result := idNo;
    lvList.Clear;
    Modified := False;
  end
  else
  begin
    Result := idCancel;
    Exit;
  end;
end;

procedure TfrmMain.FormActivate(Sender: TObject);
begin
  LastFocusedForm := frmMain;
end;

procedure TfrmMain.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  if idTelnet.Connected then pmdxcDisconnect.Click;
end;

procedure TfrmMain.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
var
  r: Integer;
begin
  if Modified then
  begin
    r := SaveWarn;
    CanClose := (r <> idCancel);
  end;
end;

procedure TfrmMain.FormCreate(Sender: TObject);
begin
  frmMain.Caption := ProdName + ' ' + ProdVer;
end;

procedure TfrmMain.FormShow(Sender: TObject);
begin
  frmOptions.ReadConfig;
  eQICallsign.SetFocus;
  frmMain.Constraints.MinHeight := gbDetails.Top + gbDetails.Height + 34;
  frmMain.Constraints.MinWidth := gbDXCC.Left + gbDXCC.Width + 10;

  LoadFNames;
  try
    frmDXCC.LoadDXCCFile(frmOptions.eCountryFilePath.Text);
  except
    on E: Exception do ShowMessage(E.Message);
  end;
end;

procedure TfrmMain.ChangeDisplay(ToWhat: Byte);
var
  y, ItemC: Integer;
begin
  lvList.Clear;
  ItemC := 0;
  for y := 0 to sgData.RowCount - 1 do
  begin
    if ToWhat = 0 then
    begin
      FillList(y);
      Inc(ItemC);
    end
    else
    begin
      if ToWhat = 1 then
      begin
        if QSLSent(y) then
        begin
          FillList(y);
          Inc(ItemC);
        end;
      end
      else if ToWhat = 2 then
      begin
        if not (QSLSent(y)) then
        begin
          FillList(y);
          Inc(ItemC);
        end;
      end
      else if ToWhat = 3 then
      begin
        if QSLReceived(y) then
        begin
          FillList(y);
          Inc(ItemC);
        end;
      end
      else if ToWhat = 4 then
      begin
        if not (QSLReceived(y)) then
        begin
          FillList(y);
          Inc(ItemC);
        end;
      end;
    end;
  end;
  stItemCount.Caption := IntToStr(ItemC);
end;

procedure TfrmMain.pmdxcConnectClick(Sender: TObject);
begin
  with frmDXTerminal do
  begin
    if idTelnet.Host <> '' then
    begin
      try
        if idTelnet.Connected then
          idTelnet.Disconnect;
        idTelnet.Connect;
      except
        on E: Exception do
        begin
          // Ignore
        end;
      end;
    end;
  end;
end;

procedure TfrmMain.pmdxcDisconnectClick(Sender: TObject);
begin
  try
    idTelnet.Disconnect;
  except
  end;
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
    if idTelnet.Connected then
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

procedure TfrmMain.pmtDXClusterClick(Sender: TObject);
begin
  pmtDXCluster.Checked := not (pmtDXCluster.Checked);
  ShowDXCluster(pmtDXCluster.Checked);
end;

procedure TfrmMain.pmtIADIFClick(Sender: TObject);
var
  r: Integer;
begin
  if Modified then
  begin
    r := SaveWarn;
    if r = ID_CANCEL then
      Exit;
  end;
  CFName := '';
  ClearData;
  sgData.RowCount := 0;
  ImportADIF;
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
begin
  if Modified then
    SaveWarn;
end;

procedure TfrmMain.ChangeData(ListIndex, ItemIndex: Integer; NewItem: string);
var
  li: TListItem;
  i: Integer;
begin
  li := lvList.Items.Insert(ListIndex + 1);
  if ItemIndex = -1 then
    li.Caption := NewItem
  else
    li.Caption := lvList.Items[ListIndex].Caption;
  for i := 0 to lvList.Columns.Count - 2 do
  begin
    li.SubItems.Add(lvList.Items[ListIndex].SubItems.Strings[i]);
  end;
  if ItemIndex > -1 then
    li.SubItems.Strings[ItemIndex] := NewItem;
  lvList.Items.Delete(ListIndex);
  Modified := True;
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

procedure TfrmMain.ShowDetails(index: Integer);
begin
  cID := IntToStr(index + 1);
  gbDetails.Caption := 'Details [' + cID + ']';
  eCallsign.Text := sgData.Cells[4, index];
  frmDXCC.FindDXCCInfo(eCallsign.Text);
  mComment.Text := sgData.Cells[11, index];
end;

procedure TfrmMain.pmdxcShowTerminalClick(Sender: TObject);
begin
  frmDXTerminal.Show;
end;

function TfrmMain.QSLSent(index: Integer): Boolean;
begin
  Result := False;
  if sgData.Cells[7, index] = '+' then
    Result := True;
end;

function TfrmMain.QSLReceived(index: Integer): Boolean;
begin
  Result := False;
  if sgData.Cells[8, index] = '+' then
    Result := True;
end;

procedure TfrmMain.rgDisplayClick(Sender: TObject);
begin
  if rgDisplay.ItemIndex = 0 then
    ChangeDisplay(0)
  else if rgDisplay.ItemIndex = 1 then
    ChangeDisplay(1)
  else if rgDisplay.ItemIndex = 2 then
    ChangeDisplay(2)
  else if rgDisplay.ItemIndex = 3 then
    ChangeDisplay(3)
  else if rgDisplay.ItemIndex = 4 then
    ChangeDisplay(4);
end;

procedure TfrmMain.sbAddClick(Sender: TObject);
begin
  with frmAdd do
  begin
    Caption := 'Add';
    sbAdd.Caption := 'Add';
    ShowModal;
  end;
end;

procedure TfrmMain.DeleteFromBase(index: Integer);
var
  x: Integer;
begin
  for x := 0 to sgData.ColCount - 1 do
    sgData.Cells[x, index] := '';
end;

procedure TfrmMain.pmtOptionsClick(Sender: TObject);
begin
  frmOptions.ShowModal;
end;

procedure TfrmMain.pmtDownloadDXCCFileClick(Sender: TObject);
begin
  if not (DownloadFile(frmOptions.eCountryFileURL.Text, frmOptions.eCountryFilePath.Text)) then
    ShowMessage('Country file update failed.')
  else
  begin
    ShowMessage('Country file update completed.');
    try
      frmDXCC.LoadDXCCFile(frmOptions.eCountryFilePath.Text);
    except
      on E: Exception do ShowMessage(E.Message);
    end;
  end;
end;

procedure TfrmMain.sbDeleteClick(Sender: TObject);
var
  y, index: Integer;
begin
  for y := lvList.Items.Count - 1 downto 0 do
  begin
    if lvList.Items.Item[y].Selected then
    begin
      index := StrToInt(lvList.Items.Item[y].Caption) - 1;
      DeleteFromBase(index);
    end;
  end;
  ChangeDisplay(rgDisplay.ItemIndex);
  Modified := True;
  RefreshQuickInput;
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
  frmAdd.QuickInput;
  eQICallsign.Text := '';
  eQICallsign.SetFocus;
end;

procedure TfrmMain.sbNewClick(Sender: TObject);
var
  r: Integer;
begin
  if Modified then
  begin
    r := SaveWarn;
    if r = ID_CANCEL then
      Exit;
  end;
  CFName := '';
  ClearData;
  sgData.RowCount := 0;
  ChangeDisplay(rgDisplay.ItemIndex);
  cbQIMHz.Text := '';
  cbQIMode.Text := '';
  eQIRSTs.Text := '599';
  eQIRSTr.Text := '599';
end;

procedure TfrmMain.sbOpenClick(Sender: TObject);
begin
  LoadData(cbOpen.Text);
  Modified := False;
end;

procedure TfrmMain.sbQRZClick(Sender: TObject);
begin
  frmQRZ.ShowModal;
end;

procedure TfrmMain.sbQSLnrClick(Sender: TObject);
begin
  ChangeQSL(8, '-');
end;

procedure TfrmMain.sbQSLrClick(Sender: TObject);
begin
  ChangeQSL(8, '+');
end;

procedure TfrmMain.sbQSLnsClick(Sender: TObject);
begin
  ChangeQSL(7, '-');
end;

procedure TfrmMain.sbQSLsClick(Sender: TObject);
begin
  ChangeQSL(7, '+');
end;

procedure TfrmMain.ChangeQSL(item: Integer; Flag: string);
var
  y, index: Integer;
  FText: string;
begin
  FText := 'Not';
  if Flag = '+' then
    FText := 'Yes';
  for y := 0 to lvList.Items.Count - 1 do
  begin
    if lvList.Items.Item[y].Selected then
    begin
      index := StrToInt(lvList.Items.Item[y].Caption) - 1;
      sgData.Cells[item, index] := Flag;
      ChangeData(y, item, FText);
    end;
  end;
end;

procedure TfrmMain.sbSaveClick(Sender: TObject);
var
  BackupName: string;
begin
  if CFName = '' then
  begin
    frmSaveAs.ShowModal;
  end;
  // TODO: recheck this mess, looks very suspicious
  if not (CFName = '') then
  begin
    if lvList.Items.Count > 0 then
    begin
      if FileExists(CFName) then
      begin
        if not (DirectoryExists('bak')) then
          MkDir('bak');
        BackupName := 'bak\' + ExtractFileName(CFName)[1] + FormatDateTime(
          'yyyy.mm.dd', Date) + '-' + FormatDateTime('hh.mm.ss', Time) + '.dxb';
        CopyFile(CFName, BackupName, [cffOverwriteFile]);
      end;
      SaveData(CFName);
      Modified := False;
      LoadFNames;
    end;
  end
  else
    ShowMessage('Enter a filename to save your data.');
end;

procedure TfrmMain.sbSearchClick(Sender: TObject);
begin
  if eSearch.Text <> '' then
  begin
    LV_FindAndSelectItems(lvList, eSearch.Text, cbSearch.ItemIndex);
    lvList.SetFocus;
  end;
end;

end.
