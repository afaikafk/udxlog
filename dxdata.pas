unit DXData;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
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
    FRSTs: Integer;
    FRSTr: Integer;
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

    property RSTs: Integer read FRSTs write FRSTs;
    function RSTsToString: string;
    procedure RSTsFromString(const Value: string);

    property RSTr: Integer read FRSTr write FRSTr;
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

  TDXDataRecordId = SizeInt;
  TDXDataRecordIdArray = array of TDXDataRecordId;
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
    type
    TDXDataRecordArray = array of TDXDataRecord;

  private
    FDatabasePath: TFileName;
    FDataRecords: TDXDataRecordArray;
    FDataRecordIds: TDXDataRecordIdArray;
    FIdCount: SizeInt;
    FDataRecordCount: SizeInt;
    FFormatSettings: TFormatSettings;
    FModified: Boolean;

  private
    function FindIndex(Id: TDXDataRecordId): SizeInt;

  public
    constructor Create(const DatabasePath: TFileName);
    destructor Destroy; override;

    function Size: SizeInt;
    function Get(Id: TDXDataRecordId): TDXDataRecord;
    function List: TDXDataSet;
    function Filter(const DatabaseFilter: TDXDatabaseFilter): TDXDataSet;
    { Invalidates DataSets and Enumerators }
    procedure Remove(Id: TDXDataRecordId);
    { Invalidates DataSets and Enumerators }
    procedure Add(NewRecord: TDXDataRecord);
    procedure Update(Id: TDXDataRecordId; UpdatedRecord: TDXDataRecord);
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
  RecordDelimiter: Char = ';';
  YesSymbol: Char = '+';
  NoSymbol: Char = '-';

  RecordFieldCount: SizeInt = 12;
  AllocationBatchSize: SizeInt = 1024;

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
  Result := IfThen(FRSTs = 0, '', IntToStr(FRSTs));
end;

procedure TDXDataRecord.RSTsFromString(const Value: string);
begin
  FRSTs := StrToIntDef(Value, 0);
end;

function TDXDataRecord.RSTrToString: string;
begin
  Result := IfThen(FRSTr = 0, '', IntToStr(FRSTr));
end;

procedure TDXDataRecord.RSTrFromString(const Value: string);
begin
  FRSTr := StrToIntDef(Value, 0);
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

function Boolify(Value: TTernary): Boolean;
begin
  Result := (Value = TTernary.TYTrue);
end;

function CreateFormatSettings: TFormatSettings;
begin
  Result := Default(TFormatSettings);
  GetLocaleFormatSettings(0, Result);
  Result.DateSeparator := '.';
  Result.ShortDateFormat := 'yyyy.mm.dd';
  Result.TimeSeparator := ':';
  Result.LongTimeFormat := 'hh:nn';
end;

function ParseDXDataRecord(const RawLine: string;
  const FormatSettings: TFormatSettings): TDXDataRecord;
var
  RawFields: TStringArray;
  ErrorMessage: string;
begin
  RawFields := RawLine.Split([RecordDelimiter]);
  if not (Length(RawFields) = RecordFieldCount) then
  begin
    ErrorMessage := format('Expected %d fields in DX record.', [RecordFieldCount]);
    raise EInvalidDXRecordException.Create(ErrorMessage);
  end;

  Result := TDXDataRecord.Create;
  Result.DateFromString(RawFields[Ord(TDXDataFieldType.DXDate)], FormatSettings);
  Result.TimeFromString(RawFields[Ord(TDXDataFieldType.DXTime)], FormatSettings);
  Result.MHzFromString(RawFields[Ord(TDXDataFieldType.DXMHz)]);
  Result.ModeFromString(RawFields[Ord(TDXDataFieldType.DXMode)]);
  Result.CallsignFromString(RawFields[Ord(TDXDataFieldType.DXCallsign)]);
  Result.RSTsFromString(RawFields[Ord(TDXDataFieldType.DXRSTs)]);
  Result.RSTrFromString(RawFields[Ord(TDXDataFieldType.DXRSTr)]);
  Result.QSLSentFromString(RawFields[Ord(TDXDataFieldType.DXQSLSent)]);
  Result.QSLReceivedFromString(RawFields[Ord(TDXDataFieldType.DXQSLReceived)]);
  Result.NameFromString(RawFields[Ord(TDXDataFieldType.DXName)]);
  Result.QTHFromString(RawFields[Ord(TDXDataFieldType.DXQTH)]);
  Result.CommentFromString(RawFields[Ord(TDXDataFieldType.DXComment)]);
