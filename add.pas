unit add;

{$mode objfpc}{$H+}

interface

uses
  LCLIntf, LCLType, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Buttons, StdCtrls, ExtCtrls, LazSysUtils;

type

  { TfrmAdd }

  TfrmAdd = class(TForm)
    eComment: TEdit;
    gbDate: TGroupBox;
    eDate: TEdit;
    gbComment: TGroupBox;
    sbGetCurrentDate: TSpeedButton;
    gbUTC: TGroupBox;
    eUTC: TEdit;
    sbGetCurrentTime: TSpeedButton;
    gbMHz: TGroupBox;
    gbCallsign: TGroupBox;
    sbCancel: TSpeedButton;
    sbAdd: TSpeedButton;
    gbMode: TGroupBox;
    gbQSL: TGroupBox;
    gbName: TGroupBox;
    gbQTH: TGroupBox;
    sbReset: TSpeedButton;
    pControls: TPanel;
    gbRSTs: TGroupBox;
    eRSTs: TEdit;
    gbRSTr: TGroupBox;
    eRSTr: TEdit;
    cbMode: TComboBox;
    cbMHz: TComboBox;
    eCallsign: TEdit;
    cbQSLs: TCheckBox;
    cbQSLr: TCheckBox;
    eName: TEdit;
    eQTH: TEdit;
    sbHints: TSpeedButton;
    procedure eCommentKeyPress(Sender: TObject; var Key: Char);
    function GetCurrentDate: string;
    function GetCurrentTime: string;
    procedure QuickInput;
    procedure SelectNextEdit(Key: Char; Sender: TWinControl);
    function GetListIndexByID(ID: string): Integer;
    procedure FindDuplicate(Callsign: string);
    procedure ResetFields;
    function IDGen(len, index: Integer): string;
    procedure sbGetCurrentDateClick(Sender: TObject);
    procedure sbGetCurrentTimeClick(Sender: TObject);
    procedure sbCancelClick(Sender: TObject);
    procedure AddToBase(index: Integer);
    procedure sbAddClick(Sender: TObject);
    procedure sbResetClick(Sender: TObject);
    procedure eDateKeyPress(Sender: TObject; var Key: Char);
    procedure eUTCKeyPress(Sender: TObject; var Key: Char);
    procedure eRSTsKeyPress(Sender: TObject; var Key: Char);
    procedure eRSTrKeyPress(Sender: TObject; var Key: Char);
    procedure eCallsignKeyPress(Sender: TObject; var Key: Char);
    procedure eNameKeyPress(Sender: TObject; var Key: Char);
    procedure eQTHKeyPress(Sender: TObject; var Key: Char);
    procedure cbMHzKeyPress(Sender: TObject; var Key: Char);
    procedure cbModeKeyPress(Sender: TObject; var Key: Char);
    procedure cbQSLsKeyPress(Sender: TObject; var Key: Char);
    procedure cbQSLrKeyPress(Sender: TObject; var Key: Char);
    procedure sbHintsClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmAdd: TfrmAdd;

implementation

uses main;

{$R *.lfm}

procedure TfrmAdd.ResetFields;
begin
  eDate.Text := '';
  eUTC.Text := '';
  cbMHz.ItemIndex := 0;
  cbMode.ItemIndex := 0;
  eCallsign.Text := '';
  cbQSLs.Checked := False;
  cbQSLr.Checked := False;
  eRSTs.Text := '599';
  eRSTr.Text := '599';
  eName.Text := '';
  eQTH.Text := '';
  eComment.Text := '';
end;

function TfrmAdd.IDGen(len, index: Integer): string;
var
  i, n: Integer;
begin
  Result := IntToStr(index);
  n := len - Length(Result);
  for i := 1 to n do
    Result := '0' + Result;
end;

procedure TfrmAdd.QuickInput;
var
  index: Integer;
begin
  with frmMain do
  begin
    FindDuplicate(eQICallsign.Text);
    sgData.RowCount := sgData.RowCount + 1;
    index := sgData.RowCount - 1;
    sgData.Cells[0, index] := GetCurrentDate;
    sgData.Cells[1, index] := GetCurrentTime;
    sgData.Cells[2, index] := cbQIMHz.Text;
    sgData.Cells[3, index] := cbQIMode.Text;
    sgData.Cells[4, index] := eQICallsign.Text;
    sgData.Cells[5, index] := eQIRSTs.Text;
    sgData.Cells[6, index] := eQIRSTr.Text;
    sgData.Cells[7, index] := '-';
    sgData.Cells[8, index] := '-';
    sgData.Cells[9, index] := '';
    sgData.Cells[10, index] := '';
    sgData.Cells[11, index] := '';
    FillList(index);
    ChangeItemCount(True);
  end;
  Modified := True;
