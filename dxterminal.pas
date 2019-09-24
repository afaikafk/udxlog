unit dxterminal;

{$MODE Delphi}

interface

uses
  LCLIntf, LCLType, LMessages, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Buttons, StdCtrls, IdBaseComponent, IdComponent, IdTCPConnection,
  IdTCPClient, IdTelnet, StrUtils, ComCtrls;

type
  TfrmDXTerminal = class(TForm)
    mmTerminal: TMemo;
    gbTerminal: TGroupBox;
    eCommand: TEdit;
    sbSendCommand: TSpeedButton;
    procedure DisplayNews(buff:string);
    procedure SendCommand(strSend:string);
    procedure FormCanResize(Sender: TObject; var NewWidth, NewHeight: Integer;
      var Resize: Boolean);
    procedure FormResize(Sender: TObject);
    procedure eCommandKeyPress(Sender: TObject; var Key: Char);
    procedure sbSendCommandClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmDXTerminal: TfrmDXTerminal;

implementation

uses main, functions;

{$R *.lfm}

procedure TfrmDXTerminal.SendCommand(strSend:string);
var i:integer;
begin
  with frmMain do begin
    if idTelnet.Connected then begin
      for i:=1 to Length(strSend) do idTelnet.SendCh(strSend[i]);
      idTelnet.SendCh(#13);
      eCommand.Clear;
    end;
  end;
end;

procedure TfrmDXTerminal.eCommandKeyPress(Sender: TObject; var Key: Char);
begin
  if Key=#13 then SendCommand(eCommand.Text);
end;

procedure TfrmDXTerminal.FormCanResize(Sender: TObject; var NewWidth,
  NewHeight: Integer; var Resize: Boolean);
begin
  if NewWidth<434 then NewWidth:=434;
  if NewHeight<275 then NewHeight:=275;
end;

procedure TfrmDXTerminal.FormResize(Sender: TObject);
begin
  mmTerminal.Width:=frmDXTerminal.Width-23;
  mmTerminal.Height:=frmDXTerminal.Height-97;
  gbTerminal.Top:=(mmTerminal.Top+mmTerminal.Height)+6;
  gbTerminal.Width:=mmTerminal.Width;
  eCommand.Width:=gbTerminal.Width-65;
  sbSendCommand.Left:=(eCommand.Left+eCommand.Width)+6;
end;

procedure TfrmDXTerminal.FormShow(Sender: TObject);
begin
  eCommand.SetFocus;
end;

procedure TfrmDXTerminal.DisplayNews(buff:string);
var i,k:integer;
    s:string;
    li:TListItem;
begin
  li:=frmMain.lvDXDisplay.Items.Insert(0);
  //extract spotter callsign
  i:=7;
  s:='';
  while buff[i]<>':' do begin
    s:=s+buff[i];
    Inc(i);
  end;
  Inc(i);
  li.Caption:=s;
  //extract freq
  s:='';
  for k:=i to 26 do s:=s+buff[k];
  s:=NoSpace(s);
  li.SubItems.Add(s);
  //extract partner callsign
  s:='';
  i:=27;
  while buff[i]<>Chr(32) do begin
    s:=s+buff[i];
    Inc(i);
  end;
  li.SubItems.Add(s);
  //extract comment
  s:='';
  for k:=40 to 70 do s:=s+buff[k];
  li.SubItems.Add(s);
  //extract time
  s:='';
  for k:=71 to 74 do s:=s+buff[k];
  li.SubItems.Add(s);
end;

procedure TfrmDXTerminal.sbSendCommandClick(Sender: TObject);
begin
  SendCommand(eCommand.Text);
end;

end.
