unit saveas;

{$mode objfpc}{$H+}

interface

uses
  LCLIntf, LCLType, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Buttons, StdCtrls;

type
  TfrmSaveAs = class(TForm)
    gbSaveAs: TGroupBox;
    eFileName: TEdit;
    sbSave: TSpeedButton;
    sbCancel: TSpeedButton;
    procedure sbCancelClick(Sender: TObject);
    procedure sbSaveClick(Sender: TObject);
  private
    FFileName: TFileName;
  public
    property FileName: TFileName read FFileName;
  end;

var
  frmSaveAs: TfrmSaveAs;

implementation

{$R *.lfm}

procedure TfrmSaveAs.sbCancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TfrmSaveAs.sbSaveClick(Sender: TObject);
begin
  if eFileName.Text = '' then
  begin
    ShowMessage('Enter a filename to save your data.');
  end
  else
  begin
    FFileName := eFileName.Text + '.sqlite';
    ModalResult := mrOk;
    ShowMessage('Saving under name: [ ' + FFileName + ' ]');
  end;
end;

end.
