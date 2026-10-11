unit adif;

{$mode objfpc}{$H+}

interface

uses LCLIntf, LCLType, SysUtils, Classes, Dialogs, StrUtils, DXDataSQLite, SysLog;

procedure SaveToADIF(const FileName: TFileName; const DataSet: TDXDataSet;
  const FormatSettings: TFormatSettings; const ProdName, ProdVer: string);
procedure ImportFromADIF(const FileName: TFileName; var Database: TDXDatabase);

const
  ADIFs: array [0..11] of string =
    ('<qso_date:', '<time_on:', '<freq:', '<mode:', '<call:', '<rst_sent:',
    '<rst_rcvd:', '<qsl_sent:', '<qsl_rcvd:', '<name:', '<qth:', '<comment:');

implementation

type
  swl = record
    str: string;
    len: string;
  end;

function ExtractNum(s: string): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to Length(s) do
  begin
    if StrToIntDef(s[i], -1) > -1 then
      Result := Result + s[i];
  end;
end;

function FormatFreq(src: string): string;
var
  i, UntilDotCount: Integer;
begin
  Result := src;
  i := Length(Result);
  UntilDotCount := 0;
  while ((i > 0) and not (Result[i] = '.')) do
  begin
    Inc(UntilDotCount);
    Dec(i);
  end;
  if UntilDotCount = Length(Result) then
    Result := Result + '.00000'
  else
  begin
    i := 5 - UntilDotCount;
    while i > 0 do
    begin
      Result := Result + '0';
      Dec(i);
    end;
  end;
end;

function GetSWL(s: string; x: Integer): swl;
begin
  if x < 2 then
    s := ExtractNum(s)
  else if x = 2 then
    s := FormatFreq(s)
  else if (x = 7) or (x = 8) then
  begin
    if s = 'Yes' then
      s := 'y'
    else if s = 'Not' then
      s := 'n';
  end;
  Result.str := s;
  Result.len := IntToStr(Length(s));
end;

procedure SaveToADIF(const FileName: TFileName; const DataSet: TDXDataSet;
  const FormatSettings: TFormatSettings; const ProdName, ProdVer: string);
var
  DataRecord: TDXDataRecord;
  SerializedField, ADIFRecord: string;
  ADIFField: swl;
  Output: TStringList;
