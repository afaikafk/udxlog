unit about;

{$mode objfpc}{$H+}

interface

uses
  LCLIntf, LCLType, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls;

type
  TfrmAbout = class(TForm)
    gbAbout: TGroupBox;
    mmChangeLog: TMemo;
    lblAbout: TLabel;
    lblChangeLog: TLabel;
    imgLogo: TImage;
    procedure FormShow(Sender: TObject);
    procedure imgLogoClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmAbout: TfrmAbout;

implementation

uses main;

{$R *.lfm}

procedure TfrmAbout.FormActivate(Sender: TObject);
begin
  LastFocusedForm := frmAbout;
end;

procedure TfrmAbout.FormShow(Sender: TObject);
var
  s: string;
begin
  gbAbout.Caption := ProdName + ' ' + ProdVer;
  s := 'Meant to be small.' + CrLf;
  s := s + 'Coding by kwar [ http://kwar.vndv.com ]' + CrLf;
  s := s + 'Idea by YU7ORE [ http://www.yu7ore.cq.bz ]' + CrLf;
  s := s + 'Any suggestions you have, send to one of us.' + CrLf;
  lblAbout.Caption := s;

  s := '';
  s := s + 'v1.1.3 [ 07.12.2019 ]' + CrLf;
  s := s + '-Fixed UI size on lower resolutions by removing redundant UI elements'
    + CrLf;
  s := s + '+Added feature to save last selected DX Cluster host and load it on program startup'
    + CrLf;
  s := s + CrLf;
  s := s + 'v1.1.2 [ 04.11.2019 ]' + CrLf;
  s := s + '-Fixed telnet message handling in release build (for DX Cluster)' + CrLf;
  s := s + '+Added configuration option to change the country file download URL' + CrLf;
  s := s + '+Added splitter between DX log and DX Cluster sections' + CrLf;
  s := s + CrLf;
  s := s + 'v1.1.1 [ 23.10.2019 ]' + CrLf;
  s := s + '-Fixed qrz.com lookup' + CrLf;
  s := s + '-Fixed downloader of `wl_cty.dat` file' + CrLf;
  s := s + '-Fixed DXCC lookups' + CrLf;
  s := s + '-Fixed DX Cluster telnet message parsing' + CrLf;
  s := s + '-Fixed ADIF export feature' + CrLf;
  s := s + '-Fixed window layout saving for the new comment column' + CrLf;
  s := s + '+Added option to enter qrz.com login as lookups are now performed through the web api'
    + CrLf;
  s := s + CrLf;
  s := s + 'v1.1.0 [ 21.10.2019 ]' + CrLf;
  s := s + '-Fixed a bunch of memory leaks' + CrLf;
  s := s + '-Fixed various data corruption / data loss bugs due to improper index calculations'
    + CrLf;
  s := s + '-Fixed DPI awareness of application' + CrLf;
  s := s + '-Fixed various minor UI issues' + CrLf;
  s := s + '-Fixed occasional crash when selecting list items' + CrLf;
  s := s + '+Added new comment field to allow storing arbitrary extra information'
    + CrLf;
  s := s + '+Converted project from Delphi to Lazarus' + CrLf;
  s := s + CrLf;
  s := s + 'v1.0 rc2 [ 14.08.2008 ]' + CrLf;
  s := s + 'Special thanks to 4O4A, Dragan for his great suggestions, assistance and support for this version!' + CrLf;
  s := s + CrLf;
  s := s + '-Fixed a bug which caused a big slow-down when more items were selected at once'
    + CrLf;
  s := s + '-Fixed QSL Received display message' + CrLf;
  s := s + '-Minor changes in the existing code' + CrLf;
  s := s + '+Changed get current date now also uses GMT not local date, this was a mistake'
    + CrLf;
  s := s + '+Changed: all additional options are now listed under the Tools menu' + CrLf;
  s := s + '+Changed: Mode and MHz parameters now have predefined values' + CrLf;
  s := s + '+Added AutoSave option' + CrLf;
  s := s + '+Added statistics window' + CrLf;
  s := s + '+Added option to save windows position and size, and terminal appearance'
    + CrLf;
  s := s + '+Added default 599/599 RST' + CrLf;
  s := s + '+Added some hotkeys' + CrLf;
  s := s + '+Added DX Cluster' + CrLf;
  s := s + '+Added DXCC window' + CrLf;
  s := s + '+Added Quick Input window' + CrLf;
  s := s + '+Added Select All option' + CrLf;
  s := s + '+Added support for ADIF file format' + CrLf;
  s := s + CrLf;
  s := s + 'v1.0 rc1 [ 12.07.2008 ]' + CrLf;
  s := s + '-Fixed serious bug which caused items to be written to wrong place when you modified them'
    + CrLf;
  s := s + '-Fixed file list refresh after adding a new file' + CrLf;
  s := s + '-Fixed get current time text formatting' + CrLf;
  s := s + '-Fixed save bug' + CrLf;
  s := s + '-Fixed item counter length' + CrLf;
  s := s + '-Fixed: get current time now uses UTC(GMT), not local time' + CrLf;
  s := s + '-Some GUI correction' + CrLf;
  s := s + '+Added two icons to the Add dialog' + CrLf;
  s := s + '+Added ability to print or save selected items' + CrLf;
  s := s + '+Minor code improvements and changes in aboutbox' + CrLf;
  s := s + '+Added `New` button' + CrLf;
  s := s + CrLf;
  s := s + 'v1.0 beta 2 [ 09.07.2008 ]' + CrLf;
  s := s + '-Fixed search bug' + CrLf;
  s := s + '+Added 2 missing parameters' + CrLf;
  s := s + '+Multiselection enabled which improves item processing' + CrLf;
  s := s + CrLf;
  s := s + 'v1.0 beta [ 06.07.2008 ]' + CrLf;
  s := s + 'First test release, to see what`s missing.';
  mmChangeLog.Lines.Text := s;
end;

procedure TfrmAbout.imgLogoClick(Sender: TObject);
begin
  OpenURL('http://kwar.vndv.com/'); { *Converted from ShellExecute* }
end;

end.
