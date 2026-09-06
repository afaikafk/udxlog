unit LoggedThread;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, SysLog;

type
  TLoggedThread = class(TThread)
  private
    FLastLogMsg: string;
    FLastLogSeverity: TLogSeverity;
    procedure DoLog;
  protected
    procedure LogFromThread(const ASeverity: TLogSeverity; const AMsg: string);
  end;

implementation

procedure TLoggedThread.DoLog;
begin
  Log(FLastLogSeverity, FLastLogMsg);
end;

procedure TLoggedThread.LogFromThread(const ASeverity: TLogSeverity; const AMsg: string);
begin
  FLastLogSeverity := ASeverity;
  FLastLogMsg := AMsg;
  Synchronize(@DoLog);
end;

end.
