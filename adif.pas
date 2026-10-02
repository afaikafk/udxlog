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

function MyPos(find, src: string; Start: Integer): Integer;
var
  x, x2: Integer;
  s: string;
begin
  Result := 0;
  for x := Start to Length(src) do
  begin
    s := '';
    if x + (Length(find) - 1) <= Length(src) then
    begin
      for x2 := x to x + (Length(find) - 1) do
        s := s + src[x2];
      if AnsiCompareText(find, s) = 0 then
      begin
        Result := x;
        Break;
      end;
    end
    else
      Break;
  end;
end;

function CorrectADIFDate(s: string): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to 4 do
    Result := Result + s[i];
  Result := Result + '.';
  Result := Result + s[5];
  Result := Result + s[6];
  Result := Result + '.';
  Result := Result + s[7];
  Result := Result + s[8];
end;

function CorrectADIFTime(s: string): string;
begin
  Result := s[1];
  Result := Result + s[2];
  Result := Result + ':';
  Result := Result + s[3];
  Result := Result + s[4];
end;

function CorrectADIFFreq(s: string): string;
var
  i: Integer;
  Collect: Boolean;
begin
  Result := '';
  i := Length(s);
  Collect := False;
  while i > 0 do
  begin
    if not (s[i] = '0') then
      Collect := True;
    if Collect then
      Result := Result + s[i];
    Dec(i);
  end;
  Result := ReverseString(Result);
  if Result.EndsWith('.') then
    SetLength(Result, Length(Result) - 1);
end;

function CorrectADIFQSL(s: string): string;
begin
  if (s = 'y') or (s = 'Y') then
    Result := '+'
  else
    Result := '-';
end;

procedure ExtractRecordData(s: string; const FormatSettings: TFormatSettings;
  var DataRecord: TDXDataRecord);
var
  x, StartX: Integer;
  i, DataLen: Integer;
  n: string;
begin
  for i := 0 to Length(ADIFs) - 1 do
  begin
    //locate the start of current data's position
    StartX := MyPos(ADIFs[i], s, 1);
    if StartX > 0 then
    begin
      //depending on the dataname add specific length to startindex to get the start of the data length
      Inc(StartX, Length(ADIFs[i]));
      //read the data length until we reach the end of the '>'
      x := StartX;
      n := '';
      while s[x] <> '>' do
      begin
        if StrToIntDef(s[x], -1) > -1 then
          n := n + s[x];
        Inc(x);
      end;
      //read the data by the n length read from file
      StartX := x + 1;
      DataLen := StrToIntDef(n, -1) - 1;
      if DataLen > -1 then
      begin
        n := '';
        for x := StartX to StartX + DataLen do
          n := n + s[x];

        case i of
          0:
          begin
            n := CorrectADIFDate(n);
            DataRecord.DateFromString(n, FormatSettings);
          end;
          1:
          begin
            n := CorrectADIFTime(n);
            DataRecord.TimeFromString(n, FormatSettings);
          end;
          2:
          begin
            n := CorrectADIFFreq(n);
            DataRecord.MHzFromString(n);
          end;
          3: DataRecord.Mode := n;
          4: DataRecord.Callsign := n;
          5: DataRecord.RSTsFromString(n);
          6: DataRecord.RSTrFromString(n);
          7:
          begin
            n := CorrectADIFQSL(n);
            DataRecord.QSLSentFromString(n);
          end;
          8:
          begin
            n := CorrectADIFQSL(n);
            DataRecord.QSLReceivedFromString(n);
          end;
          9: DataRecord.Name := n;
          10: DataRecord.QTH := n;
          11: DataRecord.Comment := n;
        end;
      end;
    end;
  end;
end;

procedure ImportFromADIF(const FileName: TFileName; var Database: TDXDatabase);
var
  ts: TStringList;
  StartFound: Boolean;
  StartX, StartY, EndX, EndY: Integer;
  CurrStartX, CurrEndX: Integer;
  x, y, y2: Integer;
  line, s, tmp: string;
  DataRecord: TDXDataRecord;
begin
  ts := TStringList.Create;
  ts.Clear;
  try
    ts.LoadFromFile(FileName);
    Log(lsInfo, 'Importing ADIF from ' + FileName);
  except
    on E: Exception do
    begin
      Log(lsError, 'Failed to load ADIF file: ' + E.Message);
      ts.Free;
      Exit;
    end;
  end;
  //find the end of the header
  StartFound := False;
  for y := 0 to ts.Count - 1 do
  begin
    line := ts.Strings[y];
    StartX := MyPos('<eoh>', line, 1);
    if StartX > 0 then
    begin
      Inc(StartX, 5);
      StartY := y;
      StartFound := True;
      Break;
    end;
  end;
  //if header found start reading
  if StartFound then
  begin
    while y < ts.Count do
    begin
      line := ts.Strings[y];
      if y = StartY then
        EndX := MyPos('<eor>', line, StartX)
      else
        EndX := MyPos('<eor>', line, 1);
      if EndX > 0 then
      begin
        EndY := y;
        s := '';
        for y2 := StartY to EndY do
        begin
          tmp := ts.Strings[y2];
          if y2 = StartY then
            CurrStartX := StartX
          else
            CurrStartX := 1;
          if y2 = EndY then
            CurrEndX := EndX - 1
          else
            CurrEndX := Length(tmp) + 1;
          if not (CurrStartX = CurrEndX) then
          begin
            for x := CurrStartX to CurrEndX do
              s := s + tmp[x];
          end;
        end;
        DataRecord := TDXDataRecord.Create;
        ExtractRecordData(s, Database.FormatSettings, DataRecord);
        Database.Add(DataRecord);
        StartX := EndX + 5;
        StartY := EndY;
        y := EndY;
      end
      else
        Inc(y);
    end;
    //if header not found I think it is not an adif file
  end
  else
    ShowMessage('Not a valid ADIF file.');
  ts.Free;
end;

end.
