unit CountryFile;

{$mode objfpc}{$H+}

interface

uses SysUtils, Variants, Trie;

type
  EInvalidCountryRecordException = class(Exception);
  EDXCCRecordNotFoundException = class(Exception);

  TFieldType = (
    Country = 0,
    CQZone = 1,
    ITUZone = 2,
    Continent = 3,
    Latitude = 4,
    Longitude = 5,
    LocalTimeOffsetFromGMT = 6,
    PrimaryPrefix = 7,
    AliasPrefixes = 8
    );

  TLocationOverride = record
    Field: TFieldType;
    Value: Variant;
  end;

  TLocationOverrideArray = array of TLocationOverride;

  TAliasRecord = record
    Prefix: string;
    IsFullCalsign: Boolean;
    LocationOverrides: TLocationOverrideArray;
  end;

  TAliasRecordArray = array of TAliasRecord;

  TDXCCRecord = class
    Country: string;
    CQZone: Integer;
    ITUZone: Integer;
    Continent: string;
    Latitude: Single;
    Longitude: Single;
    LocalTimeOffsetFromGMT: Single;
    PrimaryPrefix: string;
    AliasPrefixes: TAliasRecordArray;
  end;

  TDXCCRecordArray = array of TDXCCRecord;

  TDXCCLookupData = record
    RecordIndex: SizeInt;
    AliasIndex: SizeInt;
  end;

  TCountryFile = class
  private
    type
    TDXCCTrie = specialize TTrie<SizeInt>;

  private
    FDXCCRecords: TDXCCRecordArray;
    FDXCCLUT: TDXCCTrie;

  private
    procedure PopulateLookupTable();

  public
    constructor Create(const Path: TFileName);
    destructor Destroy; override;

    function Count: SizeInt;
    function Get(RecordIndex: SizeInt): TDXCCRecord;
    function Find(const Callsign: string): TDXCCLookupData;
  end;

implementation

uses Classes, Math, StrUtils, ChunkStreamReader;

type
  TOverrideData = record
    StartIndex: SizeInt;
    EndIndex: SizeInt;
    Data: string;
  end;

  TOverrideIndicator = (
    CQZoneOpen = '(',
    CQZoneClose = ')',
    LatitudeLongitudeOpen = '<',
    LatitudeLongitudeClose = '>',
    ITUZoneOpen = '[',
    ITUZoneClose = ']',
    ContinentOpen = '{',
    ContinentClose = '}',
    LocalTimeOffsetFromGMTOpenClose = '~'
    );

const
  LatitudeLongitudeDelimiter = '/';
  AliasDelimiter: Char = ',';
  FieldDelimiter: Char = ':';
  RecordDelimiter: Char = ';';
  ExactPrefixIndicator: Char = '=';

  MissingDXCCIndex: SizeInt = -1;
  RecordFieldCount: SizeInt = 9;

  AliasAllocationBatchSize: SizeInt = 16;
  RecordAllocationBatchSize: SizeInt = 512;
  RecordIndexMultiplier: SizeInt = 100000;

function PackIndex(const UnpackedData: TDXCCLookupData): SizeInt;
begin
  Result := UnpackedData.RecordIndex * RecordIndexMultiplier + UnpackedData.AliasIndex;
end;

function UnpackIndex(PackedData: SizeInt): TDXCCLookupData;
begin
  Result.AliasIndex := PackedData mod RecordIndexMultiplier;
  Result.RecordIndex := (PackedData - Result.AliasIndex) div RecordIndexMultiplier;
end;

function GetOverrideData(const OpenIndicator, CloseIndicator: TOverrideIndicator;
  const RawAlias: string): TOverrideData;
begin
  Result.StartIndex := PosEx(Char(OpenIndicator), RawAlias);
  Result.EndIndex := PosEx(Char(CloseIndicator), RawAlias, Result.StartIndex + 1);
  if not (Result.StartIndex = Result.EndIndex) then
    Result.Data := RawAlias.Substring(Result.StartIndex, Result.EndIndex -
      Result.StartIndex - 1)
  else
    Result.Data := '';
end;

procedure ParseAliasRecord(const RawAlias: string; var Destination: TAliasRecord);
var
  PrefixStartIndex, PrefixEndIndex, OverrideCount: SizeInt;
  CQZoneOverride, ITUZoneOverride, ContinentOverride, LocalTimeOffsetFromGMTOverride,
  LatitudeLongitudeOverride: TOverrideData;
  RawLatitudeLongitude: TStringArray;
