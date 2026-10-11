unit DXDataSQLite;

{$mode objfpc}{$H+}

interface

uses
  Classes, Contnrs, SysUtils, Generics.Collections,
  mormot.core.base,
  mormot.core.unicode,
  mormot.db.raw.sqlite3,
  mormot.db.raw.sqlite3.static,
  mormot.orm.core,
  mormot.rest.sqlite3;

type
  { Keep these as Int64: mORMot maps TDateTime ORM properties to ISO text.
    Date stores the TDate day number; Time stores milliseconds since midnight. }
  TOrmContacts = class(TOrm)
  private
    FDate: Int64;
    FTime: Int64;
    FMHz: Double;
    FMode: RawUtf8;
    FCallsign: RawUtf8;
    FRSTs: RawUtf8;
    FRSTr: RawUtf8;
    FQSLSent: Boolean;
    FQSLReceived: Boolean;
    FName: RawUtf8;
    FQTH: RawUtf8;
    FComment: RawUtf8;
  published
    property Date: Int64 read FDate write FDate;
    property Time: Int64 read FTime write FTime;
    property MHz: Double read FMHz write FMHz;
    property Mode: RawUtf8 read FMode write FMode;
    property Callsign: RawUtf8 read FCallsign write FCallsign;
    property RSTs: RawUtf8 read FRSTs write FRSTs;
    property RSTr: RawUtf8 read FRSTr write FRSTr;
    property QSLSent: Boolean read FQSLSent write FQSLSent;
    property QSLReceived: Boolean read FQSLReceived write FQSLReceived;
    property Name: RawUtf8 read FName write FName;
    property QTH: RawUtf8 read FQTH write FQTH;
    property Comment: RawUtf8 read FComment write FComment;
  end;

  EInvalidDXRecordException = class(Exception);
  EInvalidIdException = class(Exception);

  TDXDataFieldType = (
    DXDate = 0,
    DXTime = 1,
    DXMHz = 2,
    DXMode = 3,
    DXCallsign = 4,
    DXRSTs = 5,
    DXRSTr = 6,
    DXQSLSent = 7,
    DXQSLReceived = 8,
    DXName = 9,
    DXQTH = 10,
    DXComment = 11
    );

  TDXDataRecord = class
  private
    FDate: TDate;
    FTime: TTime;
    FMHz: Single;
    FMode: string;
    FCallsign: string;
    FRSTs: string;
    FRSTr: string;
    FQSLSent: Boolean;
    FQSLReceived: Boolean;
    FName: string;
    FQTH: string;
    FComment: string;
  public
    property Date: TDate read FDate write FDate;
    function DateToString(FormatSettings: TFormatSettings): string;
    procedure DateFromString(const Value: string; FormatSettings: TFormatSettings);

    property Time: TTime read FTime write FTime;
    function TimeToString(FormatSettings: TFormatSettings): string;
    procedure TimeFromString(const Value: string; FormatSettings: TFormatSettings);

    property MHz: Single read FMHz write FMHz;
    function MHzToString: string;
    procedure MHzFromString(const Value: string);

    property Mode: string read FMode write FMode;
    function ModeToString: string;
    procedure ModeFromString(const Value: string);

    property Callsign: string read FCallsign write FCallsign;
    function CallsignToString: string;
    procedure CallsignFromString(const Value: string);

    property RSTs: string read FRSTs write FRSTs;
    function RSTsToString: string;
    procedure RSTsFromString(const Value: string);

    property RSTr: string read FRSTr write FRSTr;
    function RSTrToString: string;
    procedure RSTrFromString(const Value: string);

    property QSLSent: Boolean read FQSLSent write FQSLSent;
    function QSLSentToString: string;
    procedure QSLSentFromString(const Value: string);

    property QSLReceived: Boolean read FQSLReceived write FQSLReceived;
    function QSLReceivedToString: string;
    procedure QSLReceivedFromString(const Value: string);

    property Name: string read FName write FName;
    function NameToString: string;
    procedure NameFromString(const Value: string);

    property QTH: string read FQTH write FQTH;
    function QTHToString: string;
    procedure QTHFromString(const Value: string);

    property Comment: string read FComment write FComment;
    function CommentToString: string;
    procedure CommentFromString(const Value: string);
  end;

  TDXDataRecordId = Int64;
  TDXDataRecordIdArray = array of TDXDataRecordId;
  TDXDataRecordCache = specialize TDictionary<TDXDataRecordId, TDXDataRecord>;
  TDXDataRecordEnumerator = class;
  TDXDatabase = class;

  { TDXDataSet Interface }

  TDXDataSet = class
  private
    FDatabase: TDXDatabase;
    FDataRecordIds: TDXDataRecordIdArray;

  public
    constructor Create(Database: TDXDatabase; Ids: array of TDXDataRecordId);
    function Size: SizeInt;
    function GetId(Index: SizeInt): TDXDataRecordId;
    function GetData(Index: SizeInt): TDXDataRecord;
    function GetEnumerator: TDXDataRecordEnumerator;
  end;

  { TDXDataRecordEnumerator Interface }

  TDXDataRecordEnumerator = class
  private
    FDataSet: TDXDataSet;
    FIndex: SizeInt;

  private
    function GetCurrent: TDXDataRecord;

  public
    constructor Create(DataSet: TDXDataSet);
    function MoveNext: Boolean;
    property Current: TDXDataRecord read GetCurrent;
  end;

  { TDXDatabaseFilter Interface }
  TTernary = (
    TYFalse,
    TYTrue,
    TYEither
    );

  TDXDatabaseFilter = record
    QSLSent: TTernary;
    QSLReceived: TTernary;
    Callsign: string;
    Name: string;
    QTH: string;
    Comment: string;
  end;

  { TDXDatabase Interface }

  TDXDatabase = class
  private
  private
    FDatabasePath: TFileName;
    FModel: TOrmModel;
    FServer: TRestServerDB;
    FDataRecords: TDXDataRecordCache;
    FBatchAddedIds: TDXDataRecordIdArray;
    FIdCount: SizeInt;
    FFormatSettings: TFormatSettings;
    FModified: Boolean;
    FBatchActive: Boolean;
    FBatchStartIdCount: SizeInt;
    FBatchWasModified: Boolean;
    procedure EnsureOpen;
    procedure EnsureIdListCapacity;
    procedure AddCachedRecord(Id: TDXDataRecordId; DataRecord: TDXDataRecord);

  private
  public
    constructor Create(const DatabasePath: TFileName);
    destructor Destroy; override;

    function Size: SizeInt;
    function Get(Id: TDXDataRecordId): TDXDataRecord;
    function List(SortColumn: Integer = 1;
      SortAscending: Boolean = True): TDXDataSet;
    { Loads all contacts in one ORM query and primes the in-memory record cache. }
    function LoadAll: TDXDataSet;
    function Filter(const DatabaseFilter: TDXDatabaseFilter;
      SortColumn: Integer = 1; SortAscending: Boolean = True): TDXDataSet;
    { Invalidates DataSets and Enumerators }
    procedure Remove(Id: TDXDataRecordId);
    procedure RemoveRecords(const Ids: TDXDataRecordIdArray);
    { Invalidates DataSets and Enumerators }
    procedure Add(NewRecord: TDXDataRecord);
    procedure Update(Id: TDXDataRecordId; UpdatedRecord: TDXDataRecord);
    procedure UpdateQSLStatus(const Ids: TDXDataRecordIdArray;
      UpdateSent, Sent, UpdateReceived, Received: Boolean);
    procedure BeginBatch;
    procedure CommitBatch;
    procedure RollbackBatch;
    procedure Open;
    procedure Close;
    procedure Save;

    property Modified: Boolean read FModified;
    property Path: TFileName read FDatabasePath;
    property FormatSettings: TFormatSettings read FFormatSettings;
  end;

