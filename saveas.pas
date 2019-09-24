unit saveas;

{$MODE Delphi}

interface

uses
  LCLIntf, LCLType, LMessages, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Buttons, StdCtrls;

type
  TfrmSaveAs = class(TForm)
    gbSaveAs: TGroupBox;
    eFileName: TEdit;
    sbSave: TSpeedButton;
    sbCancel: TSpeedButton;
    procedure sbCancelClick(Sender: TObject);
    procedure sbSaveClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmSaveAs: TfrmSaveAs;

implementation

uses main;

{$R *.lfm}

procedure TfrmSaveAs.FormActivate(Sender: TObject);
begin
  LastFocusedForm:=frmSaveAs;
end;

procedure TfrmSaveAs.sbCancelClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmSaveAs.sbSaveClick(Sender: TObject);
begin
  CFName:=eFileName.Text+'.dxb';
  Close;
  ShowMessage('Saved under name: [ '+CFName+' ]');
end;

end.
