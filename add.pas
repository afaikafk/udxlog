unit add;

{$mode objfpc}{$H+}

interface

uses
  LCLIntf, LCLType, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Buttons, StdCtrls, ExtCtrls, EditBtn, DXDataSQLite;

type

  { TfrmAdd }

  TfrmAdd = class(TForm)
    deDate: TDateEdit;
    eComment: TEdit;
    gbDate: TGroupBox;
    gbComment: TGroupBox;
    gbUTC: TGroupBox;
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
    teTime: TTimeEdit;
    procedure eCommentKeyPress(Sender: TObject; var Key: Char);
    procedure sbCancelClick(Sender: TObject);
    procedure sbAddClick(Sender: TObject);
    procedure sbResetClick(Sender: TObject);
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
    procedure deDateKeyPress(Sender: TObject; var Key: Char);
    procedure teTimeKeyPress(Sender: TObject; var Key: Char);

  public
    procedure SetupForAdd;
    procedure SetupForModify;
    procedure ResetFields;
    procedure PopulateFields(DataRecord: TDXDataRecord);
    function CollectFields: TDXDataRecord;
  private
    procedure HandleKeyPress(Key: Char; Sender: TWinControl);
  private
    FDataRecordId: TDXDataRecordId;
  public
    property DataRecordId: TDXDataRecordId read FDataRecordId write FDataRecordId;

  end;

var
  frmAdd: TfrmAdd;

implementation

{$R *.lfm}

uses LazSysUtils;

const
  DefaultRST: Integer = 599;

procedure TfrmAdd.SetupForAdd;
var
  Timestamp: TDateTime;
begin
  Caption := 'Add';
  sbAdd.Caption := 'Add';
  Timestamp := NowUTC;
  deDate.Date := Trunc(Timestamp);
  teTime.Time := Frac(Timestamp);
end;

procedure TfrmAdd.SetupForModify;
begin
  Caption := 'Modify';
  sbAdd.Caption := 'Modify';
end;

procedure TfrmAdd.ResetFields;
begin
  deDate.Clear;
  teTime.Clear;
  cbMHz.ClearSelection;
  cbMode.ClearSelection;
  eCallsign.Clear;
  cbQSLs.Checked := False;
  cbQSLr.Checked := False;
  eRSTs.Text := IntToStr(DefaultRST);
  eRSTr.Text := IntToStr(DefaultRST);
  eName.Clear;
  eQTH.Clear;
  eComment.Clear;
end;

procedure TfrmAdd.PopulateFields(DataRecord: TDXDataRecord);
begin
  deDate.Date := DataRecord.Date;
  teTime.Time := DataRecord.Time;
  cbMHz.Text := DataRecord.MHzToString;
  cbMode.Text := DataRecord.Mode;
  eCallsign.Text := DataRecord.Callsign;
  eRSTs.Text := DataRecord.RSTsToString;
  eRSTr.Text := DataRecord.RSTrToString;
  cbQSLs.Checked := DataRecord.QSLSent;
  cbQSLr.Checked := DataRecord.QSLReceived;
  eName.Text := DataRecord.Name;
  eQTH.Text := DataRecord.QTH;
  eComment.Text := DataRecord.Comment;
end;

function TfrmAdd.CollectFields: TDXDataRecord;
begin
  Result := TDXDataRecord.Create;
  Result.Date := deDate.Date;
  Result.Time := teTime.Time;
  Result.MHzFromString(cbMHz.Text);
  Result.Mode := cbMode.Text;
  Result.Callsign := eCallsign.Text;
  Result.RSTsFromString(eRSTs.Text);
  Result.RSTrFromString(eRSTr.Text);
  Result.QSLSent := cbQSLs.Checked;
  Result.QSLReceived := cbQSLr.Checked;
  Result.Name := eName.Text;
  Result.QTH := eQTH.Text;
  Result.Comment := eComment.Text;
end;