implementation

uses StrUtils;

const
  YesSymbol: Char = '+';
  NoSymbol: Char = '-';

  MillisecondsPerDay = 86400000;

{ TDXDataRecord Implementation }

function TDXDataRecord.DateToString(FormatSettings: TFormatSettings): string;
begin
  Result := DateToStr(FDate, FormatSettings);
end;

procedure TDXDataRecord.DateFromString(const Value: string;
  FormatSettings: TFormatSettings);
begin
  FDate := StrToDate(Value, FormatSettings);
end;

function TDXDataRecord.TimeToString(FormatSettings: TFormatSettings): string;
begin
  Result := TimeToStr(FTime, FormatSettings);
end;

procedure TDXDataRecord.TimeFromString(const Value: string;
  FormatSettings: TFormatSettings);
begin
  FTime := StrToTime(Value, FormatSettings);
end;

function TDXDataRecord.MHzToString: string;
begin
  Result := IfThen(FMHz = 0.0, '', FloatToStrF(FMHz, ffFixed, 0, 4));
end;

procedure TDXDataRecord.MHzFromString(const Value: string);
begin
  FMHz := StrToFloatDef(Value, 0.0);
end;

function TDXDataRecord.ModeToString: string;
begin
  Result := FMode;
end;

procedure TDXDataRecord.ModeFromString(const Value: string);
begin
  FMode := Value;
