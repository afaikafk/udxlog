program migrate2sqlite;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  Classes, SysUtils, CustApp, DXDataSQLite
  { you can add units after this };

type

  { migrate2sqlite }

  Migrate2SqliteApp = class(TCustomApplication)
  protected
    procedure DoRun; override;
  public
    constructor Create(TheOwner: TComponent); override;
    destructor Destroy; override;
    procedure WriteHelp; virtual;
  end;

{ migrate2sqlite }

const
  RecordFieldCount = 12;
  RecordDelimiter = ';';

function ReadLegacyRecord(const RawLine: string;
  const FormatSettings: TFormatSettings): TDXDataRecord;
var
  Fields: TStringArray;
begin
  Fields := RawLine.Split([RecordDelimiter]);
  if Length(Fields) <> RecordFieldCount then
    raise EInvalidDXRecordException.CreateFmt(
      'Expected %d fields in legacy record, got %d.',
      [RecordFieldCount, Length(Fields)]);

  Result := TDXDataRecord.Create;
  try
    Result.DateFromString(Fields[0], FormatSettings);
    Result.TimeFromString(Fields[1], FormatSettings);
    Result.MHzFromString(Fields[2]);
    Result.Mode := Fields[3];
    Result.Callsign := Fields[4];
    Result.RSTs := Fields[5];
    Result.RSTr := Fields[6];
    Result.QSLSent := Fields[7] = '+';
    Result.QSLReceived := Fields[8] = '+';
    Result.Name := Fields[9];
    Result.QTH := Fields[10];
    Result.Comment := Fields[11];
  except
    Result.Free;
    raise;
  end;
end;

procedure Migrate2SqliteApp.DoRun;
var
  ErrorMsg: string;
  SrcPath, DstPath: string;
  Input: TStringList;
  TargetDB: TDXDatabase;
  DataRecord: TDXDataRecord;
  Index: SizeInt;
begin
  // quick check parameters
  ErrorMsg:=CheckOptions('h', 'help');
  if ErrorMsg<>'' then begin
    ShowException(Exception.Create(ErrorMsg));
    Terminate;
    Exit;
  end;

  // parse parameters
  if HasOption('h', 'help') then begin
    WriteHelp;
    Terminate;
    Exit;
  end;

  try
    if ParamCount < 1 then
    begin
      WriteHelp;
      Terminate;
      Exit;
    end;

    SrcPath := ExpandFileName(ParamStr(1));
    if ParamCount >= 2 then
      DstPath := ExpandFileName(ParamStr(2))
    else
      DstPath := ChangeFileExt(SrcPath, '.sqlite');

    if not FileExists(SrcPath) then
      raise Exception.Create('Source file not found: ' + SrcPath);
    if SameText(SrcPath, DstPath) then
      raise Exception.Create('Source and output paths must be different.');
    if FileExists(DstPath) then
      raise Exception.Create('Output file already exists: ' + DstPath);

    Input := TStringList.Create;
    try
      Input.LoadFromFile(SrcPath);
      TargetDB := TDXDatabase.Create(DstPath);
      try
        TargetDB.Open;
        TargetDB.BeginBatch;
        try
          for Index := 0 to Input.Count - 1 do
          begin
            DataRecord := ReadLegacyRecord(Input[Index], TargetDB.FormatSettings);
            try
              TargetDB.Add(DataRecord);
              DataRecord := nil;
            finally
              DataRecord.Free;
            end;
          end;
          TargetDB.CommitBatch;
        except
          TargetDB.RollbackBatch;
          raise;
        end;
        TargetDB.Save;
        Writeln('Migration complete. Records: ', Input.Count,
          '. Output: ', DstPath);
      finally
        TargetDB.Free;
      end;
    finally
      Input.Free;
    end;
  except
    on E: Exception do
    begin
      Writeln('Migration failed: ', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;

  // stop program loop
  Terminate;
end;

constructor Migrate2SqliteApp.Create(TheOwner: TComponent);
begin
  inherited Create(TheOwner);
  StopOnException:=True;
end;

destructor Migrate2SqliteApp.Destroy;
begin
  inherited Destroy;
end;

procedure Migrate2SqliteApp.WriteHelp;
begin
  { add your help code here }
  Writeln('Usage: migrate2sqlite <source_db_file> [output_sqlite_file]');
end;

var
  Application: Migrate2SqliteApp;
begin
  Application:=Migrate2SqliteApp.Create(nil);
  Application.Title:='migrate2sqlite';
  Application.Run;
  Application.Free;
end.