end;

procedure TfrmAdd.AddToBase(index: Integer);
begin
  with frmMain do
  begin
    sgData.Cells[0, index] := frmAdd.eDate.Text;
    sgData.Cells[1, index] := frmAdd.eUTC.Text;
    sgData.Cells[2, index] := frmAdd.cbMHz.Text;
    sgData.Cells[3, index] := frmAdd.cbMode.Text;
    sgData.Cells[4, index] := frmAdd.eCallsign.Text;
    sgData.Cells[5, index] := frmAdd.eRSTs.Text;
    sgData.Cells[6, index] := frmAdd.eRSTr.Text;
    if cbQSLs.Checked then
      sgData.Cells[7, index] := '+'
    else
      sgData.Cells[7, index] := '-';
    if cbQSLr.Checked then
      sgData.Cells[8, index] := '+'
    else
      sgData.Cells[8, index] := '-';
    sgData.Cells[9, index] := frmAdd.eName.Text;
    sgData.Cells[10, index] := frmAdd.eQTH.Text;
    sgData.Cells[11, index] := frmAdd.eComment.Text;
  end;
end;

function TfrmAdd.GetListIndexByID(ID: string): Integer;
var
  y: Integer;
begin
  with frmMain do
  begin
    for y := 0 to lvList.Items.Count - 1 do
    begin
      if StrToInt(lvList.Items.Item[y].Caption) = StrToInt(ID) then
      begin
        Result := y;
        Break;
      end;
    end;
  end;
end;

procedure TfrmAdd.sbAddClick(Sender: TObject);
var
  y, Ly: Integer;
begin
  if sbAdd.Caption = 'Modify' then
  begin
    y := StrToInt(cID) - 1;
    Ly := GetListIndexByID(cID);
    AddToBase(y);
    with frmMain do
    begin
      ChangeData(Ly, 0, sgData.Cells[0, y]);
      ChangeData(Ly, 1, sgData.Cells[1, y]);
      ChangeData(Ly, 2, sgData.Cells[2, y]);
      ChangeData(Ly, 3, sgData.Cells[3, y]);
      ChangeData(Ly, 4, sgData.Cells[4, y]);
      ChangeData(Ly, 5, sgData.Cells[5, y]);
      ChangeData(Ly, 6, sgData.Cells[6, y]);
      if cbQSLs.Checked then
        ChangeData(Ly, 7, 'Yes')
      else
        ChangeData(Ly, 7, 'Not');
      if cbQSLr.Checked then
        ChangeData(Ly, 8, 'Yes')
      else
        ChangeData(Ly, 8, 'Not');
      ChangeData(Ly, 9, sgData.Cells[9, y]);
      ChangeData(Ly, 10, sgData.Cells[10, y]);
      ChangeData(Ly, 11, sgData.Cells[11, y]);
    end;
  end
  else
  begin
    FindDuplicate(frmAdd.eCallsign.Text);
    frmMain.sgData.RowCount := frmMain.sgData.RowCount + 1;
    y := frmMain.sgData.RowCount - 1;
    AddToBase(y);
    frmMain.FillList(y);
    frmMain.ChangeItemCount(True);
  end;
  ResetFields;
  eDate.SetFocus;
  Modified := True;
  frmMain.FillQuickInputWithLastEntry;
  Close;
end;