end;

function TDXDataRecord.CallsignToString: string;
begin
  Result := FCallsign;
end;

procedure TDXDataRecord.CallsignFromString(const Value: string);
begin
  FCallsign := Value;
end;

function TDXDataRecord.RSTsToString: string;
begin
  Result := FRSTs;
end;

procedure TDXDataRecord.RSTsFromString(const Value: string);
begin
  FRSTs := Value;
end;

function TDXDataRecord.RSTrToString: string;
begin
  Result := FRSTr;
end;

procedure TDXDataRecord.RSTrFromString(const Value: string);
begin
  FRSTr := Value;
end;

function TDXDataRecord.QSLSentToString: string;
begin
  Result := IfThen(FQSLSent, YesSymbol, NoSymbol);
end;

procedure TDXDataRecord.QSLSentFromString(const Value: string);
begin
  FQSLSent := (Value = YesSymbol);
end;

function TDXDataRecord.QSLReceivedToString: string;
begin
  Result := IfThen(FQSLReceived, YesSymbol, NoSymbol);
end;

procedure TDXDataRecord.QSLReceivedFromString(const Value: string);
begin
  FQSLReceived := (Value = YesSymbol);
end;

function TDXDataRecord.NameToString: string;
begin
  Result := FName;
end;

procedure TDXDataRecord.NameFromString(const Value: string);
begin
  FName := Value;
end;

function TDXDataRecord.QTHToString: string;
begin
  Result := FQTH;
end;

procedure TDXDataRecord.QTHFromString(const Value: string);
begin
  FQTH := Value;
end;

function TDXDataRecord.CommentToString: string;
begin
  Result := FComment;
end;

procedure TDXDataRecord.CommentFromString(const Value: string);
begin
  FComment := Value;
end;

{ TDXDataSet Implementation }

constructor TDXDataSet.Create(Database: TDXDatabase; Ids: array of TDXDataRecordId);
begin
  FDatabase := Database;
  SetLength(FDataRecordIds, Length(Ids));
  if Length(Ids) > 0 then
    Move(Ids[0], FDataRecordIds[0], Length(Ids) * SizeOf(TDXDataRecordId));
end;

function TDXDataSet.Size: SizeInt;
begin
  Result := Length(FDataRecordIds);
end;

function TDXDataSet.GetId(Index: SizeInt): TDXDataRecordId;
begin
  Result := FDataRecordIds[Index];
end;

function TDXDataSet.GetData(Index: SizeInt): TDXDataRecord;
begin
  Result := FDatabase.Get(FDataRecordIds[Index]);
end;

function TDXDataSet.GetEnumerator: TDXDataRecordEnumerator;
begin
  Result := TDXDataRecordEnumerator.Create(Self);