end;

constructor TDXDatabase.Create(const DatabasePath: TFileName);
begin
  FIdCount := 0;
  FDataRecordCount := 0;
  FDatabasePath := DatabasePath;
  FFormatSettings := CreateFormatSettings;
  FModified := False;
end;

destructor TDXDatabase.Destroy;
var
  Index: SizeInt;
begin
  for Index := 0 to FIdCount - 1 do
    FreeAndNil(FDataRecords[FDataRecordIds[Index]]);
end;

function TDXDatabase.Size: SizeInt;
begin
  Result := FIdCount;
end;

function TDXDatabase.Get(Id: TDXDataRecordId): TDXDataRecord;
begin
  if (Id < 0) or (Id >= Length(FDataRecords)) then
    raise EInvalidIdException.Create('Invalid Id specified');

  if FDataRecords[Id] = nil then
    raise EInvalidIdException.Create('Invalid Id specified');

  Result := FDataRecords[Id];
end;

function TDXDatabase.List: TDXDataSet;
begin
  Result := TDXDataSet.Create(Self, Slice(FDataRecordIds, FIdCount));
end;

function TDXDatabase.Filter(const DatabaseFilter: TDXDatabaseFilter): TDXDataSet;
var
  Index: SizeInt;
  Id: TDXDataRecordId;
  Matches: TDXDataRecordIdArray;
  MatchCount: SizeInt;
  PassesFilter: Boolean;
begin
  MatchCount := 0;
  SetLength(Matches, FIdCount);
  for Index := 0 to FIdCount - 1 do
  begin
    Id := FDataRecordIds[Index];

    PassesFilter := True;
    if DatabaseFilter.QSLSent <> TTernary.TYEither then
      PassesFilter := PassesFilter and (FDataRecords[Id].QSLSent =
        Boolify(DatabaseFilter.QSLSent));

    if DatabaseFilter.QSLReceived <> TTernary.TYEither then
      PassesFilter := PassesFilter and (FDataRecords[Id].QSLReceived =
        Boolify(DatabaseFilter.QSLReceived));

    if not (DatabaseFilter.Callsign.IsEmpty) then
      PassesFilter := PassesFilter and
        AnsiContainsText(FDataRecords[Id].Callsign, DatabaseFilter.Callsign);

    if not (DatabaseFilter.Name.IsEmpty) then
      PassesFilter := PassesFilter and
        AnsiContainsText(FDataRecords[Id].Name, DatabaseFilter.Name);

    if not (DatabaseFilter.QTH.IsEmpty) then
      PassesFilter := PassesFilter and
        AnsiContainsText(FDataRecords[Id].QTH, DatabaseFilter.QTH);

    if not (DatabaseFilter.Comment.IsEmpty) then
      PassesFilter := PassesFilter and
        AnsiContainsText(FDataRecords[Id].Comment, DatabaseFilter.Comment);

    if PassesFilter then
    begin
      Matches[MatchCount] := Id;
      Inc(MatchCount);
    end;
  end;
  SetLength(Matches, MatchCount);
  Result := TDXDataSet.Create(Self, Matches);
end;

function TDXDatabase.FindIndex(Id: TDXDataRecordId): SizeInt;
var
  Index: SizeInt;
begin
  Result := -1;
  for Index := 0 to FIdCount - 1 do
  begin
    if FDataRecordIds[Index] = Id then
      Exit(Index);
  end;
end;

procedure TDXDatabase.Remove(Id: TDXDataRecordId);
var
  Index, CopySize: SizeInt;
