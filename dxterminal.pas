unit dxterminal;

{$mode objfpc}{$H+}

interface

uses
  LCLIntf, LCLType, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Buttons, StdCtrls, IdComponent, IdTCPConnection,
  IdTelnet, ComCtrls;

type
  TfrmDXTerminal = class(TForm)
    mmTerminal: TMemo;
    gbTerminal: TGroupBox;
    eCommand: TEdit;
    sbSendCommand: TSpeedButton;
    procedure DisplayNews(buff: string);
    procedure SendCommand(strSend: string);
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

procedure TfrmDXTerminal.SendCommand(strSend: string);
var
  i: Integer;
begin
  with frmMain do
  begin
    if idTelnet.Connected then
    begin
      for i := 1 to Length(strSend) do
        idTelnet.SendCh(strSend[i]);
      idTelnet.SendCh(#13);
      eCommand.Clear;
    end;
  end;
end;

procedure TfrmDXTerminal.eCommandKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
    SendCommand(eCommand.Text);
end;

procedure TfrmDXTerminal.FormShow(Sender: TObject);
begin
  eCommand.SetFocus;
end;

procedure TfrmDXTerminal.DisplayNews(buff: string);
var
  i, k: Integer;
  s: string;
  li: TListItem;
begin
  li := frmMain.lvDXDisplay.Items.Insert(0);
  //extract spotter callsign
  i := 7;
  s := '';
  while buff[i] <> ':' do
  begin
    s := s + buff[i];
    Inc(i);
  end;
  Inc(i);
  li.Caption := s;
  //extract freq
  s := '';
  for k := i to 26 do
    s := s + buff[k];
  s := NoSpace(s);
  li.SubItems.Add(s);
  //extract partner callsign
  s := '';
  i := 27;
  while buff[i] <> Chr(32) do
  begin
    s := s + buff[i];
    Inc(i);
  end;
  li.SubItems.Add(s);
  //extract comment
  s := '';
  for k := 40 to 70 do
    s := s + buff[k];
  li.SubItems.Add(s);
  //extract time
  s := '';
  for k := 71 to 74 do
    s := s + buff[k];
  li.SubItems.Add(s);
end;

procedure TfrmDXTerminal.sbSendCommandClick(Sender: TObject);
begin
  SendCommand(eCommand.Text);
end;

end.