end;

{ TDXDataRecordEnumerator Implementation }

constructor TDXDataRecordEnumerator.Create(DataSet: TDXDataSet);
begin
  FDataSet := DataSet;
  FIndex := -1;
end;

function TDXDataRecordEnumerator.GetCurrent: TDXDataRecord;
begin
  Result := FDataSet.GetData(FIndex);
end;

function TDXDataRecordEnumerator.MoveNext: Boolean;
begin
  Result := FIndex < (FDataSet.Size - 1);
  if Result then
    Inc(FIndex);
end;

{ TDXDatabase Implementation }

function CreateFormatSettings: TFormatSettings;
begin
  Result := Default(TFormatSettings);
  GetLocaleFormatSettings(0, Result);
  Result.DateSeparator := '.';
  Result.ShortDateFormat := 'yyyy.mm.dd';
  Result.TimeSeparator := ':';
  Result.LongTimeFormat := 'hh:nn';
end;

function Boolify(Value: TTernary): Boolean;
begin
  Result := Value = TYTrue;
end;

function SqlStringLiteral(const Value: string): RawUtf8;
begin
  Result := '''' + StringToUtf8(
    StringReplace(Value, '''', '''''', [rfReplaceAll])) + '''';
end;

procedure AppendContainsFilter(var SQL: RawUtf8; const ColumnName: RawUtf8;
  const Value: string);
begin
  if Value <> '' then
    SQL := SQL + ' AND instr(lower(' + ColumnName + '), lower(' +
      SqlStringLiteral(Value) + ')) > 0';
end;

constructor TDXDatabase.Create(const DatabasePath: TFileName);
begin
  inherited Create;
  FDatabasePath := DatabasePath;
  FFormatSettings := CreateFormatSettings;
  FModel := nil;
  FServer := nil;
  FDataRecords := TDXDataRecordCache.Create;
  FIdCount := 0;
  FModified := False;
end;

destructor TDXDatabase.Destroy;
begin
  Close;
  FreeAndNil(FDataRecords);
  inherited Destroy;
end;

procedure TDXDatabase.EnsureOpen;
begin
  if FServer = nil then
    Open;
end;

procedure TDXDatabase.EnsureIdListCapacity;
var
  NewLength: SizeInt;
begin
  if FIdCount < Length(FBatchAddedIds) then Exit;
  if Length(FBatchAddedIds) = 0 then
    NewLength := 16
  else if Length(FBatchAddedIds) <= High(SizeInt) div 2 then
    NewLength := Length(FBatchAddedIds) * 2
  else
    raise EOutOfMemory.Create('Contact cache index capacity exceeded');
  SetLength(FBatchAddedIds, NewLength);
end;

procedure TDXDatabase.AddCachedRecord(Id: TDXDataRecordId;
  DataRecord: TDXDataRecord);
begin
  if FBatchActive then
    EnsureIdListCapacity;
  FDataRecords.Add(Id, DataRecord);
  if FBatchActive then
  begin
    FBatchAddedIds[FIdCount] := Id;
    Inc(FIdCount);
  end;
end;

procedure TDXDatabase.BeginBatch;
begin
  EnsureOpen;
  if FBatchActive then
    raise Exception.Create('A database batch is already active');
  if not FServer.Orm.TransactionBegin(TOrmContacts) then
    raise Exception.Create('Could not begin database batch');
  FBatchStartIdCount := FIdCount;
  FBatchWasModified := FModified;
  FBatchActive := True;
end;

procedure TDXDatabase.CommitBatch;
begin
  if not FBatchActive then
    raise Exception.Create('No database batch is active');
  FServer.Orm.Commit;
  FIdCount := FBatchStartIdCount;
  FBatchActive := False;
end;

procedure TDXDatabase.RollbackBatch;
var
  Index: SizeInt;
  Id: TDXDataRecordId;
  DataRecord: TDXDataRecord;