begin
  Destination.IsFullCalsign := (RawAlias[1] = ExactPrefixIndicator);
  PrefixStartIndex := IfThen(Destination.IsFullCalsign, 1, 0);
  { If any override indicator character is found later, the prefix length will
    be reduced to the position before the opening override character }
  PrefixEndIndex := High(RawAlias);

  OverrideCount := 0;

  { Check if CQZone is overridden }
  CQZoneOverride := GetOverrideData(CQZoneOpen, CQZoneClose, RawAlias);
  if not CQZoneOverride.Data.IsEmpty then
  begin
    PrefixEndIndex := Min(PrefixEndIndex, CQZoneOverride.StartIndex - 1);
    SetLength(Destination.LocationOverrides, OverrideCount + 1);
    Destination.LocationOverrides[OverrideCount].Field := TFieldType.CQZone;
    Destination.LocationOverrides[OverrideCount].Value := StrToInt(CQZoneOverride.Data);
    Inc(OverrideCount);
  end;

  { Check if ITUZone is overridden }
  ITUZoneOverride := GetOverrideData(ITUZoneOpen, ITUZoneClose, RawAlias);
  if not ITUZoneOverride.Data.IsEmpty then
  begin
    PrefixEndIndex := Min(PrefixEndIndex, ITUZoneOverride.StartIndex - 1);
    SetLength(Destination.LocationOverrides, OverrideCount + 1);
    Destination.LocationOverrides[OverrideCount].Field := TFieldType.ITUZone;
    Destination.LocationOverrides[OverrideCount].Value := StrToInt(ITUZoneOverride.Data);
    Inc(OverrideCount);
  end;

  { Check if Continent is overridden }
  ContinentOverride := GetOverrideData(ContinentOpen, ContinentClose, RawAlias);
  if not ContinentOverride.Data.IsEmpty then
  begin
    PrefixEndIndex := Min(PrefixEndIndex, ContinentOverride.StartIndex - 1);
    SetLength(Destination.LocationOverrides, OverrideCount + 1);
    Destination.LocationOverrides[OverrideCount].Field := TFieldType.Continent;
    Destination.LocationOverrides[OverrideCount].Value := ContinentOverride.Data;
    Inc(OverrideCount);
  end;

  { Check if LocalTimeOffsetFromGMT is overridden }
  LocalTimeOffsetFromGMTOverride :=
    GetOverrideData(LocalTimeOffsetFromGMTOpenClose,
    LocalTimeOffsetFromGMTOpenClose, RawAlias);
  if not LocalTimeOffsetFromGMTOverride.Data.IsEmpty then
  begin
    PrefixEndIndex := Min(PrefixEndIndex, LocalTimeOffsetFromGMTOverride.StartIndex - 1);
    SetLength(Destination.LocationOverrides, OverrideCount + 1);
    Destination.LocationOverrides[OverrideCount].Field :=
      TFieldType.LocalTimeOffsetFromGMT;
    Destination.LocationOverrides[OverrideCount].Value :=
      StrToFloat(LocalTimeOffsetFromGMTOverride.Data);
    Inc(OverrideCount);
  end;

  { Check if Latitude/Longitude is overridden }
  LatitudeLongitudeOverride :=
    GetOverrideData(LatitudeLongitudeOpen, LatitudeLongitudeClose, RawAlias);
  if not LatitudeLongitudeOverride.Data.IsEmpty then
  begin
    PrefixEndIndex := Min(PrefixEndIndex, LatitudeLongitudeOverride.StartIndex - 1);
    SetLength(Destination.LocationOverrides, OverrideCount + 2);
    RawLatitudeLongitude := LatitudeLongitudeOverride.Data.Split(
      [LatitudeLongitudeDelimiter]);
    { Parse Latitude }
    Destination.LocationOverrides[OverrideCount].Field := TFieldType.Latitude;
    Destination.LocationOverrides[OverrideCount].Value :=
      StrToFloat(RawLatitudeLongitude[0]);
    { Parse Longitude }
    Destination.LocationOverrides[OverrideCount + 1].Field := TFieldType.Longitude;
    Destination.LocationOverrides[OverrideCount + 1].Value :=
      StrToFloat(RawLatitudeLongitude[1]);

    Inc(OverrideCount, 2);
  end;

  Destination.Prefix := RawAlias.Substring(PrefixStartIndex, PrefixEndIndex -
    PrefixStartIndex);
end;

procedure ParseAliasRecordArray(const RawAliasPrefixes: string;
  var Destination: TAliasRecordArray);
var
  RawAliasRecords: TStringArray;
  RawAlias, TrimmedRawAlias: string;
  AliasCount: SizeInt;
begin
  AliasCount := 0;
  RawAliasRecords := RawAliasPrefixes.Split([AliasDelimiter]);
  for RawAlias in RawAliasRecords do
  begin
    { Grow alias array in batches to avoid lots of reallocations }
    if Length(Destination) = AliasCount then
    begin
      SetLength(Destination, AliasCount + AliasAllocationBatchSize);
    end;
    { Parse and store each alias record }
    TrimmedRawAlias := RawAlias.Trim();
    if Length(TrimmedRawAlias) > 0 then
    begin
      ParseAliasRecord(TrimmedRawAlias, Destination[AliasCount]);
      Inc(AliasCount);
    end;
  end;
  { Shrink record array to fit the exact count }
  SetLength(Destination, AliasCount);
end;

procedure ParseDXCCRecord(const RawRecord: string; var Destination: TDXCCRecord);
var
  ErrorMessage: string;
  RawFields: TStringArray;
