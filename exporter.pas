unit exporter;

{$mode objfpc}{$H+}

interface

uses
  LCLIntf, LCLType, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ComCtrls, StdCtrls, Printers;

type
  TfrmEditor = class(TForm)
    mmEdit: TMemo;
    tbExport: TToolBar;
    tbSave: TToolButton;
    tbPrint: TToolButton;
    tbSplit1: TToolButton;
    tbSplit2: TToolButton;
    ToolButton1: TToolButton;
    stfDialog: TSaveDialog;
    procedure GenText;
    function StrFill(len: Integer; src: string): string;
    function GetLongestItem(col: Integer): Integer;
    procedure FormShow(Sender: TObject);
    procedure ToolButton1Click(Sender: TObject);
    procedure tbSaveClick(Sender: TObject);
    procedure tbPrintClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmEditor: TfrmEditor;

implementation

uses main;

{$R *.lfm}

function TfrmEditor.StrFill(len: Integer; src: string): string;
var
  i, n: Integer;
begin
  Result := src;
  n := len - Length(src);
  if n > 0 then
  begin
    for i := 1 to n do
      Result := Result + ' ';
  end;
  Result := Result + ' |';
end;

procedure TfrmEditor.tbPrintClick(Sender: TObject);
var
  i, Line: Integer;
begin
  Line := 0;
  Printer.BeginDoc;
  for i := 0 to mmEdit.Lines.Count - 1 do
  begin
    Printer.Canvas.Font.Name := 'Fixedsys';
    Printer.Canvas.Font.Size := 9;
    Printer.Canvas.TextOut(0, Line, mmEdit.Lines.Strings[i]);
    Line := Line + Abs(Printer.Canvas.Font.Height);
    if (Line >= Printer.PageHeight) then
      Printer.NewPage;
  end;
  Printer.EndDoc;
end;

procedure TfrmEditor.tbSaveClick(Sender: TObject);
var
  cext: string;
  saveDialog: TSaveDialog;
begin
  saveDialog := TSaveDialog.Create(self);
  saveDialog.Title := 'Save';
  saveDialog.InitialDir := GetCurrentDir;
  saveDialog.Filter := 'Text file|*.txt|All files|*.*';
  saveDialog.DefaultExt := 'txt';
  saveDialog.FilterIndex := 1;
  if saveDialog.Execute then
  begin
    cext := '';
    if saveDialog.FilterIndex = 1 then
      cext := '.txt';
    mmEdit.Lines.SaveToFile(saveDialog.FileName + cext);
  end;
end;

procedure TfrmEditor.ToolButton1Click(Sender: TObject);
begin
  GenText;
end;

function TfrmEditor.GetLongestItem(col: Integer): Integer;
var
  y: Integer;
begin
  with frmMain do
  begin
    Result := Length(lvList.Columns.Items[col].Caption);
    for y := 0 to lvList.Items.Count - 1 do
    begin
      if lvList.Items.Item[y].Selected then
      begin
        if Result < Length(lvList.Items.Item[y].SubItems.Strings[col - 1]) then
          Result := Length(lvList.Items.Item[y].SubItems.Strings[col - 1]);
      end;
    end;
  end;
end;

procedure TfrmEditor.GenText;
var
  y, x, ci, MaxLen: Integer;
  tmp: string;
begin
  with frmMain do
  begin
    mmEdit.Clear;

    for x := 1 to lvList.Columns.Count - 1 do
    begin
      MaxLen := GetLongestItem(x);
      if x = 1 then
      begin
        tmp := StrFill(MaxLen, lvList.Columns.Items[x].Caption);
      end
      else
      begin
        tmp := tmp + StrFill(MaxLen, lvList.Columns.Items[x].Caption);
      end;
    end;
    mmEdit.Lines.Add(tmp);
    mmEdit.Lines.Add('');

    for x := 1 to lvList.Columns.Count - 1 do
    begin
      MaxLen := GetLongestItem(x);
      ci := 2;
      for y := 0 to lvList.Items.Count - 1 do
      begin
        if lvList.Items.Item[y].Selected then
        begin
          if x = 1 then
          begin
            mmEdit.Lines.Add(StrFill(MaxLen,
              lvList.Items.Item[y].SubItems.Strings[x - 1]));
          end
          else
          begin
            tmp := mmEdit.Lines.Strings[ci];
            tmp := tmp + StrFill(MaxLen, lvList.Items.Item[y].SubItems.Strings[x - 1]);
            mmEdit.Lines.Delete(ci);
            mmEdit.Lines.Insert(ci, tmp);
            Inc(ci);
          end;
        end;
      end;
    end;
  end;
end;

procedure TfrmEditor.FormActivate(Sender: TObject);
begin
  LastFocusedForm := frmEditor;
end;

procedure TfrmEditor.FormShow(Sender: TObject);
begin
  GenText;
end;

end.