begin
  if not FBatchActive then Exit;
  FServer.Orm.RollBack;
  for Index := FBatchStartIdCount to FIdCount - 1 do
  begin
    Id := FBatchAddedIds[Index];
    if FDataRecords.TryGetValue(Id, DataRecord) then
    begin
      DataRecord.Free;
      FDataRecords.Remove(Id);
    end;
  end;
  FIdCount := FBatchStartIdCount;
  FModified := FBatchWasModified;
  FBatchActive := False;
end;

procedure TDXDatabase.Open;
begin
  Close;
  FModel := TOrmModel.Create([TOrmContacts], 'udxlog');
  try
    FServer := TRestServerDB.Create(FModel, FDatabasePath);
    { The model+filename constructor opens the database but does not create
      missing ORM tables. Initialize the schema before queries are issued. }
    FServer.CreateMissingTables;
    FIdCount := 0;
    FModified := False;
  except
    FreeAndNil(FServer);
    FreeAndNil(FModel);
    raise;
  end;
end;

procedure TDXDatabase.Close;
var
  DataRecord: TDXDataRecord;
begin
  for DataRecord in FDataRecords.Values do
    DataRecord.Free;
  FDataRecords.Clear;
  SetLength(FBatchAddedIds, 0);
  FIdCount := 0;
  FreeAndNil(FServer);
  FreeAndNil(FModel);
end;

procedure TDXDatabase.Save;
begin
  EnsureOpen;
  { mORMot commits writes as they are issued. }
  FModified := False;
end;

function TDXDatabase.Size: SizeInt;
begin
  EnsureOpen;
  Result := FServer.Orm.TableRowCount(TOrmContacts);
end;

function TDXDatabase.Get(Id: TDXDataRecordId): TDXDataRecord;
var
  OrmRecord: TOrmContacts;
begin
  EnsureOpen;
  if FDataRecords.TryGetValue(Id, Result) then
    Exit;

  OrmRecord := TOrmContacts.Create;
  try
    if not FServer.Orm.Retrieve(Id, OrmRecord) then
      raise EInvalidIdException.Create('Invalid Id specified');
    Result := TDXDataRecord.Create;
    try
      Result.Date := OrmRecord.Date;
      Result.Time := OrmRecord.Time / MillisecondsPerDay;
      Result.MHz := OrmRecord.MHz;
      Result.Mode := Utf8ToString(OrmRecord.Mode);
      Result.Callsign := Utf8ToString(OrmRecord.Callsign);
      Result.RSTs := Utf8ToString(OrmRecord.RSTs);
      Result.RSTr := Utf8ToString(OrmRecord.RSTr);
      Result.QSLSent := OrmRecord.QSLSent;
      Result.QSLReceived := OrmRecord.QSLReceived;
      Result.Name := Utf8ToString(OrmRecord.Name);
      Result.QTH := Utf8ToString(OrmRecord.QTH);
      Result.Comment := Utf8ToString(OrmRecord.Comment);
    except
      FreeAndNil(Result);
      raise;
    end;
  finally
    OrmRecord.Free;
  end;

  AddCachedRecord(Id, Result);
end;

function SortOrderSQL(SortColumn: Integer; SortAscending: Boolean): RawUtf8;
const
  SortFields: array[0..12] of RawUtf8 = (
    'ID', 'Date', 'Time', 'MHz', 'Mode', 'Callsign', 'RSTs', 'RSTr',
    'QSLSent', 'QSLReceived', 'Name', 'QTH', 'Comment');
var
  Direction: RawUtf8;
begin
  if SortColumn < Low(SortFields) then
    SortColumn := 1;
  if SortColumn > High(SortFields) then
    SortColumn := 1;
  if SortAscending then
    Direction := 'ASC'
  else
    Direction := 'DESC';
  if SortColumn = 1 then
    Result := ' ORDER BY Date ' + Direction + ', Time ' + Direction +
      ', ID ' + Direction
  else
    Result := ' ORDER BY ' + SortFields[SortColumn] + ' ' + Direction +
      ', ID ' + Direction;
