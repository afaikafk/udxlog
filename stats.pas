unit stats;

{$mode objfpc}{$H+}

interface

uses
  LCLIntf, LCLType, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ComCtrls, Buttons, StdCtrls;

type
  TStatsData = record
    Item: string;
    Count: Integer;
  end;

  TCheckResult = record
    Found: Boolean;
    Index: Integer;
  end;

  TfrmStatistics = class(TForm)
    lvStats: TListView;
    cbCategory: TComboBox;
    gbStatsControl: TGroupBox;
    sbGenerateStats: TSpeedButton;
    pbStatus: TProgressBar;
    procedure DisplayStats;
    function CheckIfItemExists(ItemName: string): TCheckResult;
    procedure GenerateStats(lvName: TListView; ReadCaption: Boolean;
      SubItemIndex: Integer; UseDXCC: Boolean; CountSigns: Boolean;
      WatchSignDetail: Boolean);
    procedure sbGenerateStatsClick(Sender: TObject);
    procedure lvStatsColumnClick(Sender: TObject; Column: TListColumn);
    procedure FormCanResize(Sender: TObject; var NewWidth, NewHeight: Integer;
      var CanResize: Boolean);
    procedure FormResize(Sender: TObject);
    procedure cbCategoryChange(Sender: TObject);
    procedure FormActivate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmStatistics: TfrmStatistics;
  MyStats: array of TStatsData;
  LastSortedColumnStats: Integer;
  AscendingStats: Boolean;

implementation

uses main, dxcc;

{$R *.lfm}

procedure TfrmStatistics.cbCategoryChange(Sender: TObject);
begin
  lvStats.Columns.Items[0].Caption := cbCategory.Text;
end;

function TfrmStatistics.CheckIfItemExists(ItemName: string): TCheckResult;
var
  i: Integer;
begin
  Result.Found := False;
  Result.Index := High(MyStats);
  for i := 0 to High(MyStats) do
  begin
    if MyStats[i].Item = ItemName then
    begin
      Result.Found := True;
      Result.Index := i;
      Break;
    end;
  end;
end;

procedure TfrmStatistics.GenerateStats(lvName: TListView; ReadCaption: Boolean;
  SubItemIndex: Integer; UseDXCC: Boolean; CountSigns: Boolean;
  WatchSignDetail: Boolean);
var
  y: Integer;
  MyChkRes: TCheckResult;
  LookFrom: Integer;
  SearchFor: string;
begin
  pbStatus.Max := frmMain.lvList.Items.Count - 1;
  for y := 0 to frmMain.lvList.Items.Count - 1 do
  begin
    pbStatus.StepIt;
    LookFrom := y;
    if UseDXCC then
    begin
      frmDXCC.FindDXCCInfo(frmMain.lvList.Items.Item[y].SubItems.Strings[4]);
      LookFrom := 0;
    end;
    if lvName.Items.Count > 0 then
    begin
      if CountSigns then
      begin
        SearchFor := OldResult.Sign;
        if WatchSignDetail then
          SearchFor := SearchFor + frmMain.lvList.Items.Item[y].SubItems.Strings[4]
            [Length(OldResult.Sign) + 1];
      end
      else
      begin
        if ReadCaption then
          SearchFor := lvName.Items.Item[LookFrom].Caption
        else
          SearchFor := lvName.Items.Item[LookFrom].SubItems.Strings[SubItemIndex];
      end;
      MyChkRes := CheckIfItemExists(SearchFor);
      if not (MyChkRes.Found) then
      begin
        SetLength(MyStats, Length(MyStats) + 1);
        MyStats[High(MyStats)].Item := SearchFor;
        MyStats[High(MyStats)].Count := 1;
      end
      else
        Inc(MyStats[MyChkRes.Index].Count);
    end;
  end;
  DisplayStats;
end;

function SortByColumn(Item1, Item2: TListItem; Data: Int64): Integer; stdcall;
begin
  if Data = 0 then
    Result := AnsiCompareText(Item1.Caption, Item2.Caption)
  else
    Result := AnsiCompareText(Item1.SubItems[Data - 1], Item2.SubItems[Data - 1]);
  if not AscendingStats then
    Result := -Result;
end;

procedure TfrmStatistics.lvStatsColumnClick(Sender: TObject; Column: TListColumn);
begin
  if Column.Index = LastSortedColumnStats then
    AscendingStats := not AscendingStats
  else
    LastSortedColumnStats := Column.Index;
  TListView(Sender).CustomSort(@SortByColumn, Column.Index);
end;

procedure TfrmStatistics.DisplayStats;
var
  y: Integer;
  li: TListItem;
begin
  for y := 0 to High(MyStats) do
  begin
    li := lvStats.Items.Add;
    li.Caption := MyStats[y].Item;
    li.SubItems.Add(IntToStr(MyStats[y].Count));
  end;
end;

procedure TfrmStatistics.FormActivate(Sender: TObject);
begin
  LastFocusedForm := frmStatistics;
end;

procedure TfrmStatistics.FormCanResize(Sender: TObject;
  var NewWidth, NewHeight: Integer; var CanResize: Boolean);
begin
  if NewWidth < 401 then
    NewWidth := 401;
  if NewHeight < 324 then
    NewHeight := 324;
end;

procedure TfrmStatistics.FormResize(Sender: TObject);
begin
  lvStats.Width := frmStatistics.Width - 24;
  lvStats.Height := frmStatistics.Height - 91;
end;

procedure TfrmStatistics.sbGenerateStatsClick(Sender: TObject);
begin
  if frmMain.lvList.Items.Count > 0 then
  begin
    SetLength(MyStats, 0);
    lvStats.Clear;
    case cbCategory.ItemIndex of
      0: GenerateStats(frmMain.lvDXCC, False, 2, True, False, False);
      1: GenerateStats(frmMain.lvDXCC, True, -1, True, False, False);
      2: GenerateStats(frmMain.lvList, False, 3, False, False, False);
      3: GenerateStats(frmMain.lvList, False, 2, False, False, False);
      4: GenerateStats(frmMain.lvDXCC, False, -1, True, True, False);
      5: GenerateStats(frmMain.lvDXCC, False, -1, True, True, True);
      6: GenerateStats(frmMain.lvDXCC, False, 0, True, False, False);
      7: GenerateStats(frmMain.lvDXCC, False, 1, True, False, False);
    end;
  end;
end;

end.
