unit qrz;

{$mode objfpc}{$H+}

interface

uses
  LCLIntf, LCLType, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, StdCtrls, Buttons, Dom, XMLRead, mormot.core.base,
  mormot.net.client;

type
  TQRZWorker = class;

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
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
  private
    FActiveWorker: TQRZWorker;
    procedure DetachWorker;
  public
    procedure LookupCallsign(const ACallsign: string);
    procedure ApplyQueryResult(const AName, AAddress, ACity, ACountry, AQSL, AEmail, AErrorMsg: string;
      AFound: Boolean; const ANewSessionKey: string);
  end;

  { Background worker thread for non-blocking QRZ HTTP requests }
  TQRZWorker = class(TThread)
  private
    FForm: TfrmQRZ;
    FCallsign: string;
    FUsername: string;
    FPassword: string;
    FProdInfo: string;
    FSessionKey: string;

    FNewSessionKey: string;
    FName, FAddress, FCity, FCountry, FQSL, FEmail: string;
    FErrorMsg: string;
    FFound: Boolean;

    procedure UpdateGUI;
    function ExtractNodeText(const NodeName: string; ParentNode: TDOMNode): string;
  protected
    procedure Execute; override;
  public
    constructor Create(AForm: TfrmQRZ; const ACallsign, AUsername, APassword, AProdInfo, ASessionKey: string);
    procedure CancelFormBinding;
  end;

const
  baseURL: string = 'https://xmldata.qrz.com/xml/1.40/';

var
  frmQRZ: TfrmQRZ;
  sessionKey: string;

implementation

uses main, options;

{$R *.lfm}

{ TQRZWorker }

constructor TQRZWorker.Create(AForm: TfrmQRZ; const ACallsign, AUsername, APassword, AProdInfo, ASessionKey: string);
begin
  inherited Create(True);
  FForm := AForm;
  FCallsign := ACallsign;
  FUsername := AUsername;
  FPassword := APassword;
  FProdInfo := AProdInfo;
  FSessionKey := ASessionKey;
  FreeOnTerminate := True;
end;

procedure TQRZWorker.CancelFormBinding;
begin
  FForm := nil;
end;

function TQRZWorker.ExtractNodeText(const NodeName: string; ParentNode: TDOMNode): string;
var
  n: TDOMNode;
begin
  Result := '';
  if ParentNode <> nil then
  begin
    n := ParentNode.FindNode(UnicodeString(NodeName));
    if n <> nil then
      Result := UTF8Encode(n.TextContent);
  end;
end;

procedure TQRZWorker.Execute;
var
  url, response: string;
  stream: TStringStream;
  xml: TXMLDocument;
  node, sessionNode: TDOMNode;
  currentKey: string;
begin
  try
    currentKey := FSessionKey;

    if currentKey = '' then
    begin
      url := baseURL + '?username=' + FUsername + ';password=' + FPassword + ';agent=' + FProdInfo;
      response := String(HttpGet(RawUTF8(url), nil, False, nil, 3000, True));

      if response <> '' then
      begin
        stream := TStringStream.Create(response);
        try
          ReadXMLFile(xml, stream);
          sessionNode := xml.DocumentElement.FindNode(UnicodeString('Session'));
          currentKey := ExtractNodeText('Key', sessionNode);
        finally
          xml.Free;
          stream.Free;
        end;
      end;

      if currentKey = '' then
      begin
        FErrorMsg := 'Login to qrz.com failed.';
        Synchronize(@UpdateGUI);
        Exit;
      end;

      FNewSessionKey := currentKey;
    end;

    if Trim(FCallsign) <> '' then
    begin
      url := baseURL + '?s=' + currentKey + ';callsign=' + FCallsign;
      response := String(HttpGet(RawUTF8(url), nil, False, nil, 3000, True));

      if response <> '' then
      begin
        stream := TStringStream.Create(response);
        try
          ReadXMLFile(xml, stream);

          sessionNode := xml.DocumentElement.FindNode(UnicodeString('Session'));
          if ExtractNodeText('Key', sessionNode) = '' then
            FNewSessionKey := '';

          node := xml.DocumentElement.FindNode(UnicodeString('Callsign'));
          if node <> nil then
          begin
            FFound := True;
            FName := Trim(ExtractNodeText('fname', node) + ' ' + ExtractNodeText('name', node));
            FAddress := ExtractNodeText('addr1', node);
            FCity := ExtractNodeText('addr2', node);
            FCountry := ExtractNodeText('country', node);
            FQSL := ExtractNodeText('qslmgr', node);
            FEmail := ExtractNodeText('email', node);
          end;
        finally
          xml.Free;
          stream.Free;
        end;
      end;
    end;

  except
    on E: Exception do
      FErrorMsg := 'Request error: ' + E.Message;
  end;

  Synchronize(@UpdateGUI);
end;

procedure TQRZWorker.UpdateGUI;
begin
  if FForm <> nil then
    FForm.ApplyQueryResult(FName, FAddress, FCity, FCountry, FQSL, FEmail, FErrorMsg, FFound, FNewSessionKey);
end;

{ TfrmQRZ }

procedure TfrmQRZ.ApplyQueryResult(const AName, AAddress, ACity, ACountry, AQSL, AEmail, AErrorMsg: string;
  AFound: Boolean; const ANewSessionKey: string);
begin
  FActiveWorker := nil;
  sbRefresh.Enabled := True;
  Screen.Cursor := crDefault;

  if AErrorMsg <> '' then
  begin
    ShowMessage(AErrorMsg);
    Exit;
  end;

  if ANewSessionKey <> '' then
    sessionKey := ANewSessionKey
  else if not AFound then
    sessionKey := '';

  if AFound then
  begin
    eName.Text := AName;
    eAddress.Text := AAddress;
    eCity.Text := ACity;
    eCountry.Text := ACountry;
    eQSL.Text := AQSL;
    eEmail.Text := AEmail;
  end;
end;

procedure TfrmQRZ.DetachWorker;
begin
  if FActiveWorker <> nil then
  begin
    FActiveWorker.CancelFormBinding;
    FActiveWorker := nil;
  end;
end;

procedure TfrmQRZ.LookupCallsign(const ACallsign: string);
var
  CleanCallsign: string;
begin
  CleanCallsign := Trim(ACallsign);

  Show;
  BringToFront;

  if CleanCallsign <> '' then
  begin
    eCallsign.Text := CleanCallsign;
    sbRefresh.Click;
  end;
end;

procedure TfrmQRZ.FormShow(Sender: TObject);
begin
end;

procedure TfrmQRZ.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  DetachWorker;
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

  DetachWorker;

  sbRefresh.Enabled := False;
  Screen.Cursor := crHourGlass;

  FActiveWorker := TQRZWorker.Create(
    Self,
    eCallsign.Text,
    frmOptions.eQRZUsername.Text,
    frmOptions.eQRZPassword.Text,
    ProdName + ProdVer,
    sessionKey
  );
  FActiveWorker.Start;
end;

end.
