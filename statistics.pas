unit Statistics;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, StdCtrls, ComCtrls, Grids, ExtCtrls,
  Buttons, DXDataSQLite;

type
  TStatQSO = record
    Callsign, Band, Mode, Country, Continent, CQZone, ITUZone: string;
    Year, Month, Hour: Integer;
    QSODate: TDateTime;
    QSLReceived: Boolean;
  end;
  TStatQSOArray = array of TStatQSO;

  TfrmStatistics = class(TForm)
  published
    lblBand, lblMode, lblYear: TLabel;
    FBandFilter, FModeFilter, FYearFilter: TComboBox;
    FPages: TPageControl;
    procedure FilterChanged(Sender: TObject);
  private
    FDatabase: TDXDatabase;
    FDataSet: TDXDataSet;
    FEntries: TStatQSOArray;
    procedure FillStatistics;
    procedure AddTablePage(const PageCaption: string; const Headers: array of string;
      const Rows: TStringList);
  public
    destructor Destroy; override;
    procedure ShowFor(Database: TDXDatabase; const CountryFilePath: string);
  end;

var
  frmStatistics: TfrmStatistics;

implementation

uses DateUtils, Math, CountryFile;

{$R *.lfm}

type
  TCountInfo = class
    Count: Integer;
    Confirmed: Integer;
    Members: TStringList;
    FirstDate, LastDate: TDateTime;
    constructor Create;
    destructor Destroy; override;
  end;

const
  MatrixBands: array[0..12] of string = ('160m','80m','60m','40m','30m',
    '20m','17m','15m','12m','10m','6m','2m','70cm');

constructor TCountInfo.Create;
begin
  inherited Create;
  Members := TStringList.Create;
  Members.Sorted := True;
  Members.Duplicates := dupIgnore;
end;

destructor TCountInfo.Destroy;
begin
  Members.Free;
  inherited Destroy;
end;

function BandFromMHz(MHz: Single): string;
begin
  if (MHz >= 1.8) and (MHz < 2.0) then Result := '160m'
  else if (MHz >= 3.5) and (MHz < 4.0) then Result := '80m'
  else if (MHz >= 5.25) and (MHz < 5.45) then Result := '60m'
  else if (MHz >= 7.0) and (MHz < 7.3) then Result := '40m'
  else if (MHz >= 10.1) and (MHz < 10.15) then Result := '30m'
  else if (MHz >= 14.0) and (MHz < 14.35) then Result := '20m'
  else if (MHz >= 18.068) and (MHz < 18.168) then Result := '17m'
  else if (MHz >= 21.0) and (MHz < 21.45) then Result := '15m'
  else if (MHz >= 24.89) and (MHz < 24.99) then Result := '12m'
  else if (MHz >= 28.0) and (MHz < 29.7) then Result := '10m'
  else if (MHz >= 50.0) and (MHz < 54.0) then Result := '6m'
  else if (MHz >= 144.0) and (MHz < 148.0) then Result := '2m'
  else if (MHz >= 420.0) and (MHz < 450.0) then Result := '70cm'
  else Result := '';
end;

function GetBucket(List: TStringList; const Key: string): TCountInfo;
var
  Index: Integer;
begin
  if Key = '' then Exit(nil);
  Index := List.IndexOf(Key);
  if Index < 0 then
  begin
    Result := TCountInfo.Create;
    List.AddObject(Key, Result);
  end
  else
    Result := TCountInfo(List.Objects[Index]);
end;

procedure FreeBuckets(List: TStringList);
var
  Index: Integer;
begin
  for Index := 0 to List.Count - 1 do List.Objects[Index].Free;
  List.Free;
end;

procedure TfrmStatistics.ShowFor(Database: TDXDatabase;
  const CountryFilePath: string);
var
  LookupFile: TCountryFile;
  QSO: TDXDataRecord;
  Entry: TStatQSO;
  Lookup: TDXCCLookupData;
  DXCCRecord: TDXCCRecord;
  Overrides: TLocationOverrideArray;
  Index, OverrideIndex: Integer;
  Modes, Years: TStringList;
