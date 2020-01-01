unit dxcc;

{$mode objfpc}{$H+}

interface

uses
  LCLIntf, LCLType, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ComCtrls, CountryFile;

type

  { TfrmDXCC }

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
    procedure FormDestroy(Sender: TObject);
    procedure LoadDXCCFile(const FilePath: string);
    procedure FindDXCCInfo(const Callsign: string);
    procedure FormActivate(Sender: TObject);
  private
    procedure UpdateQuickView;
    procedure ResetFields;
  private
    FCountryFile: TCountryFile;
  public
    { Public declarations }
  end;

var
  frmDXCC: TfrmDXCC;

implementation

uses main;

{$R *.lfm}

procedure TfrmDXCC.UpdateQuickView;
begin
  with frmMain.lvDXCC.Items[0] do
  begin
    Caption := eCountryName.Text;
    SubItems.Strings[0] := eCQZone.Text;
    SubItems.Strings[1] := eITUZone.Text;
    SubItems.Strings[2] := eContinent.Text;
    SubItems.Strings[3] := ePrefix.Text;
  end;
end;

procedure TfrmDXCC.ResetFields;
begin
  eCountryName.Clear;
  eCQZone.Clear;
  eITUZone.Clear;
  eContinent.Clear;
  eLatitude.Clear;
  eLongitude.Clear;
  eGMTOffset.Clear;
  ePrefix.Clear;
  mmPrefixes.Lines.Clear;
  UpdateQuickView;
end;

procedure TfrmDXCC.FindDXCCInfo(const Callsign: string);
var
  Result: TDXCCLookupData;
  DXCCRecord: TDXCCRecord;
  LocationOverrides: TLocationOverrideArray;
  Index: SizeInt;
  ConcatenatedAliases: string;
begin
  if FCountryFile = nil then
    Exit;

  try
    Result := FCountryFile.Find(Callsign.ToUpper());
  except
    on E: EDXCCRecordNotFoundException do
    begin
      ResetFields;
      Exit;
    end;
  end;

  DXCCRecord := FCountryFile.Get(Result.RecordIndex);

  eCountryName.Text := DXCCRecord.Country;
  eCQZone.Text := IntToStr(DXCCRecord.CQZone);
  eITUZone.Text := IntToStr(DXCCRecord.ITUZone);
  eContinent.Text := DXCCRecord.Continent;
  eLatitude.Text := FloatToStrF(DXCCRecord.Latitude, ffFixed, 0, 2);
  eLongitude.Text := FloatToStrF(DXCCRecord.Longitude, ffFixed, 0, 2);
  eGMTOffset.Text := FloatToStrF(DXCCRecord.LocalTimeOffsetFromGMT, ffFixed, 0, 2);
  ePrefix.Text := DXCCRecord.PrimaryPrefix;

  ConcatenatedAliases := '';
  for Index := Low(DXCCRecord.AliasPrefixes) to High(DXCCRecord.AliasPrefixes) do
  begin
    ConcatenatedAliases := ConcatenatedAliases + DXCCRecord.AliasPrefixes[Index].Prefix;
    if Index < High(DXCCRecord.AliasPrefixes) then
      ConcatenatedAliases := ConcatenatedAliases + ', ';
  end;
  mmPrefixes.Lines.Text := ConcatenatedAliases;

  LocationOverrides := DXCCRecord.AliasPrefixes[Result.AliasIndex].LocationOverrides;
  for Index := Low(LocationOverrides) to High(LocationOverrides) do
  begin
    case LocationOverrides[Index].Field of
      CQZone: eCQZone.Text := IntToStr(Integer(LocationOverrides[Index].Value));
      ITUZone: eITUZone.Text := IntToStr(Integer(LocationOverrides[Index].Value));
      Continent: eContinent.Text := String(LocationOverrides[Index].Value);
      Latitude: eLatitude.Text :=
          FloatToStrF(Single(LocationOverrides[Index].Value), ffFixed, 0, 2);
      Longitude: eLongitude.Text :=
          FloatToStrF(Single(LocationOverrides[Index].Value), ffFixed, 0, 2);
      LocalTimeOffsetFromGMT: eGMTOffset.Text :=
          FloatToStrF(Single(LocationOverrides[Index].Value), ffFixed, 0, 2);
    end;
  end;

  UpdateQuickView;
end;

procedure TfrmDXCC.FormActivate(Sender: TObject);
begin
  LastFocusedForm := frmDXCC;
end;

procedure TfrmDXCC.LoadDXCCFile(const FilePath: string);
begin
  if FileExists(FilePath) then
    FCountryFile := TCountryFile.Create(FilePath);
end;

procedure TfrmDXCC.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FCountryFile);
end;

end.
