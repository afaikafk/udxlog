unit WSJTXParser;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, SysLog;

type
  TQSOData = record
    Date: TDate;
    Time: TTime;
    MHz: Single;
    Mode: string;
    Callsign: string;
    RSTs: string;
    RSTr: string;
    Name: string;
    QTH: string;
  end;

function ParseADIFPacket(const PacketData: TBytes): TQSOData;

implementation

function GetADIFValue(const Text, TagName: String): String;
var
  SearchStr: String;
  P, LenEnd, DataLen: Integer;
begin
  Result := '';
  SearchStr := '<' + UpperCase(TagName) + ':';
  P := Pos(SearchStr, UpperCase(Text));
  if P = 0 then Exit;

  Inc(P, Length(SearchStr));
  LenEnd := P;
  while (LenEnd <= Length(Text)) and (Text[LenEnd] in ['0'..'9']) do
    Inc(LenEnd);

  if (LenEnd > P) and (Text[LenEnd] = '>') then
  begin
    DataLen := StrToIntDef(Copy(Text, P, LenEnd - P), 0);
    Inc(LenEnd);
    if DataLen > 0 then
      Result := Copy(Text, LenEnd, DataLen);
  end;
end;

function ParseADIFPacket(const PacketData: TBytes): TQSOData;
var
  S, AdifPayload, DateStr, TimeStr, FreqStr: String;
  I, P: Integer;
  Year, Month, Day, Hour, Min, Sec: Word;
  LDateTime: TDateTime;
begin
  SetLength(S, Length(PacketData));
  for I := 0 to High(PacketData) do
    S[I + 1] := Char(PacketData[I]);

  P := Pos('<ADIF_VER', UpperCase(S));
  if P = 0 then
    P := Pos('<PROGRAMID', UpperCase(S));

  if P > 0 then
    AdifPayload := Copy(S, P, Length(S) - P + 1)
  else
    AdifPayload := S;

  Result.Callsign := GetADIFValue(AdifPayload, 'CALL');
  Result.Mode := GetADIFValue(AdifPayload, 'MODE');
  Result.RSTs := GetADIFValue(AdifPayload, 'RST_SENT');
  Result.RSTr := GetADIFValue(AdifPayload, 'RST_RCVD');
  Result.Name := GetADIFValue(AdifPayload, 'NAME');
  Result.QTH := GetADIFValue(AdifPayload, 'QTH');

  FreqStr := GetADIFValue(AdifPayload, 'FREQ');
  Result.MHz := StrToFloatDef(FreqStr, 0.0);

  DateStr := GetADIFValue(AdifPayload, 'QSO_DATE');
  TimeStr := GetADIFValue(AdifPayload, 'TIME_ON');

  Year := 1970; Month := 1; Day := 1;
  Hour := 0; Min := 0; Sec := 0;

  if Length(DateStr) = 8 then
  begin
    Year := StrToIntDef(Copy(DateStr, 1, 4), 1970);
    Month := StrToIntDef(Copy(DateStr, 5, 2), 1);
    Day := StrToIntDef(Copy(DateStr, 7, 2), 1);
  end;

  if Length(TimeStr) >= 6 then
  begin
    Hour := StrToIntDef(Copy(TimeStr, 1, 2), 0);
    Min := StrToIntDef(Copy(TimeStr, 3, 2), 0);
    Sec := StrToIntDef(Copy(TimeStr, 5, 2), 0);
  end;

  LDateTime := EncodeDate(Year, Month, Day) + EncodeTime(Hour, Min, Sec, 0);
  Result.Date := Trunc(LDateTime);
  Result.Time := Frac(LDateTime);
  // basic validation
  if Result.Callsign = '' then
    Log(lsWarning, 'WSJTX parsed ADIF with empty callsign');
end;

end.
