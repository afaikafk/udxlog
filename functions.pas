unit functions;

{$MODE Delphi}

interface

uses Classes,SysUtils,IdHTTP;

function DownloadFile(const sURL, sLocalFileName:string): Boolean;
function FormatDXFreq(strFreq:string):string;
function NoSpace(strSpc:string):string;

implementation

function DownloadFile(const sURL, sLocalFileName:string): Boolean;
var
  stream:TStream;
  httpClient:TIdHTTP;
begin
  Result:=False;
  stream:=TFileStream.Create(sLocalFileName, fmCreate);
  httpClient:=TIdHTTP.Create(nil);
  try
    httpClient.Get(sURL, stream);
    Result:=True;
  finally
    stream.Free;
  end;
end;

function FormatDXFreq(strFreq:string):string;
var r:Real;
begin
  Result:=strFreq;
  if Length(strFreq)>0 then begin
    r:=StrToFloatDef(strFreq,-1);
    if not((strFreq[Length(strFreq)-1]='.') and (r>-1)) then begin
      Result:='';
      if r>-1 then begin
        r:=r*1000;
        Result:=FloatToStr(r)+'.0';
      end;
    end;
  end;
end;

function NoSpace(strSpc:string):string;
var i:integer;
begin
  Result:='';
  for i:=1 to Length(strSpc) do begin
    if not(strSpc[i]=Chr(32)) then Result:=Result+strSpc[i];
  end;
end;


end.