procedure TfrmAdd.SelectNextEdit(Key: Char; Sender: TWinControl);
begin
  if Key = #27 then
    Close
  else if HiWord(GetKeyState(VK_CONTROL)) <> 0 then
  begin
    //    showmessagE(inttostr(ord(key)));
    if Key = #18 then
      ResetFields
    else if Key = #10 then
      sbAdd.Click
    else if Key = #7 then
    begin
      if Sender = eDate then
        eDate.Text := GetCurrentDate
      else if Sender = eUTC then
        eUTC.Text := GetCurrentTime;
    end;
  end
  else
  begin
    if (Sender = cbQSLs) or (Sender = cbQSLr) then
    begin
      if (Key = #13) or (Key = #32) then
      begin
        if HiWord(GetKeyState(VK_SHIFT)) <> 0 then
          SelectNext(Sender as TWinControl, False, True)
        else
          SelectNext(Sender as TWinControl, True, True);
      end;
    end
    else
    begin
      if Key = #13 then
      begin
        if HiWord(GetKeyState(VK_SHIFT)) <> 0 then
          SelectNext(Sender as TWinControl, False, True)
        else
          SelectNext(Sender as TWinControl, True, True);
      end;
    end;
  end;
end;

procedure TfrmAdd.cbMHzKeyPress(Sender: TObject; var Key: Char);
begin
  SelectNextEdit(Key, cbMHz);
end;

procedure TfrmAdd.cbModeKeyPress(Sender: TObject; var Key: Char);
begin
  SelectNextEdit(Key, cbMode);
end;

procedure TfrmAdd.cbQSLrKeyPress(Sender: TObject; var Key: Char);
begin
  SelectNextEdit(Key, cbQSLr);
end;

procedure TfrmAdd.cbQSLsKeyPress(Sender: TObject; var Key: Char);
begin
  SelectNextEdit(Key, cbQSLs);
end;

procedure TfrmAdd.eCallsignKeyPress(Sender: TObject; var Key: Char);
begin
  SelectNextEdit(Key, eCallsign);
end;

procedure TfrmAdd.eDateKeyPress(Sender: TObject; var Key: Char);
begin
  SelectNextEdit(Key, eDate);
end;

procedure TfrmAdd.eNameKeyPress(Sender: TObject; var Key: Char);
begin
  SelectNextEdit(Key, eName);
end;

procedure TfrmAdd.eQTHKeyPress(Sender: TObject; var Key: Char);
begin
  SelectNextEdit(Key, eQTH);
end;

procedure TfrmAdd.eRSTrKeyPress(Sender: TObject; var Key: Char);
begin
  SelectNextEdit(Key, eRSTr);
end;

procedure TfrmAdd.eRSTsKeyPress(Sender: TObject; var Key: Char);
begin
  SelectNextEdit(Key, eRSTs);
end;

procedure TfrmAdd.eUTCKeyPress(Sender: TObject; var Key: Char);
begin
  SelectNextEdit(Key, eUTC);
end;

procedure TfrmAdd.eCommentKeyPress(Sender: TObject; var Key: Char);
begin
  SelectNextEdit(Key, eComment);
end;

procedure TfrmAdd.FindDuplicate(Callsign: string);
var
  y: Integer;
  s: string;
  Found: Boolean;
begin
  s := 'Callsign found in your base: ' + CrLf;
  with frmMain do
  begin
    Found := False;
    for y := 0 to sgData.RowCount - 1 do
    begin
      if AnsiCompareText(sgData.Cells[4, y], Callsign) = 0 then
      begin
        Found := True;
        s := s + 'No.:' + IntToStr(y + 1) + ', on date: [ ' + sgData.Cells[0, y] + ' ]' + CrLf;
      end;
    end;
    if Found then
      ShowMessage(s);
  end;
end;

procedure TfrmAdd.FormActivate(Sender: TObject);
begin
  LastFocusedForm := frmAdd;
end;

procedure TfrmAdd.sbCancelClick(Sender: TObject);
begin
  ResetFields;
  Close;
end;

function TfrmAdd.GetCurrentDate: string;
var
  st: TSystemTime;
begin
  DateTimeToSystemTime(NowUTC, st);
  Result := IDGen(4, st.wYear) + '.' + IDGen(2, st.wMonth) + '.' + IDGen(2, st.wDay);
end;

function TfrmAdd.GetCurrentTime: string;
var
  st: TSystemTime;
begin
  DateTimeToSystemTime(NowUTC, st);
  Result := IDGen(2, st.wHour) + ':' + IDGen(2, st.wMinute);
end;

procedure TfrmAdd.sbGetCurrentDateClick(Sender: TObject);
begin
  eDate.Text := GetCurrentDate;
end;

procedure TfrmAdd.sbGetCurrentTimeClick(Sender: TObject);
begin
  eUTC.Text := GetCurrentTime;
end;

procedure TfrmAdd.sbHintsClick(Sender: TObject);
var
  s: string;
begin
  s := 'Some hotkeys that should speed up the input process:' + CrLf + CrLf;
  s := s + 'Navigate with Tab and Shift+Tab or Enter and Shift+Enter.' + CrLf;
  s := s + 'To finish editing press Ctrl+Enter.' + CrLf;
  s := s + 'Cancel with Esc. Reset with Ctrl+R.' + CrLf;
  s := s + 'Get current date or time with Ctrl+G.';
  MessageDlg(s, mtInformation, [mbOK], 0);
end;

procedure TfrmAdd.sbResetClick(Sender: TObject);
begin
  ResetFields;
end;

end.