begin
  Output := TStringList.Create;
  try
    Output.Add('<programid:' + IntToStr(Length(ProdName)) + '>' + ProdName);
    Output.Add('<programversion:' + IntToStr(Length(ProdVer)) + '>' + ProdVer);
    Output.Add('<eoh>');
    for DataRecord in DataSet do
    begin
      ADIFRecord := '';
      SerializedField := DataRecord.DateToString(FormatSettings);
      if not (SerializedField.IsEmpty) then
      begin
        ADIFField := GetSWL(SerializedField, 0);
        ADIFRecord := ADIFRecord + ADIFs[0] + ADIFField.len + '>' + ADIFField.str;
      end;

      SerializedField := DataRecord.TimeToString(FormatSettings);
      if not (SerializedField.IsEmpty) then
      begin
        ADIFField := GetSWL(SerializedField, 1);
        ADIFRecord := ADIFRecord + ADIFs[1] + ADIFField.len + '>' + ADIFField.str;
      end;

      SerializedField := DataRecord.MHzToString;
      if not (SerializedField.IsEmpty) then
      begin
        ADIFField := GetSWL(SerializedField, 2);
        ADIFRecord := ADIFRecord + ADIFs[2] + ADIFField.len + '>' + ADIFField.str;
      end;

      SerializedField := DataRecord.Mode;
      if not (SerializedField.IsEmpty) then
      begin
        ADIFField := GetSWL(SerializedField, 3);
        ADIFRecord := ADIFRecord + ADIFs[3] + ADIFField.len + '>' + ADIFField.str;
      end;

      SerializedField := DataRecord.Callsign;
      if not (SerializedField.IsEmpty) then
      begin
        ADIFField := GetSWL(SerializedField, 4);
        ADIFRecord := ADIFRecord + ADIFs[4] + ADIFField.len + '>' + ADIFField.str;
      end;

      SerializedField := DataRecord.RSTsToString;
      if not (SerializedField.IsEmpty) then
      begin
        ADIFField := GetSWL(SerializedField, 5);
        ADIFRecord := ADIFRecord + ADIFs[5] + ADIFField.len + '>' + ADIFField.str;
      end;

      SerializedField := DataRecord.RSTrToString;
      if not (SerializedField.IsEmpty) then
      begin
        ADIFField := GetSWL(SerializedField, 6);
        ADIFRecord := ADIFRecord + ADIFs[6] + ADIFField.len + '>' + ADIFField.str;
      end;

      SerializedField := DataRecord.QSLSentToString;
      if not (SerializedField.IsEmpty) then
      begin
        ADIFField := GetSWL(SerializedField, 7);
        ADIFRecord := ADIFRecord + ADIFs[7] + ADIFField.len + '>' + ADIFField.str;
      end;

      SerializedField := DataRecord.QSLReceivedToString;
      if not (SerializedField.IsEmpty) then
      begin
        ADIFField := GetSWL(SerializedField, 8);
        ADIFRecord := ADIFRecord + ADIFs[8] + ADIFField.len + '>' + ADIFField.str;
      end;

      SerializedField := DataRecord.Name;
      if not (SerializedField.IsEmpty) then
      begin
        ADIFField := GetSWL(SerializedField, 9);
        ADIFRecord := ADIFRecord + ADIFs[9] + ADIFField.len + '>' + ADIFField.str;
      end;

      SerializedField := DataRecord.QTH;
      if not (SerializedField.IsEmpty) then
      begin
        ADIFField := GetSWL(SerializedField, 10);
        ADIFRecord := ADIFRecord + ADIFs[10] + ADIFField.len + '>' + ADIFField.str;
      end;

      SerializedField := DataRecord.Comment;
      if not (SerializedField.IsEmpty) then
      begin
        ADIFField := GetSWL(SerializedField, 11);
        ADIFRecord := ADIFRecord + ADIFs[11] + ADIFField.len + '>' + ADIFField.str;
      end;

      ADIFRecord := ADIFRecord + '<eor>';
      Output.Add(ADIFRecord);
    end;
    Output.SaveToFile(FileName);
    Log(lsInfo, 'Saved ADIF to ' + FileName);
  finally
    Output.Free;
  end;
end;

function ParseADIFInteger(const S: string; out V: Integer): Boolean;
begin
  Result := TryStrToInt(S, V) and (V >= 0);
end;

procedure ImportFromADIF(const FileName: TFileName; var Database: TDXDatabase);
var
  Content, FieldName, FieldType, Value, Desc, Token: string;
  P, TagEnd, Colon1, Colon2, FieldLen: Integer;
  InHeader, HaveEOH, RecordStarted, BatchActive: Boolean;
  DataRecord: TDXDataRecord;
  Dt: TDateTime;

  procedure ApplyField(const AName, AType, AValue: string);
  var
    N: string;
    Freq: Double;
    Fmt: TFormatSettings;
  begin
    N := UpperCase(AName);
    if N = 'CALL' then DataRecord.Callsign := AValue
    else if N = 'MODE' then DataRecord.Mode := AValue
    else if N = 'RST_SENT' then DataRecord.RSTs := AValue
    else if N = 'RST_RCVD' then DataRecord.RSTr := AValue
    else if N = 'NAME' then DataRecord.Name := AValue
    else if N = 'QTH' then DataRecord.QTH := AValue
    else if N = 'COMMENT' then DataRecord.Comment := AValue
    else if N = 'QSL_SENT' then DataRecord.QSLSent := SameText(AValue, 'Y')
    else if N = 'QSL_RCVD' then DataRecord.QSLReceived := SameText(AValue, 'Y')
    else if (N = 'QSO_DATE') and (Length(AValue) = 8) and
      TryEncodeDate(StrToIntDef(Copy(AValue, 1, 4), 0),
        StrToIntDef(Copy(AValue, 5, 2), 0), StrToIntDef(Copy(AValue, 7, 2), 0), Dt) then
      DataRecord.Date := Dt
    else if (N = 'TIME_ON') and ((Length(AValue) = 4) or (Length(AValue) = 6)) then
    begin
      if TryEncodeTime(StrToIntDef(Copy(AValue, 1, 2), -1),
        StrToIntDef(Copy(AValue, 3, 2), -1),
        StrToIntDef(Copy(AValue, 5, 2), 0), 0, Dt) then
        DataRecord.Time := Frac(Dt);
    end
    else if N = 'FREQ' then
    begin
      Fmt := DefaultFormatSettings;
      Fmt.DecimalSeparator := '.';
      if TryStrToFloat(AValue, Freq, Fmt) then DataRecord.MHz := Freq;
    end;
  end;

  procedure FinishRecord;
  begin
    if RecordStarted then
    begin
      Database.Add(DataRecord);
      DataRecord := TDXDataRecord.Create;
      RecordStarted := False;
    end;
  end;

