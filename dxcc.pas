unit dxcc;

{$mode objfpc}{$H+}

interface

uses
  LCLIntf, LCLType, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, StrUtils, ComCtrls, Math;

type
  CheckResult = record
    Found: Boolean;
    OverRideNow: Boolean;
    SearchFrom: string;
    Sign: string;
  end;

  TfrmDXCC = class(TForm)
    lblCountryName: TLabel;
    eCountryName: TEdit;
    lblCQZone: TLabel;
    eCQZone: TEdit;
    eITUZone: TEdit;
    eContinent: TEdit;
    eLatitude: TEdit;
    eLongitude: TEdit;
    eGMTOffset: TEdit;
    ePrefix: TEdit;
    lblITUZone: TLabel;
    lblContinent: TLabel;
    lblLatitude: TLabel;
    lblLongitude: TLabel;
    lblGMTOffset: TLabel;
    lblPrefix: TLabel;
    gbPrefixes: TGroupBox;
    mmPrefixes: TMemo;
    function CompareSigns(Base, FindSign: string): Boolean;
    function RemoveSpaces(s: string): string;
    function CheckRecord(DataRec, Callsign: string): CheckResult;
    procedure LoadDXCCFile(FName: string);
    procedure CloseDXCCFile();
    procedure FindDXCCInfo(Callsign: string);
    procedure ExtractAndFillData(cr: CheckResult);
    procedure FormActivate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmDXCC: TfrmDXCC;
  tsDXCC: TStringList;
  OldResult: CheckResult;
  DXCCAvailable: Boolean;

implementation

uses main, adif;

{$R *.lfm}

function TfrmDXCC.RemoveSpaces(s: string): string;
var
  x, x2: Integer;
  t: string;
  LastArrived: Boolean;
begin
  Result := '';
  t := '';
  for x := Length(s) downto 1 do
  begin
    if (s[x] = ';') or (s[x] = ':') then
    begin
      Result := s[x] + ReverseString(t) + Result;
      t := '';
      LastArrived := True;
      for x2 := x - 1 downto 1 do
      begin
        if (s[x2] = ':') or (s[x2] = ';') then
        begin
          LastArrived := False;
          Break;
        end;
      end;
    end
    else
    begin
      if LastArrived then
        t := t + s[x]
      else
      begin
        if s[x] <> Chr(32) then
          t := t + s[x];
      end;
    end;
  end;
  Result := ReverseString(t) + Result;
end;

function TfrmDXCC.CompareSigns(Base, FindSign: string): Boolean;
var
  i, l: Integer;
  s, FS: string;
begin
  Result := False;
  FS := FindSign;
  while (Length(FS) > Length(Base) - 1) and (Result = False) do
  begin
    l := Min(Length(FS), Length(Base));
    s := '';
    for i := 1 to l do
      s := s + Base[i];
    if AnsiCompareText(s, FS) = 0 then
    begin
      Result := True;
      Break;
    end
    else
      FS := Copy(FS, 1, Length(FS) - 1);
  end;
end;

function TfrmDXCC.CheckRecord(DataRec, Callsign: string): CheckResult;
var
  i, k, ItemCnt: Integer;
  cData, Sign, ORedSign: string;
begin
  //here we extract all possible prefixes from the current record
  i := 1;
  ItemCnt := 0;
  while i < Length(DataRec) do
  begin
    if (DataRec[i] = ':') then
      Inc(ItemCnt);
    if ItemCnt = 7 then
    begin
      cData := '';
      for k := i + 1 to Length(DataRec) do
        cData := cData + DataRec[k];
      Break;
    end;
    Inc(i);
  end;
  //possible prefixes sotred in cData string variable
  //now search for out callsign if found display this record
  //if we find chard like (,{,[,< then we know that here we have to do the override stuff
  i := 1;
  while i < Length(cData) do
  begin
    Sign := '';
    ORedSign := '';
    Result.OverRideNow := False;
    while (cData[i] <> ',') and (cData[i] <> ';') and (cData[i] <> ':') do
    begin
      if (cData[i] = '(') or (cData[i] = '[') or (cData[i] = '{') or (cData[i] = '<') then
        Result.OverRideNow := True;
      if not (Result.OverRideNow) then
        Sign := Sign + cData[i];
      ORedSign := ORedSign + cData[i];
      Inc(i);
    end;
    Inc(i);
    //comparesigns
    Result.Found := CompareSigns(Sign, Callsign);
    if Result.Found then
    begin
      Result.Sign := Sign;
      Result.SearchFrom := DataRec;
      if Result.OverRideNow then
        Result.Sign := ORedSign;
      if Length(Result.Sign) > Length(OldResult.Sign) then
        OldResult := Result;
      Result.Found := False;
    end;
  end;
end;

