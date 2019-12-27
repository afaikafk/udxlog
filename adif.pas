unit adif;

{$mode objfpc}{$H+}

interface

uses LCLIntf, LCLType, SysUtils, Classes, Dialogs, StrUtils;

type
  swl = record
    str: string;
    len: string;
  end;

function FormatFreq(src: string): string;
function MyPos(find, src: string; Start: Integer): Integer;
procedure SaveToADIF;
procedure ImportADIF;

const
  ADIFs: array [0..11] of string =
    ('<qso_date:', '<time_on:', '<freq:', '<mode:', '<call:', '<rst_sent:',
    '<rst_rcvd:', '<qsl_sent:', '<qsl_rcvd:', '<name:', '<qth:', '<comment:');

implementation

uses main;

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

function GetSWL(x, y: Integer): swl;
var
  s: string;
begin
  s := frmMain.lvList.Items.Item[y].SubItems.Strings[x];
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

procedure GenAndSaveFile(FName: string);
var
  x, y: Integer;
  s: string;
  ts: TStringList;
begin
  ts := TStringList.Create;
  ts.Clear;
  with frmMain do
  begin
    ts.Add('<programid:' + IntToStr(Length(ProdName)) + '>' + ProdName);
    ts.Add('<programversion:' + IntToStr(Length(ProdVer)) + '>' + ProdVer);
    ts.Add('<eoh>');
    for y := 0 to lvList.Items.Count - 1 do
    begin
      s := '';
      for x := 1 to lvList.Columns.Count - 1 do
      begin
        if not (lvList.Items.Item[y].SubItems.Strings[x - 1] = '') then
        begin
          s := s + ADIFs[x - 1] + GetSWL(x - 1, y).len + '>' + GetSWL(x - 1, y).str;
        end;
      end;
      s := s + '<eor>';
      ts.Add(s);
    end;
  end;
  ts.SaveToFile(FName);
  ts.Free;
end;

procedure SaveToADIF;
var
  saveDialog: TSaveDialog;
begin
  saveDialog := TSaveDialog.Create(frmMain);
  saveDialog.Title := 'Save';
  saveDialog.InitialDir := GetCurrentDir;
  saveDialog.Filter := 'ADIF file|*.adi';
  saveDialog.DefaultExt := 'adi';
  saveDialog.FilterIndex := 1;
  saveDialog.Options := saveDialog.Options + [ofOverwritePrompt];
  if saveDialog.Execute then
    GenAndSaveFile(saveDialog.FileName);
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

procedure ExtractRecordData(s: string; RecordIndex: Integer);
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
          0: n := CorrectADIFDate(n);
          1: n := CorrectADIFTime(n);
          2: n := CorrectADIFFreq(n);
          7, 8: n := CorrectADIFQSL(n);
        end;
        frmMain.sgData.Cells[i, RecordIndex] := n;
      end;
    end
    else
      frmMain.sgData.Cells[i, RecordIndex] := '';
  end;
end;

procedure ReadAndViewFile(FName: string);
var
  ts: TStringList;
  StartFound: Boolean;
  StartX, StartY, EndX, EndY: Integer;
  CurrStartX, CurrEndX: Integer;
  x, y, y2: Integer;
  RecordCount: Integer;
  line, s, tmp: string;
begin
  ts := TStringList.Create;
  ts.Clear;
  ts.LoadFromFile(FName);
  RecordCount := 0;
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
        frmMain.sgData.RowCount := frmMain.sgData.RowCount + 1;
        ExtractRecordData(s, RecordCount);
        Inc(RecordCount);
        StartX := EndX + 5;
        StartY := EndY;
        y := EndY;
      end
      else
        Inc(y);
    end;
    frmMain.ChangeDisplay(frmMain.rgDisplay.ItemIndex);
    frmMain.FillQuickInputWithLastEntry;
    Modified := True;
    //if header not found I think it is not an adif file
  end
  else
    ShowMessage('Not a valid ADIF file.');
  ts.Free;
end;

procedure ImportADIF;
var
  openDialog: TOpenDialog;
begin
  openDialog := TOpenDialog.Create(frmMain);
  openDialog.Title := 'Open';
  openDialog.InitialDir := GetCurrentDir;
  openDialog.Filter := 'ADIF file|*.adi';
  openDialog.DefaultExt := 'adi';
  openDialog.FilterIndex := 1;
  if openDialog.Execute then
    ReadAndViewFile(openDialog.FileName);
end;

end.