begin
  Content := '';
  try
    with TStringList.Create do
    try
      LoadFromFile(FileName);
      Content := Text;
    finally
      Free;
    end;
  except
    on E: Exception do
    begin
      Log(lsError, 'Failed to load ADIF file: ' + E.Message);
      Exit;
    end;
  end;
  Log(lsInfo, 'Importing ADIF from ' + FileName);
  P := 1;
  InHeader := True;
  HaveEOH := False;
  RecordStarted := False;
  BatchActive := False;
  DataRecord := TDXDataRecord.Create;
  try
    Database.BeginBatch;
    BatchActive := True;
    while P <= Length(Content) do
    begin
      if Content[P] <> '<' then begin Inc(P); Continue; end;
      TagEnd := P + 1;
      while (TagEnd <= Length(Content)) and (Content[TagEnd] <> '>') do Inc(TagEnd);
      if TagEnd > Length(Content) then Break;
      Desc := Trim(Copy(Content, P + 1, TagEnd - P - 1));
      Token := UpperCase(Desc);
      if Token = 'EOH' then
      begin
        InHeader := False;
        HaveEOH := True;
        P := TagEnd + 1;
        Continue;
      end;
      if Token = 'EOR' then
      begin
        if HaveEOH then FinishRecord;
        P := TagEnd + 1;
        Continue;
      end;
      if (Token = '') or InHeader then
      begin
        P := TagEnd + 1;
        Continue;
      end;
      Colon1 := Pos(':', Desc);
      if Colon1 <= 1 then begin P := TagEnd + 1; Continue; end;
      Colon2 := PosEx(':', Desc, Colon1 + 1);
      if Colon2 = 0 then
      begin
        FieldName := Copy(Desc, 1, Colon1 - 1);
        FieldType := '';
        Token := Copy(Desc, Colon1 + 1, MaxInt);
      end
      else
      begin
        FieldName := Copy(Desc, 1, Colon1 - 1);
        FieldType := Copy(Desc, Colon2 + 1, MaxInt);
        Token := Copy(Desc, Colon1 + 1, Colon2 - Colon1 - 1);
      end;
      if not ParseADIFInteger(Token, FieldLen) then
      begin
        { A malformed descriptor cannot safely identify the next field. }
        Break;
      end;
      P := TagEnd + 1;
      if FieldLen > Length(Content) - P + 1 then Break;
      Value := Copy(Content, P, FieldLen);
      Inc(P, FieldLen);
      ApplyField(FieldName, FieldType, Value);
      RecordStarted := True;
    end;
    { Do not commit an unterminated final record: only <eor> closes a QSO. }
    if not HaveEOH then ShowMessage('Not a valid ADIF file.');
    Database.CommitBatch;
    BatchActive := False;
  finally
    try
      if BatchActive then
        Database.RollbackBatch;
    finally
      DataRecord.Free;
    end;
  end;
end;

end.