begin
  FDatabase := Database;
  FDataSet.Free;
  FDataSet := Database.LoadAll;
  SetLength(FEntries, 0);
  LookupFile := nil;
  if FileExists(CountryFilePath) then
    LookupFile := TCountryFile.Create(CountryFilePath);
  try
    { LoadAll has already fetched the full table in one ORM request. Iterating
      this dataset now reads from its populated in-memory cache. }
    SetLength(FEntries, FDataSet.Size);
    for Index := 0 to FDataSet.Size - 1 do
    begin
      QSO := FDataSet.GetData(Index);
      Entry := Default(TStatQSO);
      Entry.Callsign := Trim(UpperCase(QSO.Callsign));
      Entry.Band := BandFromMHz(QSO.MHz);
      Entry.Mode := Trim(QSO.Mode);
      Entry.Year := YearOf(QSO.Date);
      Entry.Month := MonthOf(QSO.Date);
      Entry.Hour := HourOf(QSO.Time);
      Entry.QSODate := QSO.Date;
      Entry.QSLReceived := QSO.QSLReceived;
      if Assigned(LookupFile) and (Entry.Callsign <> '') then
      begin
        try
          Lookup := LookupFile.Find(Entry.Callsign);
          DXCCRecord := LookupFile.Get(Lookup.RecordIndex);
          Entry.Country := DXCCRecord.Country;
          Entry.Continent := DXCCRecord.Continent;
          Entry.CQZone := IntToStr(DXCCRecord.CQZone);
          Entry.ITUZone := IntToStr(DXCCRecord.ITUZone);
          Overrides := DXCCRecord.AliasPrefixes[Lookup.AliasIndex].LocationOverrides;
          for OverrideIndex := Low(Overrides) to High(Overrides) do
            case Overrides[OverrideIndex].Field of
              Country: Entry.Country := String(Overrides[OverrideIndex].Value);
              CQZone: Entry.CQZone := IntToStr(Integer(Overrides[OverrideIndex].Value));
              ITUZone: Entry.ITUZone := IntToStr(Integer(Overrides[OverrideIndex].Value));
              Continent: Entry.Continent := String(Overrides[OverrideIndex].Value);
            end;
        except
          on E: EDXCCRecordNotFoundException do ;
        end;
      end;
      FEntries[Index] := Entry;
    end;
  finally
    LookupFile.Free;
  end;
  Modes := TStringList.Create;
  Years := TStringList.Create;
  try
    Modes.Sorted := True;
    Modes.Duplicates := dupIgnore;
    Years.Sorted := True;
    Years.Duplicates := dupIgnore;
    for Index := 0 to High(FEntries) do
    begin
      if FEntries[Index].Mode <> '' then Modes.Add(FEntries[Index].Mode);
      if FEntries[Index].Year > 0 then Years.Add(IntToStr(FEntries[Index].Year));
    end;
    FModeFilter.OnChange := nil;
    FModeFilter.Items.BeginUpdate;
    try
      FModeFilter.Items.Clear;
      FModeFilter.Items.Add('All modes');
      FModeFilter.Items.AddStrings(Modes);
      FModeFilter.ItemIndex := 0;
    finally
      FModeFilter.Items.EndUpdate;
    end;
    FModeFilter.OnChange := @FilterChanged;
    FYearFilter.OnChange := nil;
    FYearFilter.Items.BeginUpdate;
    try
      FYearFilter.Items.Clear;
      FYearFilter.Items.Add('All years');
      FYearFilter.Items.AddStrings(Years);
      FYearFilter.ItemIndex := 0;
    finally
      FYearFilter.Items.EndUpdate;
    end;
    FYearFilter.OnChange := @FilterChanged;
  finally
    Modes.Free;
    Years.Free;
  end;
  FillStatistics;
  ShowModal;
end;

procedure TfrmStatistics.FilterChanged(Sender: TObject);
begin
  FillStatistics;
end;

procedure TfrmStatistics.AddTablePage(const PageCaption: string;
  const Headers: array of string; const Rows: TStringList);
var
  Tab: TTabSheet;
  Grid: TStringGrid;
  R, C: Integer;
  Values: TStringArray;
