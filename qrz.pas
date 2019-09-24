unit qrz;

{$MODE Delphi}

interface

uses
  LCLIntf, LCLType, LMessages, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, StdCtrls, Buttons, IdHTTP;

type

  { TfrmQRZ }

  TfrmQRZ = class(TForm)
    IdHTTPClient: TIdHTTP;
    lblName: TLabel;
    eName: TEdit;
    eAddress: TEdit;
    eCity: TEdit;
    eCountry: TEdit;
    eQSL: TEdit;
    imgMail: TImage;
    lblAddress: TLabel;
    lblCity: TLabel;
    lblCountry: TLabel;
    lblQSL: TLabel;
    pControls: TPanel;
    sbRefresh: TSpeedButton;
    sbClose: TSpeedButton;
    pData: TPanel;
    eLookups: TEdit;
    lblLookups: TLabel;
    mmTemp: TMemo;
    eCallsign: TEdit;
    lblCallsign: TLabel;
    function DownloadFile(const sURL,sLocalFileName:string): Boolean;
    procedure GrabContents(Callsign:string);
    procedure sbCloseClick(Sender: TObject);
    procedure sbRefreshClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormActivate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmQRZ: TfrmQRZ;

implementation

uses main;

{$R *.lfm}

function TfrmQRZ.DownloadFile(const sURL,sLocalFileName:string): Boolean;
var
  stream:TStream;
begin
  Result:=False;
  stream:=TFileStream.Create(sLocalFileName, fmCreate);
  try
    IdHttpClient.Get(sURL, stream);
  finally
    stream.Free;
  end;
end;

function DelSpaces(src:string):string;
var i:integer;
begin
  i:=1;
  while (src[i]=Chr(32)) or (src[i]=Chr(9)) do inc(i);
  Result:=Copy(src,i,(Length(src)-i)+1);
end;

procedure TfrmQRZ.FormActivate(Sender: TObject);
begin
  LastFocusedForm:=frmQRZ;
end;

procedure TfrmQRZ.FormShow(Sender: TObject);
begin
  eCallsign.Text:=frmMain.eCallsign.Text;
  sbRefresh.Click;
end;

procedure TfrmQRZ.GrabContents(Callsign:string);
const
  TmpFileName='temp_adp.newandhot';
  GetImgTmp='get_img.tmp';
  ImgTmp='temp_img.jpg';
var
  rawHTM, buffer, res: string;
  NewAndHotHTMFile : TextFile;
  Start,i:integer;

  ADPNEWHOTURL,GETIMGURL,IMGURL:string;
begin
  mmTemp.Clear;
  ADPNEWHOTURL:='http://www.qrz.com/callsign/'+Callsign;
  GETIMGURL:='http://www.qrz.com/p/email.pl?callsign='+Callsign+';from=callsign';
  IMGURL:='http://www.qrz.com/sm_gifs/'+UpperCase(Callsign)+'_email.jpg';
  if NOT DownloadFile(ADPNEWHOTURL,TmpFileName) then begin
    ShowMessage('Error in HTML file download');
    Exit;
  end;
  AssignFile(NewAndHotHTMFile, TmpFileName);
  try
    Reset(NewAndHotHTMFile);
    while not EOF(NewAndHotHTMFile) do begin
      ReadLn(NewAndHotHTMFile, buffer);
      rawHTM := Concat(rawHTM, buffer);
    end;

    //userdata
    Start:=Pos('paraln',rawHTM)+9;
    if Start>1000 then begin
      for i:=1 to 4 do begin
        res:='';
        while rawHTM[Start]<>'<' do begin
          if Ord(rawHTM[Start])>=32 then res:=res+rawHTM[Start];
          Inc(Start);
        end;
        Inc(Start,7);
        mmTemp.Lines.Add(DelSpaces(res));
      end;
      Start:=Pos('class="green"',rawHTM)+14;
      if Start>1000 then begin
        res:='';
        while rawHTM[Start]<>'<' do begin
          res:=res+rawHTM[Start];
          Inc(Start);
        end;
        Delete(res,6,5);
        mmTemp.Lines.Add(res);
      end;
      Start:=Pos('Lookups:',rawHTM)+9;
      res:='';
      while rawHTM[Start]<>'<' do begin
        res:=res+rawHTM[Start];
        Inc(Start);
      end;
      eLookups.Text:=res;
      eName.Text:=mmTemp.Lines.Strings[0];
      eAddress.Text:=mmTemp.Lines.Strings[1];
      eCity.Text:=mmTemp.Lines.Strings[2];
      eCountry.Text:=mmTemp.Lines.Strings[3];
      eQSL.Text:=mmTemp.Lines.Strings[4];
      //end of userdata
      //image
      if not(DownloadFile(GETIMGURL,ImgTmp)) then begin
        ShowMessage('Error in Image file download');
        Exit;
      end else begin
        try
          DeleteFile(GetImgTmp)
        except
        end;
        if not(DownloadFile(IMGURL,ImgTmp)) then begin
          ShowMessage('Error in Image file download');
          Exit;
        end;
        imgMail.Picture.LoadFromFile(ImgTmp);
        try
          DeleteFile(ImgTmp)
        except
        end;
      end;
    end else ShowMessage('Not found on qrz.com');
  finally
    CloseFile(NewAndHotHTMFile);
  end;
  try
    DeleteFile(TmpFileName)
  except
  end;
end;

procedure TfrmQRZ.sbCloseClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmQRZ.sbRefreshClick(Sender: TObject);
begin
  GrabContents(eCallsign.Text);
end;

end.
