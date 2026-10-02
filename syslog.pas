unit SysLog;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, Clipbrd, Menus;

type

  { TLogForm }

  TLogSeverity = (lsInfo, lsWarning, lsError);

  TLogForm = class(TForm)
    lvLog: TListView;
    pmlAutoScroll: TMenuItem;
    pmlClear: TMenuItem;
    pmlSave: TMenuItem;
    pmlCopy: TMenuItem;
    pmLog: TPopupMenu;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormResize(Sender: TObject);
    procedure pmlClearClick(Sender: TObject);
    procedure pmlCopyClick(Sender: TObject);
    procedure pmlSaveClick(Sender: TObject);
  private
    FShuttingDown: Boolean;
  public
    destructor Destroy; override;
    procedure InsertLog(const ASeverity: TLogSeverity; const AMsg: string);
    procedure Resize; override;
  end;

var
  LogForm: TLogForm;

procedure Log(const ASeverity: TLogSeverity; const AMsg: string);
procedure SetLogFilePath(const APath: string);

implementation

{$R *.lfm}
uses main;

var
  FLogFilePath: string = '';

function SeverityToString(const ASeverity: TLogSeverity): string;
begin
  case ASeverity of
    lsInfo: Result := 'Info';
    lsWarning: Result := 'Warning';
    lsError: Result := 'Error';
  else
    Result := 'Info';
  end;
end;

procedure TLogForm.FormCreate(Sender: TObject);
begin
  FShuttingDown := False;
  if Assigned(lvLog) then
  begin
    lvLog.Items.Clear;
    lvLog.Columns.Clear;
    lvLog.Columns.Add.Caption := 'Date/Time';
    lvLog.Columns.Add.Caption := 'Severity';
    lvLog.Columns.Add.Caption := 'Message';
    try
      // set initial widths: datetime 160, severity 80, message rest
      lvLog.Columns.Items[0].Width := 160;
      lvLog.Columns.Items[1].Width := 80;
      lvLog.Columns.Items[2].Width := lvLog.ClientWidth - 160 - 80 - 8;
    except
      // ignore errors during startup
    end;
    // default auto-scroll true
    pmlAutoScroll.Checked := True;
  end;
end;

destructor TLogForm.Destroy;
begin
  FShuttingDown := True;
  if LogForm = Self then
    LogForm := nil;
  inherited Destroy;
end;

procedure TLogForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  if Assigned(frmMain) then
    frmMain.pmtLogger.Checked := False;
  CloseAction := caHide;
end;

procedure TLogForm.FormResize(Sender: TObject);
begin
  if not Assigned(lvLog) then Exit;
  if lvLog.Columns.Count >= 3 then
  begin
    try
      lvLog.Columns.Items[0].Width := 160;
      lvLog.Columns.Items[1].Width := 80;
      lvLog.Columns.Items[2].Width := lvLog.ClientWidth - 160 - 80 - 8;
    except
      // ignore resize errors during shutdown
    end;
  end;
end;

procedure TLogForm.pmlClearClick(Sender: TObject);
begin
  lvLog.Clear;
end;

procedure TLogForm.pmlCopyClick(Sender: TObject);
var
  i: Integer;
  sl: TStringList;
  itm: TListItem;
begin
  sl := TStringList.Create;
  try
    for i := 0 to lvLog.Items.Count - 1 do
    begin
      itm := lvLog.Items[i];
      if itm.Selected then
        sl.Add(itm.Caption + #9 + itm.SubItems[0] + #9 + itm.SubItems[1]); // Tab-separated: DateTime, Severity, Message
    end;
    if sl.Count > 0 then
      Clipboard.AsText := sl.Text;
  finally
    sl.Free;
  end;
end;

procedure TLogForm.pmlSaveClick(Sender: TObject);
var
  sd: TSaveDialog;
  sl: TStringList;
  i: Integer;
  itm: TListItem;
  anySelected: Boolean;
begin
  if not Assigned(lvLog) then Exit;
  sd := TSaveDialog.Create(Self);
  try
    sd.Title := 'Save Log';
    sd.Filter := 'Text files|*.txt|All files|*.*';
    if sd.Execute then
    begin
      sl := TStringList.Create;
      try
        anySelected := lvLog.SelCount > 0;
        for i := 0 to lvLog.Items.Count - 1 do
        begin
          itm := lvLog.Items[i];
          if anySelected then
          begin
            if itm.Selected then
              sl.Add(itm.Caption + #9 + itm.SubItems[0] + #9 + itm.SubItems[1]);
          end else
            sl.Add(itm.Caption + #9 + itm.SubItems[0] + #9 + itm.SubItems[1]);
        end;
        sl.SaveToFile(sd.FileName);
      finally
        sl.Free;
      end;
    end;
  finally
    sd.Free;
  end;
end;

procedure TLogForm.InsertLog(const ASeverity: TLogSeverity; const AMsg: string);
var
  li: TListItem;
begin
  // TListView.Items is owned by the control. Reading the property while the
  // component is being destroyed can itself dereference a stale control.
  if FShuttingDown or (csDestroying in ComponentState) then
    Exit;
  if not Assigned(lvLog) then
    Exit;
  try
    li := lvLog.Items.Add;
    li.Caption := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
    li.SubItems.Add(SeverityToString(ASeverity));
    li.SubItems.Add(AMsg);
    try
      if pmlAutoScroll.Checked then
        li.MakeVisible(True);
    except
      // ignore if UI is being destroyed
    end;
  except
    // ignore exceptions during shutdown
  end;
end;

procedure TLogForm.Resize;
begin
  inherited Resize;
end;

procedure Log(const ASeverity: TLogSeverity; const AMsg: string);
var f: TextFile;
begin
  if not Assigned(LogForm) then Exit;
  try
    LogForm.InsertLog(ASeverity, AMsg);
  except
    // ignore logging errors during shutdown
  end;
  // also append to disk if configured
  if FLogFilePath <> '' then
  begin
    try
      if FileExists(FLogFilePath) then
      begin
        AssignFile(f, FLogFilePath);
        Append(f);
      end
      else
      begin
        AssignFile(f, FLogFilePath);
        Rewrite(f);
      end;
      try
        Writeln(f, FormatDateTime('yyyy-mm-dd hh:nn:ss', Now) + #9 + SeverityToString(ASeverity) + #9 + AMsg);
      finally
        CloseFile(f);
      end;
    except
      // ignore file write errors
      try
        CloseFile(f);
      except
      end;
    end;
  end;
end;

procedure SetLogFilePath(const APath: string);
var
  f: TextFile;
  i: Integer;
begin
  FLogFilePath := APath;
  if (FLogFilePath <> '') then
  begin
    try
      AssignFile(f, FLogFilePath);
      Rewrite(f);
      try
        // Flush existing UI log entries into the new file so early logs are persisted
        if Assigned(LogForm) and Assigned(LogForm.lvLog) then
        begin
          try
            // write headerless lines matching Log() format
            for i := 0 to LogForm.lvLog.Items.Count - 1 do
            begin
              with LogForm.lvLog.Items[i] do
              begin
                Writeln(f, Caption + #9 + SubItems[0] + #9 + SubItems[1]);
              end;
            end;
          except
            // ignore any read issues
          end;
        end;
      finally
        CloseFile(f);
      end;
    except
      // ignore file creation errors
      try
        CloseFile(f);
      except
      end;
    end;
  end;
end;

end.