begin
  Tab := TTabSheet.Create(FPages);
  Tab.PageControl := FPages;
  Tab.Caption := PageCaption;
  Grid := TStringGrid.Create(Tab);
  Grid.Parent := Tab;
  Grid.Align := alClient;
  Grid.FixedRows := 1;
  Grid.FixedCols := 0;
  Grid.Options := [goFixedVertLine, goFixedHorzLine, goVertLine,
    goHorzLine, goColSizing, goRowSelect];
  Grid.ColCount := Length(Headers);
  Grid.RowCount := Max(2, Rows.Count + 1);
  for C := 0 to High(Headers) do
  begin
    Grid.Cells[C, 0] := Headers[C];
    if C = 0 then Grid.ColWidths[C] := 180
    else Grid.ColWidths[C] := 110;
  end;
  for R := 0 to Rows.Count - 1 do
  begin
    Values := Rows[R].Split([#9]);
    for C := 0 to High(Headers) do
      if C < Length(Values) then Grid.Cells[C, R + 1] := Values[C];
  end;
end;

destructor TfrmStatistics.Destroy;
begin
  FreeAndNil(FDataSet);
  inherited Destroy;
end;

procedure TfrmStatistics.FillStatistics;
var
  Index, Count, ConfirmedCount: Integer;
  BandIndex: Integer;
  Entry: TStatQSO;
  BandFilter, ModeFilter, YearFilter, Band: string;
  Calls, Countries, Continents, CQZones, ITUZones: TStringList;
  ByBand, ByMode, ByCountry, ByContinent, ByCQZone, ByITUZone,
    ByYear, ByMonth, ByHour, ByCountryBand, ByZoneBand: TStringList;
  Rows: TStringList;
  MatrixHeaders: TStringArray;
  MatrixKey, MatrixRow, MatrixName: string;
  Bucket: TCountInfo;
  Summary: TStringList;
  procedure AddStat(List: TStringList; const Key, Member: string;
    const QSODate: TDateTime; IsConfirmed: Boolean);
  var B: TCountInfo;
  begin
    B := GetBucket(List, Key);
    if B = nil then Exit;
    Inc(B.Count);
    if IsConfirmed then Inc(B.Confirmed);
    if (B.FirstDate = 0) or (QSODate < B.FirstDate) then B.FirstDate := QSODate;
    if QSODate > B.LastDate then B.LastDate := QSODate;
    if Member <> '' then B.Members.Add(Member);
  end;
  procedure AddRows(List: TStringList; const Kind: string);
  var I: Integer; B: TCountInfo; S: string;
  begin
    Rows.Clear;
    for I := 0 to List.Count - 1 do
    begin
      B := TCountInfo(List.Objects[I]);
      if Kind = 'country' then
        S := List[I] + #9 + IntToStr(B.Count) + #9 + IntToStr(B.Confirmed) +
          #9 + IntToStr(B.Members.Count) + #9 + DateToStr(B.FirstDate) +
          #9 + DateToStr(B.LastDate)
      else if Kind = 'members' then
        S := List[I] + #9 + IntToStr(B.Count) + #9 + IntToStr(B.Members.Count)
      else
        S := List[I] + #9 + IntToStr(B.Count) + #9 + IntToStr(B.Confirmed);
      Rows.Add(S);
    end;
  end;
begin
  while FPages.PageCount > 0 do FPages.Pages[0].Free;
  Calls := TStringList.Create;
  Countries := TStringList.Create;
  Continents := TStringList.Create;
  CQZones := TStringList.Create;
  ITUZones := TStringList.Create;
  ByBand := TStringList.Create;
  ByMode := TStringList.Create;
  ByCountry := TStringList.Create;
  ByContinent := TStringList.Create;
  ByCQZone := TStringList.Create;
  ByITUZone := TStringList.Create;
  ByYear := TStringList.Create;
  ByMonth := TStringList.Create;
  ByHour := TStringList.Create;
  ByCountryBand := TStringList.Create;
  ByZoneBand := TStringList.Create;
  Rows := TStringList.Create;
  Summary := TStringList.Create;
  try
    Calls.Sorted := True; Calls.Duplicates := dupIgnore;
    Countries.Sorted := True; Countries.Duplicates := dupIgnore;
    Continents.Sorted := True; Continents.Duplicates := dupIgnore;
    CQZones.Sorted := True; CQZones.Duplicates := dupIgnore;
    ITUZones.Sorted := True; ITUZones.Duplicates := dupIgnore;
    BandFilter := '';
    if FBandFilter.ItemIndex > 0 then BandFilter := FBandFilter.Text;
    ModeFilter := '';
    if FModeFilter.ItemIndex > 0 then ModeFilter := FModeFilter.Text;
    YearFilter := '';
    if FYearFilter.ItemIndex > 0 then YearFilter := FYearFilter.Text;
    Count := 0;
    ConfirmedCount := 0;
    for Index := 0 to High(FEntries) do
    begin
      Entry := FEntries[Index];
      Band := Entry.Band;
      if Band = '' then Band := 'Unknown';
      if ((BandFilter <> '') and (Band <> BandFilter)) or
         ((ModeFilter <> '') and (Entry.Mode <> ModeFilter)) or
         ((YearFilter <> '') and (IntToStr(Entry.Year) <> YearFilter)) then
        Continue;
      Inc(Count);
      if Entry.QSLReceived then Inc(ConfirmedCount);
      if Entry.Callsign <> '' then Calls.Add(Entry.Callsign);
      if Entry.Country <> '' then Countries.Add(Entry.Country);
      if Entry.Continent <> '' then Continents.Add(Entry.Continent);
      if Entry.CQZone <> '' then CQZones.Add(Entry.CQZone);
      if Entry.ITUZone <> '' then ITUZones.Add(Entry.ITUZone);
      AddStat(ByBand, Band, Entry.Country, Entry.QSODate, Entry.QSLReceived);
      AddStat(ByMode, Entry.Mode, Entry.Country, Entry.QSODate, Entry.QSLReceived);
      AddStat(ByCountry, Entry.Country, Band, Entry.QSODate, Entry.QSLReceived);
      AddStat(ByContinent, Entry.Continent, Entry.Country, Entry.QSODate, Entry.QSLReceived);
      AddStat(ByCQZone, Entry.CQZone, Entry.Country, Entry.QSODate, Entry.QSLReceived);
      AddStat(ByITUZone, Entry.ITUZone, Entry.Country, Entry.QSODate, Entry.QSLReceived);
      if (Entry.Country <> '') and (Entry.Band <> '') then
      begin
        Bucket := GetBucket(ByCountryBand, Entry.Country + #1 + Entry.Band);
        Inc(Bucket.Count);
      end;
      if (Entry.CQZone <> '') and (Entry.Band <> '') then
      begin
        Bucket := GetBucket(ByZoneBand, Entry.CQZone + #1 + Entry.Band);
        Inc(Bucket.Count);
      end;
      if Entry.Year > 0 then
      begin
        AddStat(ByYear, IntToStr(Entry.Year), '', Entry.QSODate, Entry.QSLReceived);
        AddStat(ByMonth, Format('%.2d', [Entry.Month]), '', Entry.QSODate, Entry.QSLReceived);
        AddStat(ByHour, Format('%.2d', [Entry.Hour]), '', Entry.QSODate, Entry.QSLReceived);
      end;
    end;
    Summary.Add('QSOs' + #9 + IntToStr(Count));
    Summary.Add('Unique callsigns' + #9 + IntToStr(Calls.Count));
    Summary.Add('QSOs marked QSL received' + #9 + IntToStr(ConfirmedCount));
    Summary.Add('Estimated countries worked' + #9 + IntToStr(Countries.Count));
    Summary.Add('Estimated continents worked' + #9 + IntToStr(Continents.Count));
    Summary.Add('Estimated CQ zones worked' + #9 + IntToStr(CQZones.Count));
    Summary.Add('Estimated ITU zones worked' + #9 + IntToStr(ITUZones.Count));
    Summary.Add('Country, continent and zone values come from the configured callsign lookup.');
    Summary.Add('QSL received counts are per QSO; they do not represent award credits.');
    AddTablePage('Overview', ['Statistic', 'Value'], Summary);

    AddRows(ByBand, 'members');
    AddTablePage('Bands', ['Band', 'QSOs', 'Estimated countries'], Rows);
    AddRows(ByMode, 'members');
    AddTablePage('Modes', ['Mode', 'QSOs', 'Estimated countries'], Rows);
    AddRows(ByCountry, 'country');
    AddTablePage('Countries', ['Country (estimated)', 'QSOs', 'QSL received QSOs',
      'Bands', 'First QSO', 'Last QSO'], Rows);
    Rows.Clear;
    SetLength(MatrixHeaders, Length(MatrixBands) + 1);
    MatrixHeaders[0] := 'Country (estimated)';
    for BandIndex := 0 to High(MatrixBands) do
      MatrixHeaders[BandIndex + 1] := MatrixBands[BandIndex];
    for Index := 0 to ByCountry.Count - 1 do
    begin
      MatrixName := ByCountry[Index];
      MatrixRow := MatrixName;
      for BandIndex := 0 to High(MatrixBands) do
      begin
        MatrixKey := MatrixName + #1 + MatrixBands[BandIndex];
        Count := ByCountryBand.IndexOf(MatrixKey);
        if Count >= 0 then
          MatrixRow := MatrixRow + #9 + IntToStr(TCountInfo(ByCountryBand.Objects[Count]).Count)
        else
          MatrixRow := MatrixRow + #9 + '-';
      end;
      Rows.Add(MatrixRow);
    end;
    AddTablePage('DXCC x Band', MatrixHeaders, Rows);
    Rows.Clear;
    SetLength(MatrixHeaders, Length(MatrixBands) + 1);
    MatrixHeaders[0] := 'CQ Zone (estimated)';
    for BandIndex := 0 to High(MatrixBands) do
      MatrixHeaders[BandIndex + 1] := MatrixBands[BandIndex];
    for Index := 0 to ByCQZone.Count - 1 do
    begin
      MatrixName := ByCQZone[Index];
      MatrixRow := MatrixName;
      for BandIndex := 0 to High(MatrixBands) do
      begin
        MatrixKey := MatrixName + #1 + MatrixBands[BandIndex];
        Count := ByZoneBand.IndexOf(MatrixKey);
        if Count >= 0 then
          MatrixRow := MatrixRow + #9 + IntToStr(TCountInfo(ByZoneBand.Objects[Count]).Count)
        else
          MatrixRow := MatrixRow + #9 + '-';
      end;
      Rows.Add(MatrixRow);
    end;
    AddTablePage('CQ Zone x Band', MatrixHeaders, Rows);
    AddRows(ByContinent, 'members');
    AddTablePage('Continents', ['Continent', 'QSOs', 'Estimated countries'], Rows);
    AddRows(ByCQZone, 'members');
    AddTablePage('CQ Zones', ['CQ Zone (estimated)', 'QSOs', 'Estimated countries'], Rows);
    AddRows(ByITUZone, 'members');
    AddTablePage('ITU Zones', ['ITU Zone (estimated)', 'QSOs', 'Estimated countries'], Rows);
    AddRows(ByYear, 'plain');
    AddTablePage('Years', ['Year', 'QSOs', 'QSL received QSOs'], Rows);
    AddRows(ByMonth, 'plain');
    AddTablePage('Months', ['Month (UTC)', 'QSOs', 'QSL received QSOs'], Rows);
    AddRows(ByHour, 'plain');
    AddTablePage('UTC Hours', ['Hour', 'QSOs', 'QSL received QSOs'], Rows);
  finally
    Calls.Free;
    Countries.Free;
    Continents.Free;
    CQZones.Free;
    ITUZones.Free;
    FreeBuckets(ByBand);
    FreeBuckets(ByMode);
    FreeBuckets(ByCountry);
    FreeBuckets(ByContinent);
    FreeBuckets(ByCQZone);
    FreeBuckets(ByITUZone);
    FreeBuckets(ByYear);
    FreeBuckets(ByMonth);
    FreeBuckets(ByHour);
    FreeBuckets(ByCountryBand);
    FreeBuckets(ByZoneBand);
    Rows.Free;
    Summary.Free;
  end;
end;

end.
