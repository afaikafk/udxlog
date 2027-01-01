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

procedure TfrmAbout.FormShow(Sender: TObject);
var
  s: string;
begin
  gbAbout.Caption := ProdName + ' ' + ProdVer;
  s := 'Meant to be small.' + LineEnding;
  s := s + 'Coding by afaikafk [ github.com/afaikafk ]' + LineEnding;
  s := s + 'Vision by YU7ORE [ github.com/DL7ORE ]' + LineEnding;
  s := s + 'Any suggestions you have, send to one of us.' + LineEnding;
  lblAbout.Caption := s;

  s := '';
  s := s + 'v1.3.1 [ 01.01.2027 ]' + LineEnding;
  s := s + '-Fix difference in how UTC timestamp was acquired, causing a time difference between manually entered entries and automatically added ones through WSJT-X' + LineEnding;
  s := s + '+Add explicit find DXCC control to quickly look up callsigns without needing to add an entry to the database' + LineEnding;
  s := s + LineEnding;
  s := s + 'v1.3.0 [ 12.10.2026 ]' + LineEnding;
  s := s + '+Switch database engine from in-house text-based database to sqlite' + LineEnding;
  s := s + '+Add statistics window that compiles various common stats based on current dataset' + LineEnding;
  s := s + '+Add command line sqlite database migration tool' + LineEnding;
  s := s + '+Rewrite ADIF importer to a more robust form that also allows merge into current database' + LineEnding;
  s := s + '+Allow sorting in main listview and sort by date/time by default' + LineEnding;
  s := s + '+Restore text selection in DXTerminal window after new data is displayed' + LineEnding;
  s := s + '+Switch to hashmap based ID cache' + LineEnding;
  s := s + '+QSLSent / QSLReceived should apply to all selected entries and perform all per-object actions in a single transaction' + LineEnding;
  s := s + '+Further improve UI responsiveness on user actions by eliminating full DB reload where possible and not iterating the entire listview if not necessary' + LineEnding;
  s := s + LineEnding;
  s := s + 'v1.2.6 [ 06.09.2026 ]' + LineEnding;
  s := s + '+Implement app-level logging system to track important events and errors' + LineEnding;
  s := s + LineEnding;
  s := s + 'v1.2.5 [ 30.08.2026 ]' + LineEnding;
  s := s + '-Fix null dereference when select all menu option is clicked' + LineEnding;
  s := s + '-Fix ADIF export accidentally concatenating entries and corrupting the export' + LineEnding;
  s := s + '+Implement WSJT-X UDP listener to capture `Logged ADIF` packets and automatically add the entries to the database' + LineEnding;
  s := s + LineEnding;
  s := s + 'v1.2.4 [ 26.08.2026 ]' + LineEnding;
  s := s + '-Fix treating RSTs and RSTr as Integer since it is actually free-form' + LineEnding;
  s := s + '+Do not display a confirmation message on each executed auto-save' + LineEnding;
  s := s + LineEnding;
  s := s + 'v1.2.3 [ 25.08.2026 ]' + LineEnding;
  s := s + '-Fix attempt to free nonexistent object on db record parse failure, instead display an error message and gracefully abort opening the database' + LineEnding;
  s := s + '-Fix writing a trailing delimiter, causing one additional column to be detected on next db read' + LineEnding;
  s := s + '+Move DXCluster networking code into a background thread as well to avoid blocking the UI' + LineEnding;
  s := s + '+Move qrz.com lookup into background thread so it doesn''t block the UI' + LineEnding;
  s := s + '+Get rid of dependency on OpenSSL, instead keep indylax only for the telnet component, and use mormot2 for http access that has a bundled ssl module' + LineEnding;
  s := s + LineEnding;
  s := s + 'v1.2.2 [ 08.06.2025 ]' + LineEnding;
  s := s + '-Show error message if DX Cluster telnet connection attempt fails' + LineEnding;
  s := s + LineEnding;
  s := s + 'v1.2.1 [ 03.01.2020 ]' + LineEnding;
  s := s + '-Fixed keyboard shortcuts on add form' + LineEnding;
  s := s + '-Fixed database text filter to perform case insensitive filtering' + LineEnding;
  s := s + '-Fixed bringing back missing submenu on selected dx cluster item (fill quick input and qrz lookup)' + LineEnding;
  s := s + LineEnding;
  s := s + 'v1.2.0 [ 02.01.2020 ]' + LineEnding;
  s := s + '-Removed the mostly useless Statistics form' + LineEnding;
  s := s + '+Completely rewritten database engine that allows the usage of a virtual ListView, leading to much improved data loading performance' + LineEnding;
  s := s + '+Completely rewritten DXCC Country file parser and lookup mechanism, that lead to greatly improved lookup performance' + LineEnding;
  s := s + '+Added option where to store / load the country file' + LineEnding;
  s := s + '+Added date / time picker controls to Add form' + LineEnding;
  s := s + '+Added new filter mechanism on main form that allows for more convenient and more precise data filtering' + LineEnding;
  s := s + LineEnding;
  s := s + 'v1.1.3 [ 07.12.2019 ]' + LineEnding;
  s := s + '-Fixed UI size on lower resolutions by removing redundant UI elements' +
    LineEnding;
  s := s + '+Added feature to save last selected DX Cluster host and load it on program startup'
    + LineEnding;
  s := s + LineEnding;
  s := s + 'v1.1.2 [ 04.11.2019 ]' + LineEnding;
  s := s + '-Fixed telnet message handling in release build (for DX Cluster)' +
    LineEnding;
  s := s + '+Added configuration option to change the country file download URL' +
    LineEnding;
  s := s + '+Added splitter between DX log and DX Cluster sections' + LineEnding;
  s := s + LineEnding;
  s := s + 'v1.1.1 [ 23.10.2019 ]' + LineEnding;
  s := s + '-Fixed qrz.com lookup' + LineEnding;
  s := s + '-Fixed downloader of `wl_cty.dat` file' + LineEnding;
  s := s + '-Fixed DXCC lookups' + LineEnding;
  s := s + '-Fixed DX Cluster telnet message parsing' + LineEnding;
  s := s + '-Fixed ADIF export feature' + LineEnding;
  s := s + '-Fixed window layout saving for the new comment column' + LineEnding;
  s := s + '+Added option to enter qrz.com login as lookups are now performed through the web api'
    + LineEnding;
  s := s + LineEnding;
  s := s + 'v1.1.0 [ 21.10.2019 ]' + LineEnding;
  s := s + '-Fixed a bunch of memory leaks' + LineEnding;
  s := s + '-Fixed various data corruption / data loss bugs due to improper index calculations'
    + LineEnding;
  s := s + '-Fixed DPI awareness of application' + LineEnding;
  s := s + '-Fixed various minor UI issues' + LineEnding;
  s := s + '-Fixed occasional crash when selecting list items' + LineEnding;
  s := s + '+Added new comment field to allow storing arbitrary extra information' +
    LineEnding;
  s := s + '+Converted project from Delphi to Lazarus' + LineEnding;
  s := s + LineEnding;
  s := s + 'v1.0 rc2 [ 14.08.2008 ]' + LineEnding;
  s := s + 'Special thanks to 4O4A, Dragan for his great suggestions, assistance and support for this version!' + LineEnding;
  s := s + LineEnding;
  s := s + '-Fixed a bug which caused a big slow-down when more items were selected at once'
    + LineEnding;
  s := s + '-Fixed QSL Received display message' + LineEnding;
  s := s + '-Minor changes in the existing code' + LineEnding;
  s := s + '+Changed get current date now also uses GMT not local date, this was a mistake'
    + LineEnding;
  s := s + '+Changed: all additional options are now listed under the Tools menu' +
    LineEnding;
  s := s + '+Changed: Mode and MHz parameters now have predefined values' + LineEnding;
  s := s + '+Added AutoSave option' + LineEnding;
  s := s + '+Added statistics window' + LineEnding;
  s := s + '+Added option to save windows position and size, and terminal appearance'
    + LineEnding;
  s := s + '+Added default 599/599 RST' + LineEnding;
  s := s + '+Added some hotkeys' + LineEnding;
  s := s + '+Added DX Cluster' + LineEnding;
  s := s + '+Added DXCC window' + LineEnding;
  s := s + '+Added Quick Input window' + LineEnding;
  s := s + '+Added Select All option' + LineEnding;
  s := s + '+Added support for ADIF file format' + LineEnding;
  s := s + LineEnding;
  s := s + 'v1.0 rc1 [ 12.07.2008 ]' + LineEnding;
  s := s + '-Fixed serious bug which caused items to be written to wrong place when you modified them'
    + LineEnding;
  s := s + '-Fixed file list refresh after adding a new file' + LineEnding;
  s := s + '-Fixed get current time text formatting' + LineEnding;
  s := s + '-Fixed save bug' + LineEnding;
  s := s + '-Fixed item counter length' + LineEnding;
  s := s + '-Fixed: get current time now uses UTC(GMT), not local time' + LineEnding;
  s := s + '-Some GUI correction' + LineEnding;
  s := s + '+Added two icons to the Add dialog' + LineEnding;
  s := s + '+Added ability to print or save selected items' + LineEnding;
  s := s + '+Minor code improvements and changes in aboutbox' + LineEnding;
  s := s + '+Added `New` button' + LineEnding;
  s := s + LineEnding;
  s := s + 'v1.0 beta 2 [ 09.07.2008 ]' + LineEnding;
  s := s + '-Fixed search bug' + LineEnding;
  s := s + '+Added 2 missing parameters' + LineEnding;
  s := s + '+Multiselection enabled which improves item processing' + LineEnding;
  s := s + LineEnding;
  s := s + 'v1.0 beta [ 06.07.2008 ]' + LineEnding;
  s := s + 'First test release, to see what`s missing.';
  mmChangeLog.Lines.Text := s;
end;

procedure TfrmAbout.imgLogoClick(Sender: TObject);
begin
  OpenURL('https://github.com/afaikafk/udxlog/'); { *Converted from ShellExecute* }
end;

end.
