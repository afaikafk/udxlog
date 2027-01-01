Meant to be small.
Coding by afaikafk [ github.com/afaikafk ]
Vision by YU7ORE [ github.com/DL7ORE ]
Any suggestions you have, send to one of us.

Changelog:

v1.3.1 [ 01.01.2027 ]
-Fix difference in how UTC timestamp was acquired, causing a time difference between manually entered entries and automatically added ones through WSJT-X
+Add explicit find DXCC control to quickly look up callsigns without needing to add an entry to the database

v1.3.0 [ 12.10.2026 ]
+Switch database engine from in-house text-based database to sqlite
+Add statistics window that compiles various common stats based on current dataset
+Add command line sqlite database migration tool
+Rewrite ADIF importer to a more robust form that also allows merge into current database
+Allow sorting in main listview and sort by date/time by default
+Restore text selection in DXTerminal window after new data is displayed
+Switch to hashmap based ID cache
+QSLSent / QSLReceived should apply to all selected entries and perform all per-object actions in a single transaction
+Further improve UI responsiveness on user actions by eliminating full DB reload where possible and not iterating the entire listview if not necessary

v1.2.6 [ 06.09.2026 ]
+Implement app-level logging system to track important events and errors

v1.2.5 [ 30.08.2026 ]
-Fix null dereference when select all menu option is clicked
-Fix ADIF export accidentally concatenating entries and corrupting the export
+Implement WSJT-X UDP listener to capture `Logged ADIF` packets and automatically add the entries to the database

v1.2.4 [ 26.08.2026 ]
-Fix treating RSTs and RSTr as Integer since it is actually free-form
+Do not display a confirmation message on each executed auto-save

v1.2.3 [ 25.08.2026 ]
-Fix attempt to free nonexistent object on db record parse failure, instead display an error message and gracefully abort opening the database
-Fix writing a trailing delimiter, causing one additional column to be detected on next db read
+Move DXCluster networking code into a background thread as well to avoid blocking the UI
+Move qrz.com lookup into background thread so it doesn't block the UI
+Get rid of dependency on OpenSSL, instead keep indylax only for the telnet component, and use mormot2 for http access that has a bundled ssl module

v1.2.2 [ 08.06.2025 ]
-Show error message if DX Cluster telnet connection attempt fails

v1.2.1 [ 03.01.2020 ]
-Fixed keyboard shortcuts on add form
-Fixed database text filter to perform case insensitive filtering
-Fixed bringing back missing submenu on selected dx cluster item (fill quick input and qrz lookup)

v1.2.0 [ 02.01.2020 ]
-Removed the mostly useless Statistics form
+Completely rewritten database engine that allows the usage of a virtual ListView, leading to much improved data loading performance
+Completely rewritten DXCC Country file parser and lookup mechanism, that lead to greatly improved lookup performance
+Added option where to store / load the country file
+Added date / time picker controls to Add form
+Added new filter mechanism on main form that allows for more convenient and more precise data filtering

v1.1.3 [ 07.12.2019 ]
-Fixed UI size on lower resolutions by removing redundant UI elements
+Added feature to save last selected DX Cluster host and load it on program startup

v1.1.2 [ 04.11.2019 ]
-Fixed telnet message handling in release build (for DX Cluster)
-Added configuration option to change the country file download URL
+Added splitter between DX log and DX Cluster sections

v1.1.1 [ 23.10.2019 ]
-Fixed qrz.com lookup
-Fixed downloader of `wl_cty.dat` file
-Fixed DXCC lookups
-Fixed DX Cluster telnet message parsing
-Fixed ADIF export feature
-Fixed window layout saving for the new comment column
+Added option to enter qrz.com login as lookups are now performed through the web api

v1.1.0 [ 21.10.2019 ]
-Fixed a bunch of memory leaks
-Fixed various data corruption / data loss bugs due to improper index calculations
-Fixed DPI awareness of application
-Fixed various minor UI issues
-Fixed occasional crash when selecting list items
+Added new comment field to allow storing arbitrary extra information
+Converted project from Delphi to Lazarus  

v1.0 rc2 [ 14.08.2008 ]
Special thanks to 4O4A, Dragan for his great suggestions, assistance and support for this version!

-Fixed a bug which caused a big slow-down when more items were selected at once
-Fixed QSL Received display message
-Minor changes in the existing code
+Changed get current date now also uses GMT not local date, this was a mistake
+Changed: all additional options are now listed under the Tools menu
+Changed: Mode and MHz parameters now have predefined values
+Added AutoSave option
+Added statistics window
+Added option to save windows position and size, and terminal appearance
+Added default 599/599 RST
+Added some hotkeys
+Added DX Cluster
+Added DXCC window
+Added Quick Input window
+Added Select All option
+Added support for ADIF file format

v1.0 rc1 [ 12.07.2008 ]
-Fixed serious bug which caused items to be written to wrong place when you modified them
-Fixed file list refresh after adding a new file
-Fixed get current time text formatting
-Fixed save bug
-Fixed item counter length
-Fixed: get current time now uses UTC(GMT), not local time
-Some GUI correction
+Added two icons to the Add dialog
+Added ability to print or save selected items
+Minor code improvements and changes in aboutbox
+Added `New` button

v1.0 beta 2 [ 09.07.2008 ]
-Fixed search bug
+Added 2 missing parameters
+Multiselection enabled which improves item processing

v1.0 beta [ 06.07.2008 ]
First test release, to see what`s missing.

License:

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program.  If not, see <http://www.gnu.org/licenses/>.