procedure TfrmDXCC.ExtractAndFillData(cr: CheckResult);
var
  i, ItemCnt, OvrR, EOvrR: Integer;
  cData: string;
  li: TListItem;
begin
  i := 1;
  ItemCnt := 0;
  cData := '';
  while i < Length(cr.SearchFrom) do
  begin
    if (cr.SearchFrom[i] = ':') then
    begin
      case ItemCnt of
        0: eCountryName.Text := cData;
        1: eCQZone.Text := cData;
        2: eITUZone.Text := cData;
        3: eContinent.Text := cData;
        4: eLatitude.Text := cData;
        5: eLongitude.Text := cData;
        6: eGMTOffset.Text := cData;
        7: ePrefix.Text := cData;
      end;
      //check for overrides
      OvrR := MyPos('(', cr.Sign, 1);
      if OvrR > 0 then
        eCQZone.Text := Copy(cr.Sign, OvrR + 1, MyPos(')', cr.Sign, 1) - (OvrR + 1));
      OvrR := MyPos('[', cr.Sign, 1);
      if OvrR > 0 then
        eITUZone.Text := Copy(cr.Sign, OvrR + 1, MyPos(']', cr.Sign, 1) - (OvrR + 1));
      OvrR := MyPos('{', cr.Sign, 1);
      if OvrR > 0 then
        eContinent.Text := Copy(cr.Sign, OvrR + 1, MyPos('}', cr.Sign, 1) - (OvrR + 1));
      OvrR := MyPos('<', cr.Sign, 1);
      if OvrR > 0 then
      begin
        EOvrR := MyPos('/', cr.Sign, OvrR);
        eLatitude.Text := Copy(cr.Sign, OvrR + 1, EOvrR - (OvrR + 1));
        eLongitude.Text := Copy(cr.Sign, EOvrR + 1, MyPos('>', cr.Sign, 1) - (EOvrR + 1));
      end;
      cData := '';
      Inc(ItemCnt);
      Inc(i);
    end;
    cData := cData + cr.SearchFrom[i];
    Inc(i);
  end;
  mmPrefixes.Text := cData;
  with frmMain do
  begin
    if lvDXCC.Items.Count > 0 then
      lvDXCC.Items.Delete(0);
    li := lvDXCC.Items.Add;
    li.Caption := eCountryName.Text;
    li.SubItems.Add(eCQZone.Text);
    li.SubItems.Add(eITUZone.Text);
    li.SubItems.Add(eContinent.Text);
    li.SubItems.Add(ePrefix.Text);
  end;
end;

procedure TfrmDXCC.FindDXCCInfo(Callsign: string);
var
  line, RecordToAnalyse: string;
  y, Len: Integer;
  StillOverRide, Found: Boolean;
  ChkRes: CheckResult;
begin
  //here we read from the dxcc file and extract data record by record,with spaces removed
  if DXCCAvailable then
  begin
    y := 0;
    OldResult.Sign := '';
    OldResult.Found := False;
    while y < tsDXCC.Count do
    begin
      line := tsDXCC.Strings[y];
      Len := Length(line);
      StillOverRide := True;
      Found := False;
      while StillOverRide do
      begin
        while (line[Len] <> ';') do
        begin
          Inc(y);
          line := line + tsDXCC.Strings[y];
          Len := Length(line);
          if tsDXCC.Strings[y][1] = '#' then
            Found := True;
        end;
        if not (Found) then
          StillOverRide := False;
        Dec(Len);
        Found := False;
      end;
      Inc(y);
      RecordToAnalyse := RemoveSpaces(line);
      ChkRes := CheckRecord(RecordToAnalyse, Callsign);
    end;
    if OldResult.Found then
      ExtractAndFillData(OldResult)
    else
    begin
      frmMain.lvDXCC.Clear;
      eCountryName.Clear;
      eCQZone.Clear;
      eITUZone.Clear;
      eContinent.Clear;
      eLatitude.Clear;
      eLongitude.Clear;
      eGMTOffset.Clear;
      ePrefix.Clear;
      mmPrefixes.Clear;
    end;
  end;
end;

procedure TfrmDXCC.FormActivate(Sender: TObject);
begin
  LastFocusedForm := frmDXCC;
end;

procedure TfrmDXCC.LoadDXCCFile(FName: string);
begin
  DXCCAvailable := False;
  tsDXCC := nil;
  if FileExists(FName) then
  begin
    tsDXCC := TStringList.Create;
    tsDXCC.Clear;
    tsDXCC.LoadFromFile(FName);
    DXCCAvailable := True;
  end;
end;

procedure TfrmDXCC.CloseDXCCFile();
begin
  if not (tsDXCC = nil) then
  begin
    DXCCAvailable := False;
    tsDXCC.Free;
  end;
end;

end.
