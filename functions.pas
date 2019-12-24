unit functions;

{$mode objfpc}{$H+}

interface

uses Classes, SysUtils, IdHTTP, IdSSLOpenSSL;

function DownloadFile(const sURL, sLocalFileName: string): Boolean;
function FormatDXFreq(strFreq: string): string;
function NoSpace(strSpc: string): string;

implementation

uses main;

function DownloadFile(const sURL, sLocalFileName: string): Boolean;
var
  stream: TStream;
  sslIOHandler: TIdSSLIOHandlerSocketOpenSSL;
  httpClient: TIdHTTP;
begin
  Result := False;
  stream := TFileStream.Create(sLocalFileName, fmCreate);
  sslIOHandler := TIdSSLIOHandlerSocketOpenSSL.Create;
  sslIOHandler.SSLOptions.Mode := sslmClient;
  sslIOHandler.SSLOptions.SSLVersions :=
    [sslvSSLv2, sslvSSLv3, sslvTLSv1, sslvTLSv1_1, sslvTLSv1_2];
  httpClient := TIdHTTP.Create;
  httpClient.IOHandler := sslIOHandler;
  httpClient.HandleRedirects := True;
  httpClient.Request.UserAgent := ProdName + ' ' + ProdVer;
  try
    try
      httpClient.Get(sURL, stream);
      Result := True;
    except
      on E: Exception do
      begin
        Result := False;
      end;
    end;
  finally
    httpClient.Free;
    sslIOHandler.Free;
    stream.Free;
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


end.