begin
  RawFields := RawRecord.Split([FieldDelimiter]);
  if not (Length(RawFields) = RecordFieldCount) then
  begin
    ErrorMessage := format('Expected %d fields in DXCC record.', [RecordFieldCount]);
    raise EInvalidCountryRecordException.Create(ErrorMessage);
  end;

  Destination.Country := RawFields[Ord(TFieldType.Country)].Trim();
  Destination.CQZone := StrToInt(RawFields[Ord(TFieldType.CQZone)].Trim());
  Destination.ITUZone := StrToInt(RawFields[Ord(TFieldType.ITUZone)].Trim());
  Destination.Continent := RawFields[Ord(TFieldType.Continent)].Trim();
  Destination.Latitude := StrToFloat(RawFields[Ord(TFieldType.Latitude)].Trim());
  Destination.Longitude := StrToFloat(RawFields[Ord(TFieldType.Longitude)].Trim());
  Destination.LocalTimeOffsetFromGMT :=
    StrToFloat(RawFields[Ord(TFieldType.LocalTimeOffsetFromGMT)].Trim());
  Destination.PrimaryPrefix := RawFields[Ord(TFieldType.PrimaryPrefix)].Trim();

  ParseAliasRecordArray(RawFields[Ord(TFieldType.AliasPrefixes)],
    Destination.AliasPrefixes);
end;

procedure ParseDXCCRecordArray(var StreamReader: TChunkStreamReader;
  var Destination: TDXCCRecordArray);
var
  Buffer: TBytes;
  BufferSize: SizeInt;
  RecordCount: SizeInt;
  RawRecord: string;
begin
  RecordCount := 0;
  Buffer := Default(TBytes);
  repeat
    BufferSize := StreamReader.ReadUntil(Byte(RecordDelimiter), Buffer);
    if BufferSize > 0 then
    begin
      { Grow record array in batches to avoid lots of reallocations }
      if RecordCount = Length(Destination) then
      begin
        SetLength(Destination, RecordCount + RecordAllocationBatchSize);
      end;
      { Parse and store record data (ignore the `;` delimiter character) }
      SetString(RawRecord, PAnsiChar(@Buffer[0]), BufferSize - 1);
      RawRecord := RawRecord.Trim();
      if not (RawRecord.IsEmpty) then
      begin
        Destination[RecordCount] := TDXCCRecord.Create;
        ParseDXCCRecord(RawRecord, Destination[RecordCount]);
        Inc(RecordCount);
      end;
    end;
  until BufferSize = 0;
  { Shrink record array to fit the exact count }
  SetLength(Destination, RecordCount);
end;

procedure TCountryFile.PopulateLookupTable();
var
  RecordIndex, AliasIndex: SizeInt;
  UnpackedData: TDXCCLookupData;
begin
  for RecordIndex := Low(FDXCCRecords) to High(FDXCCRecords) do
  begin
    { The list of alias prefixes always contain the primary prefix as well, so
      there is no need to add the primary prefix explicitly }
    for AliasIndex := Low(FDXCCRecords[RecordIndex].AliasPrefixes)
      to High(FDXCCRecords[RecordIndex].AliasPrefixes) do
    begin
      UnpackedData.RecordIndex := RecordIndex;
      UnpackedData.AliasIndex := AliasIndex;
      FDXCCLUT.Add(FDXCCRecords[RecordIndex].AliasPrefixes[AliasIndex].Prefix,
        PackIndex(UnpackedData));
    end;
  end;
end;

constructor TCountryFile.Create(const Path: TFileName);
var
  CountryFileStream: TFileStream;
  StreamReader: TChunkStreamReader;
begin
  CountryFileStream := TFileStream.Create(Path, fmOpenRead or fmShareDenyWrite);
  try
    StreamReader := TChunkStreamReader.Create(CountryFileStream);
    try
      ParseDXCCRecordArray(StreamReader, FDXCCRecords);
    finally
      StreamReader.Free;
    end;

    FDXCCLUT := TDXCCTrie.Create(MissingDXCCIndex);
    PopulateLookupTable();
  finally
    CountryFileStream.Free;
  end;
end;

destructor TCountryFile.Destroy;
var
  Index: SizeInt;
begin
  for Index := Low(FDXCCRecords) to High(FDXCCRecords) do
  begin
    FreeAndNil(FDXCCRecords[Index]);
  end;
  FreeAndNil(FDXCCLUT);
end;

function TCountryFile.Count: SizeInt;
begin
  Result := Length(FDXCCRecords);
end;

function TCountryFile.Get(RecordIndex: SizeInt): TDXCCRecord;
begin
  Result := FDXCCRecords[RecordIndex];
end;

function TCountryFile.Find(const Callsign: string): TDXCCLookupData;
var
  PackedData: SizeInt;
begin
  PackedData := FDXCCLUT.FindPartial(Callsign);
  if PackedData = MissingDXCCIndex then
    raise EDXCCRecordNotFoundException.Create(
      'No DXCC record found for the given callsign');

  Result := UnpackIndex(PackedData);
end;

end.
