unit qrz;

{$mode objfpc}{$H+}

interface

uses
  LCLIntf, LCLType, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, StdCtrls, Buttons, IdHTTP, Dom, XMLRead;

type

  { TfrmQRZ }

  TfrmQRZ = class(TForm)
    eCity: TEdit;
    eQSL: TEdit;
    eEmail: TEdit;
    lblCity: TLabel;
    lblName: TLabel;
    eName: TEdit;
    eAddress: TEdit;
    eCountry: TEdit;
    lblAddress: TLabel;
    lblCountry: TLabel;
    lblQSL: TLabel;
    lblEmail: TLabel;
    pControls: TPanel;
    sbRefresh: TSpeedButton;
    sbClose: TSpeedButton;
    pData: TPanel;
    eCallsign: TEdit;
    lblCallsign: TLabel;
    procedure sbCloseClick(Sender: TObject);
    procedure sbRefreshClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormActivate(Sender: TObject);
  private
    function HttpGet(const sURL: string): string;
    function FindNodeText(const NodeName: string; node: TDOMNode): string;
    function GetSessionKey(const response: string): string;
    function CreateSession(): Boolean;
    procedure ParseCallsign(const response: string);
    procedure LookupCallsign(const callsign: string);

  public
    { Public declarations }
  end;

const
  baseURL: string = 'https://xmldata.qrz.com/xml/1.40/';

var
  frmQRZ: TfrmQRZ;
  sessionKey: string;

implementation

uses main, options;

{$R *.lfm}

function TfrmQRZ.HttpGet(const sURL: string): string;
var
  httpClient: TIdHTTP;
begin
  httpClient := TIdHTTP.Create(nil);
  try
    Result := httpClient.Get(sURL);
  finally
    httpClient.Free;
  end;
end;

function TfrmQRZ.FindNodeText(const NodeName: string; node: TDOMNode): string;
begin
  Result := '';
  if (node <> nil) then
  begin
    node := node.FindNode(NodeName);
    if (node <> nil) then
      Result := node.TextContent;
  end;
end;

function TfrmQRZ.GetSessionKey(const response: string): string;
var
  stream: TStringStream;
  xml: TXMLDocument;
  node: TDOMNode;
begin
  Result := '';
  stream := TStringStream.Create(response);
  try
    ReadXMLFile(xml, stream);
    node := xml.DocumentElement.FindNode('Session');
    Result := FindNodeText('Key', node);
  finally
    xml.Free;
    stream.Free;
  end;
end;

function TfrmQRZ.CreateSession(): Boolean;
const
  agentParam: string = 'agent=';
  usernameParam: string = 'username=';
  passwordParam: string = 'password=';
var
  url, response: string;
begin
  url := baseURL + '?' + usernameParam + frmOptions.eQRZUsername.Text +
    ';' + passwordParam + frmOptions.eQRZPassword.Text + ';' +
    agentParam + ProdName + ProdVer;
  response := HttpGet(url);
  sessionKey := GetSessionKey(response);
  Result := not (sessionKey = '');
end;

procedure TfrmQRZ.ParseCallsign(const response: string);
var
  stream: TStringStream;
  xml: TXMLDocument;
  node: TDOMNode;
begin
  stream := TStringStream.Create(response);
  try
    ReadXMLFile(xml, stream);
    node := xml.DocumentElement.FindNode('Callsign');
    if (node <> nil) then
    begin
      eName.Text := FindNodeText('fname', node);
      eName.Text := eName.Text + ' ' + FindNodeText('name', node);
      eAddress.Text := FindNodeText('addr1', node);
      eCity.Text := FindNodeText('addr2', node);
      eCountry.Text := FindNodeText('country', node);
      eQSL.Text := FindNodeText('qslmgr', node);
      eEmail.Text := FindNodeText('email', node);
    end
    else
    begin
      ShowMessage('Callsign not found.');
    end;
  finally
    xml.Free;
    stream.Free;
  end;
end;

procedure TfrmQRZ.LookupCallsign(const callsign: string);
const
  sessionParam: string = 's=';
  callsignParam: string = 'callsign=';
var
  url, response: string;
begin
  url := baseURL + '?' + sessionParam + sessionKey + ';' + callsignParam + callsign;

  response := HttpGet(url);
  { Check if session key was present in response and if not, reset the session variable }
  { This will make subsequent requests recreate the session }
  if GetSessionKey(response) = '' then
  begin
    sessionKey := '';
  end
  else
  begin
    ParseCallsign(response);
  end;
end;

procedure TfrmQRZ.FormActivate(Sender: TObject);
begin
  LastFocusedForm := frmQRZ;
end;

procedure TfrmQRZ.FormShow(Sender: TObject);
begin
  eCallsign.Text := frmMain.eCallsign.Text;
  sbRefresh.Click;
end;

procedure TfrmQRZ.sbCloseClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmQRZ.sbRefreshClick(Sender: TObject);
begin
  eName.Clear;
  eAddress.Clear;
  eCity.Clear;
  eCountry.Clear;
  eQSL.Clear;
  eEmail.Clear;
  eName.Clear;

  if sessionKey = '' then
  begin
    if not (CreateSession) then
    begin
      ShowMessage('Login to qrz.com failed.');
      Exit;
    end;
  end;

  LookupCallsign(eCallsign.Text);
end;

end.