procedure TfrmAdd.sbAddClick(Sender: TObject);
begin
  deDate.SetFocus;
  { Closes the dialog with `success` result }
  ModalResult := mrOk;
end;

procedure TfrmAdd.HandleKeyPress(Key: Char; Sender: TWinControl);
type
  TKeyCodes = set of Char;
const
  EnterKeyCodes: TKeyCodes = [Char(10), Char(13)];
var
  Ctrl, Shift: Boolean;
begin
  Ctrl := (HiWord(GetKeyState(VK_CONTROL)) <> 0);
  Shift := (HiWord(GetKeyState(VK_SHIFT)) <> 0);

  if Key = Char(VK_ESCAPE) then
    { Closes the dialog with `cancelled` result }
    ModalResult := mrCancel
  else if Ctrl and (Key = Char(VK_R)) then
    ResetFields
  else if Ctrl and (Key in EnterKeyCodes) then
    sbAdd.Click
  else if Shift and (Key in EnterKeyCodes) then
    SelectNext(Sender, False, True)
  else if Key = Char(VK_RETURN) then
    SelectNext(Sender, True, True);
end;

procedure TfrmAdd.cbMHzKeyPress(Sender: TObject; var Key: Char);
begin
  HandleKeyPress(Key, cbMHz);
end;

procedure TfrmAdd.cbModeKeyPress(Sender: TObject; var Key: Char);
begin
  HandleKeyPress(Key, cbMode);
end;

procedure TfrmAdd.cbQSLrKeyPress(Sender: TObject; var Key: Char);
begin
  HandleKeyPress(Key, cbQSLr);
end;

procedure TfrmAdd.cbQSLsKeyPress(Sender: TObject; var Key: Char);
begin
  HandleKeyPress(Key, cbQSLs);
end;

procedure TfrmAdd.eCallsignKeyPress(Sender: TObject; var Key: Char);
begin
  HandleKeyPress(Key, eCallsign);
end;

procedure TfrmAdd.eNameKeyPress(Sender: TObject; var Key: Char);
begin
  HandleKeyPress(Key, eName);
end;

procedure TfrmAdd.eQTHKeyPress(Sender: TObject; var Key: Char);
begin
  HandleKeyPress(Key, eQTH);
end;

procedure TfrmAdd.eRSTrKeyPress(Sender: TObject; var Key: Char);
begin
  HandleKeyPress(Key, eRSTr);
end;

procedure TfrmAdd.eRSTsKeyPress(Sender: TObject; var Key: Char);
begin
  HandleKeyPress(Key, eRSTs);
end;

procedure TfrmAdd.eCommentKeyPress(Sender: TObject; var Key: Char);
begin
  HandleKeyPress(Key, eComment);
end;

procedure TfrmAdd.deDateKeyPress(Sender: TObject; var Key: Char);
begin
  HandleKeyPress(Key, deDate);
end;

procedure TfrmAdd.teTimeKeyPress(Sender: TObject; var Key: Char);
begin
  HandleKeyPress(Key, teTime);
end;

procedure TfrmAdd.sbCancelClick(Sender: TObject);
begin
  ResetFields;
  { Closes the dialog with `cancelled` result }
  ModalResult := mrCancel;
end;

procedure TfrmAdd.sbHintsClick(Sender: TObject);
var
  Message: string;
begin
  Message := 'Some hotkeys that should speed up the input process:' +
    LineEnding + LineEnding;
  Message := Message + 'Navigate with Tab and Shift+Tab or Enter and Shift+Enter.' +
    LineEnding;
  Message := Message + 'To finish editing press Ctrl+Enter.' + LineEnding;
  Message := Message + 'Cancel with Esc. Reset with Ctrl+R.';
  MessageDlg(Message, mtInformation, [mbOK], 0);
end;

procedure TfrmAdd.sbResetClick(Sender: TObject);
begin
  ResetFields;
end;

end.
