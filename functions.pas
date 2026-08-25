unit functions;

{$mode objfpc}{$H+}

interface

uses Classes, SysUtils, mormot.core.base, mormot.net.client;

function DownloadFile(const sURL, sLocalFileName: string): Boolean;
function FormatDXFreq(strFreq: string): string;
function NoSpace(strSpc: string): string;
function IDGen(len, index: Integer): string;
function GetCurrentDate: string;
function GetCurrentTime: string;

implementation

uses LazSysUtils, main;

function DownloadFile(const sURL, sLocalFileName: string): Boolean;
var
  data: RawByteString;
  headers: RawUTF8;
  status: Integer;
  fs: TFileStream;
begin
  Result := False;
  headers := 'User-Agent: ' + RawUTF8(ProdName + ' ' + ProdVer);
  try
    data := HttpGet(RawUTF8(sURL), headers, nil, False, @status, 10000, True);
    if (status = 200) and (Length(data) > 0) then
    begin
      fs := TFileStream.Create(sLocalFileName, fmCreate);
      try
        fs.WriteBuffer(data[1], Length(data));
        Result := True;
      finally
        fs.Free;
      end;
    end;
  except
    Result := False;
  end;
end;

function FormatDXFreq(strFreq: string): string;
var
  r: Real;
begin
  Result := strFreq;
  if Length(strFreq) > 0 then
  begin
    r := StrToFloatDef(strFreq, -1);
    if not ((strFreq[Length(strFreq) - 1] = '.') and (r > -1)) then
    begin
      Result := '';
      if r > -1 then
      begin
        r := r * 1000;
        Result := FloatToStr(r) + '.0';
      end;
    end;
  end;
end;

function NoSpace(strSpc: string): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to Length(strSpc) do
  begin
    if not (strSpc[i] = Chr(32)) then
      Result := Result + strSpc[i];
  end;
end;

function IDGen(len, index: Integer): string;
var
  i, n: Integer;
begin
  Result := IntToStr(index);
  n := len - Length(Result);
  for i := 1 to n do
    Result := '0' + Result;
end;

function GetCurrentDate: string;
var
  st: TSystemTime;
begin
  DateTimeToSystemTime(NowUTC, st);
  Result := IDGen(4, st.wYear) + '.' + IDGen(2, st.wMonth) + '.' + IDGen(2, st.wDay);
end;

function GetCurrentTime: string;
var
  st: TSystemTime;
begin
  DateTimeToSystemTime(NowUTC, st);
  Result := IDGen(2, st.wHour) + ':' + IDGen(2, st.wMinute);
end;

end.