begin
  if (Id < 0) or (Id >= Length(FDataRecords)) then
    raise EInvalidIdException.Create('Invalid Id specified');

  Index := FindIndex(Id);
  if Index = -1 then
    raise EInvalidIdException.Create('Invalid Id specified');

  CopySize := (FIdCount - Index - 1) * SizeOf(TDXDataRecordId);
  Move(FDataRecordIds[Index + 1], FDataRecordIds[Index], CopySize);
  Dec(FIdCount);
  FreeAndNil(FDataRecords[Id]);
  FModified := True;
end;

procedure TDXDatabase.Add(NewRecord: TDXDataRecord);
begin
  if Length(FDataRecords) = FDataRecordCount then
    SetLength(FDataRecords, FDataRecordCount + AllocationBatchSize);

  if Length(FDataRecordIds) = FIdCount then
    SetLength(FDataRecordIds, FIdCount + AllocationBatchSize);

  FDataRecords[FDataRecordCount] := NewRecord;
  FDataRecordIds[FIdCount] := FDataRecordCount;
  Inc(FDataRecordCount);
  Inc(FIdCount);
  FModified := True;
end;

procedure TDXDatabase.Update(Id: TDXDataRecordId; UpdatedRecord: TDXDataRecord);
var
  Index: SizeInt;
begin
  if (Id < 0) or (Id >= Length(FDataRecords)) then
    raise EInvalidIdException.Create('Invalid Id specified');

  Index := FindIndex(Id);
  if Index = -1 then
    raise EInvalidIdException.Create('Invalid Id specified');

  { Delete old entry before replacing it with the new one, if it wasn't an
    in-place modification }
  if UpdatedRecord <> FDataRecords[Id] then
  begin
    FreeAndNil(FDataRecords[Id]);
    FDataRecords[Id] := UpdatedRecord;
  end;
  FModified := True;
end;

procedure TDXDatabase.Open;
var
  RawLines: TStringList;
  Index: SizeInt;
  DXDataRecord: TDXDataRecord;
begin
  Close;
  RawLines := TStringList.Create;
  try
    RawLines.LoadFromFile(FDatabasePath);
    for Index := 0 to RawLines.Count - 1 do
    begin
      try
        DXDataRecord := ParseDXDataRecord(RawLines[Index], FFormatSettings);
        { Ownership over the record is transferred to the database }
        Add(DXDataRecord);
      except
        on E: EInvalidDXRecordException do
        begin
          DXDataRecord.Free;
          raise;
        end;
      end;
    end;
  finally
    RawLines.Free;
  end;
  FModified := False;
end;

procedure TDXDatabase.Close;
var
  Index: SizeInt;
begin
  for Index := 0 to FIdCount - 1 do
    FreeAndNil(FDataRecords[FDataRecordIds[Index]]);
  SetLength(FDataRecords, 0);
  SetLength(FDataRecordIds, 0);
  FDataRecordCount := 0;
  FIdCount := 0;
end;

procedure TDXDatabase.Save;
var
  Index: SizeInt;
  Id: TDXDataRecordId;
  Output: TStringList;
  Serialized: string;
begin
  Output := TStringList.Create;
  try
    for Index := 0 to FIdCount - 1 do
    begin
      Id := FDataRecordIds[Index];
      Serialized := FDataRecords[Id].DateToString(FFormatSettings) +
        RecordDelimiter + FDataRecords[Id].TimeToString(FFormatSettings) +
        RecordDelimiter + FDataRecords[Id].MHzToString + RecordDelimiter +
        FDataRecords[Id].ModeToString + RecordDelimiter +
        FDataRecords[Id].CallsignToString + RecordDelimiter +
        FDataRecords[Id].RSTsToString + RecordDelimiter +
        FDataRecords[Id].RSTrToString + RecordDelimiter +
        FDataRecords[Id].QSLSentToString + RecordDelimiter +
        FDataRecords[Id].QSLReceivedToString + RecordDelimiter +
        FDataRecords[Id].NameToString + RecordDelimiter +
        FDataRecords[Id].QTHToString + RecordDelimiter +
        FDataRecords[Id].CommentToString + RecordDelimiter;

      Output.Add(Serialized);
    end;
    Output.SaveToFile(FDatabasePath);
    FModified := False;
  finally
    Output.Free;
  end;
end;

end.