end;

function TDXDatabase.List(SortColumn: Integer;
  SortAscending: Boolean): TDXDataSet;
var
  Values: TInt64DynArray;
  Ids: TDXDataRecordIdArray;
  Count, Index: SizeInt;
begin
  EnsureOpen;
  Count := FServer.DB.Execute('SELECT ID FROM Contacts' +
    SortOrderSQL(SortColumn, SortAscending), Values);
  SetLength(Ids, Count);
  for Index := 0 to Count - 1 do
    Ids[Index] := Values[Index];
  Result := TDXDataSet.Create(Self, Ids);
end;

function TDXDatabase.LoadAll: TDXDataSet;
var
  Rows: TObjectList;
  OrmRecord: TOrmContacts;
  DataRecord: TDXDataRecord;
  Ids: TDXDataRecordIdArray;
  Index: SizeInt;
  Id: TDXDataRecordId;
begin
  EnsureOpen;
  Rows := FServer.Orm.RetrieveList(TOrmContacts, '', [],
    'ID,Date,Time,MHz,Mode,Callsign,RSTs,RSTr,QSLSent,QSLReceived,Name,QTH,Comment');
  if Rows = nil then
    raise Exception.Create('Could not load contacts for statistics');
  try
    SetLength(Ids, Rows.Count);
    for Index := 0 to Rows.Count - 1 do
    begin
      OrmRecord := TOrmContacts(Rows[Index]);
      Id := OrmRecord.IDValue;
      if Id < 0 then
        raise Exception.Create('Database returned an invalid contact ID');
      if not FDataRecords.ContainsKey(Id) then
      begin
        DataRecord := TDXDataRecord.Create;
        DataRecord.Date := OrmRecord.Date;
        DataRecord.Time := OrmRecord.Time / MillisecondsPerDay;
        DataRecord.MHz := OrmRecord.MHz;
        DataRecord.Mode := Utf8ToString(OrmRecord.Mode);
        DataRecord.Callsign := Utf8ToString(OrmRecord.Callsign);
        DataRecord.RSTs := Utf8ToString(OrmRecord.RSTs);
        DataRecord.RSTr := Utf8ToString(OrmRecord.RSTr);
        DataRecord.QSLSent := OrmRecord.QSLSent;
        DataRecord.QSLReceived := OrmRecord.QSLReceived;
        DataRecord.Name := Utf8ToString(OrmRecord.Name);
        DataRecord.QTH := Utf8ToString(OrmRecord.QTH);
        DataRecord.Comment := Utf8ToString(OrmRecord.Comment);
        AddCachedRecord(Id, DataRecord);
      end;
      Ids[Index] := Id;
    end;
  finally
    Rows.Free;
  end;
  Result := TDXDataSet.Create(Self, Ids);
end;

function TDXDatabase.Filter(const DatabaseFilter: TDXDatabaseFilter;
  SortColumn: Integer; SortAscending: Boolean): TDXDataSet;
var
  SQL: RawUtf8;
  Values: TInt64DynArray;
  Ids: TDXDataRecordIdArray;
  Index, Count: SizeInt;
begin
  EnsureOpen;
  SQL := 'SELECT ID FROM Contacts WHERE 1=1';
  if DatabaseFilter.QSLSent <> TYEither then
    if Boolify(DatabaseFilter.QSLSent) then
      SQL := SQL + ' AND QSLSent = 1'
    else
      SQL := SQL + ' AND QSLSent = 0';
  if DatabaseFilter.QSLReceived <> TYEither then
    if Boolify(DatabaseFilter.QSLReceived) then
      SQL := SQL + ' AND QSLReceived = 1'
    else
      SQL := SQL + ' AND QSLReceived = 0';
  AppendContainsFilter(SQL, 'Callsign', DatabaseFilter.Callsign);
  AppendContainsFilter(SQL, 'Name', DatabaseFilter.Name);
  AppendContainsFilter(SQL, 'QTH', DatabaseFilter.QTH);
  AppendContainsFilter(SQL, 'Comment', DatabaseFilter.Comment);
  SQL := SQL + SortOrderSQL(SortColumn, SortAscending);
  Count := FServer.DB.Execute(SQL, Values);
  SetLength(Ids, Count);
  for Index := 0 to Count - 1 do
    Ids[Index] := Values[Index];
  Result := TDXDataSet.Create(Self, Ids);
end;

procedure TDXDatabase.Remove(Id: TDXDataRecordId);
var
  DataRecord: TDXDataRecord;
begin
  EnsureOpen;
  if not FDataRecords.ContainsKey(Id) then
    Get(Id); // also raises EInvalidIdException if the row does not exist
  if not FServer.Orm.Delete(TOrmContacts, Id) then
    raise EInvalidIdException.Create('Invalid Id specified');
  if FDataRecords.TryGetValue(Id, DataRecord) then
  begin
    DataRecord.Free;
    FDataRecords.Remove(Id);
  end;
  FModified := True;
end;

procedure TDXDatabase.RemoveRecords(const Ids: TDXDataRecordIdArray);
const
  IdsPerStatement = 500;
var
  SQL: RawUtf8;
  Index, ChunkStart, ChunkEnd: SizeInt;
  DataRecord: TDXDataRecord;
begin
  EnsureOpen;
  if Length(Ids) = 0 then Exit;

  if not FServer.Orm.TransactionBegin(TOrmContacts) then
    raise Exception.Create('Could not begin delete transaction');
  try
    Index := 0;
    while Index < Length(Ids) do
    begin
      ChunkStart := Index;
      ChunkEnd := Index + IdsPerStatement;
      if ChunkEnd > Length(Ids) then
        ChunkEnd := Length(Ids);
      SQL := 'DELETE FROM Contacts WHERE ID IN (';
      while Index < ChunkEnd do
      begin
        if Index > ChunkStart then
          SQL := SQL + ',';
        SQL := SQL + IntToStr(Ids[Index]);
        Inc(Index);
      end;
      SQL := SQL + ')';
      FServer.DB.Execute(SQL);
    end;
    FServer.Orm.Commit;
  except
    try
      FServer.Orm.RollBack;
    except
      { Keep the original delete error. }
    end;
    raise;
  end;

  for Index := 0 to Length(Ids) - 1 do
    if FDataRecords.TryGetValue(Ids[Index], DataRecord) then
    begin
      DataRecord.Free;
      FDataRecords.Remove(Ids[Index]);
    end;
  FModified := True;
end;

procedure TDXDatabase.Add(NewRecord: TDXDataRecord);
var
  OrmRecord: TOrmContacts;
  Id: TDXDataRecordId;
begin
  EnsureOpen;
  OrmRecord := TOrmContacts.Create;
  try
    OrmRecord.Date := Trunc(NewRecord.Date);
    OrmRecord.Time := Round(NewRecord.Time * MillisecondsPerDay);
    OrmRecord.MHz := NewRecord.MHz;
    OrmRecord.Mode := StringToUtf8(NewRecord.Mode);
    OrmRecord.Callsign := StringToUtf8(NewRecord.Callsign);
    OrmRecord.RSTs := StringToUtf8(NewRecord.RSTs);
    OrmRecord.RSTr := StringToUtf8(NewRecord.RSTr);
    OrmRecord.QSLSent := NewRecord.QSLSent;
    OrmRecord.QSLReceived := NewRecord.QSLReceived;
    OrmRecord.Name := StringToUtf8(NewRecord.Name);
    OrmRecord.QTH := StringToUtf8(NewRecord.QTH);
    OrmRecord.Comment := StringToUtf8(NewRecord.Comment);
    Id := FServer.Orm.Add(OrmRecord, True);
  finally
    OrmRecord.Free;
  end;
  AddCachedRecord(Id, NewRecord);
  FModified := True;
end;

procedure TDXDatabase.Update(Id: TDXDataRecordId; UpdatedRecord: TDXDataRecord);
var
  OrmRecord: TOrmContacts;
  OldRecord: TDXDataRecord;
begin
  EnsureOpen;
  OrmRecord := TOrmContacts.Create;
  try
    OrmRecord.IDValue := Id;
    OrmRecord.Date := Trunc(UpdatedRecord.Date);
    OrmRecord.Time := Round(UpdatedRecord.Time * MillisecondsPerDay);
    OrmRecord.MHz := UpdatedRecord.MHz;
    OrmRecord.Mode := StringToUtf8(UpdatedRecord.Mode);
    OrmRecord.Callsign := StringToUtf8(UpdatedRecord.Callsign);
    OrmRecord.RSTs := StringToUtf8(UpdatedRecord.RSTs);
    OrmRecord.RSTr := StringToUtf8(UpdatedRecord.RSTr);
    OrmRecord.QSLSent := UpdatedRecord.QSLSent;
    OrmRecord.QSLReceived := UpdatedRecord.QSLReceived;
    OrmRecord.Name := StringToUtf8(UpdatedRecord.Name);
    OrmRecord.QTH := StringToUtf8(UpdatedRecord.QTH);
    OrmRecord.Comment := StringToUtf8(UpdatedRecord.Comment);
    if not FServer.Orm.Update(OrmRecord) then
      raise EInvalidIdException.Create('Invalid Id specified');
  finally
    OrmRecord.Free;
  end;
  if FDataRecords.TryGetValue(Id, OldRecord) then
  begin
    if OldRecord <> UpdatedRecord then
    begin
      FDataRecords[Id] := UpdatedRecord;
      OldRecord.Free;
    end;
  end
  else
  begin
    AddCachedRecord(Id, UpdatedRecord);
  end;
  FModified := True;
end;

procedure TDXDatabase.UpdateQSLStatus(const Ids: TDXDataRecordIdArray;
  UpdateSent, Sent, UpdateReceived, Received: Boolean);
const
  IdsPerStatement = 500;
var
  SQL, Assignments: RawUtf8;
  Index, ChunkStart, ChunkEnd: SizeInt;
  DataRecord: TDXDataRecord;
begin
  EnsureOpen;
  if (Length(Ids) = 0) or (not UpdateSent and not UpdateReceived) then
    Exit;

  Assignments := 'UPDATE Contacts SET ';
  if UpdateSent then
    if Sent then
      Assignments := Assignments + 'QSLSent = 1'
    else
      Assignments := Assignments + 'QSLSent = 0';
  if UpdateReceived then
  begin
    if UpdateSent then
      Assignments := Assignments + ', ';
    if Received then
      Assignments := Assignments + 'QSLReceived = 1'
    else
      Assignments := Assignments + 'QSLReceived = 0';
  end;

  if not FServer.Orm.TransactionBegin(TOrmContacts) then
    raise Exception.Create('Could not begin QSL update transaction');
  try
    Index := 0;
    while Index < Length(Ids) do
    begin
      ChunkStart := Index;
      ChunkEnd := Index + IdsPerStatement;
      if ChunkEnd > Length(Ids) then
        ChunkEnd := Length(Ids);
      SQL := Assignments + ' WHERE ID IN (';
      while Index < ChunkEnd do
      begin
        if Index > ChunkStart then
          SQL := SQL + ',';
        SQL := SQL + IntToStr(Ids[Index]);
        Inc(Index);
      end;
      SQL := SQL + ')';
      FServer.DB.Execute(SQL);
    end;
    FServer.Orm.Commit;
  except
    try
      FServer.Orm.RollBack;
    except
      { Keep the original update error. }
    end;
    raise;
  end;

  for Index := 0 to Length(Ids) - 1 do
    if FDataRecords.TryGetValue(Ids[Index], DataRecord) then
    begin
      if UpdateSent then
        DataRecord.QSLSent := Sent;
      if UpdateReceived then
        DataRecord.QSLReceived := Received;
    end;
  FModified := True;
end;

end.
