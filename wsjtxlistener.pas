unit WSJTXListener;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  {$IFDEF WINDOWS}
  Winsock2,
  {$ENDIF}
  Sockets, SysLog, LoggedThread;

type
  // TBytes allows safe heap-allocated storage of the packet payload for main-thread parsing
  TWSJTXPacketEvent = procedure(Sender: TObject; MsgType: Cardinal; const ClientID: String; const PacketData: TBytes) of object;

  TWSJTXListenerThread = class(TLoggedThread)
  private
    FIP: string;
    FPort: Integer;
    FSocket: LongInt;
    FOnPacket: TWSJTXPacketEvent;

    // Sync storage fields
    FSyncMsgType: Cardinal;
    FSyncClientID: String;
    FSyncData: TBytes;

    { logging handled by TLoggedThread }

    procedure InvokeOnPacketCallback;
    procedure OnPacketReceived(MsgType: Cardinal; const ClientID: String; Data: PByte; DataLen: Integer);
  protected
    procedure Execute; override;
  public
    constructor Create(AIP: string; APort: Integer);
    destructor Destroy; override;
    procedure Stop;
    property OnPacket: TWSJTXPacketEvent read FOnPacket write FOnPacket;
  end;

implementation

constructor TWSJTXListenerThread.Create(AIP: string; APort: Integer);
begin
  FIP := AIP;
  FPort := APort;
  FSocket := -1;
  inherited Create(False);
end;

destructor TWSJTXListenerThread.Destroy;
begin
  if FSocket <> -1 then
    CloseSocket(FSocket);
  inherited Destroy;
end;

function ReadBE32(P: PByte): Cardinal;
begin
  Result := (Cardinal(P[0]) shl 24) or
            (Cardinal(P[1]) shl 16) or
            (Cardinal(P[2]) shl 8)  or
            Cardinal(P[3]);
end;

procedure TWSJTXListenerThread.Stop;
begin
  Terminate;
  if FSocket <> -1 then
  begin
    CloseSocket(FSocket);
    FSocket := -1;
  end;
end;

procedure TWSJTXListenerThread.InvokeOnPacketCallback;
begin
  if Assigned(FOnPacket) then
    FOnPacket(Self, FSyncMsgType, FSyncClientID, FSyncData);
end;

// EmitLog removed; use LogFromThread directly

procedure TWSJTXListenerThread.OnPacketReceived(MsgType: Cardinal; const ClientID: String; Data: PByte; DataLen: Integer);
begin
  FSyncMsgType := MsgType;
  FSyncClientID := ClientID;

  // Safely copy the raw buffer into dynamic TBytes for cross-thread handoff
  SetLength(FSyncData, DataLen);
  if DataLen > 0 then
    Move(Data^, FSyncData[0], DataLen);

  Synchronize(@InvokeOnPacketCallback);
end;


procedure TWSJTXListenerThread.Execute;
var
  Addr: TInetSockAddr;
  ClientAddr: TInetSockAddr;
  ClientSockLen: tsocklen;
  Buffer: array[0..65535] of Byte;
  BytesRead: Integer;
  Magic, Schema, MsgType: Cardinal;
  StrLen: Cardinal;
  ClientID: String;
  I: Integer;
  ErrorCode: Integer;
begin
  try
    while not Terminated do
    begin
      FSocket := fpSocket(AF_INET, SOCK_DGRAM, IPPROTO_UDP);
      if FSocket < 0 then
      begin
        LogFromThread(lsError, Format('WSJTX listener socket create failed (err=%d)', [SocketError]));
        Sleep(1000);
        Continue;
      end;

    FillChar(Addr, SizeOf(Addr), 0);
    Addr.sin_family := AF_INET;
    Addr.sin_port := htons(FPort);
    if (FIP = '') then
      Addr.sin_addr.s_addr := htonl(INADDR_ANY)
    else
    begin
      {$IFDEF WINDOWS}
      Addr.sin_addr.s_addr := inet_addr(PChar(FIP));
      {$ELSE}
      Addr.sin_addr := StrToHostAddr(FIP);
      {$ENDIF}
    end;

    if fpBind(FSocket, @Addr, SizeOf(Addr)) < 0 then
    begin
      ErrorCode := SocketError;
      LogFromThread(lsError, Format('WSJTX listener bind failed (err=%d)', [ErrorCode]));
      CloseSocket(FSocket);
      FSocket := -1;
      Sleep(2000); // Back off before trying to rebind
      Continue;
    end;

    while not Terminated do
    begin
      ClientSockLen := SizeOf(ClientAddr);
      BytesRead := fpRecvFrom(FSocket, @Buffer[0], SizeOf(Buffer), 0, @ClientAddr, @ClientSockLen);

      if BytesRead < 0 then
      begin
        {$IFDEF WINDOWS}
        // Ignore WSAECONNRESET (10054) triggered when WSJT-X restarts or closes
        if SocketError = 10054 then
          Continue;
        {$ENDIF}

        // Break out of inner loop on other read errors to recreate socket
        LogFromThread(lsWarning, Format('WSJTX listener read error (err=%d)', [SocketError]));
        Break;
      end;

      if BytesRead >= 12 then
      begin
        Magic := ReadBE32(@Buffer[0]);
          if Magic = $ADBCCBDA then
        begin
          Schema := ReadBE32(@Buffer[4]);
          MsgType := ReadBE32(@Buffer[8]);

          ClientID := '';
          if BytesRead >= 16 then
          begin
            StrLen := ReadBE32(@Buffer[12]);
            if (StrLen > 0) and (16 + Integer(StrLen) <= BytesRead) then
            begin
              SetLength(ClientID, StrLen);
              for I := 1 to StrLen do
                ClientID[I] := Char(Buffer[12 + 4 + I - 1]);
            end else
            begin
              // Unexpected packet magic
              LogFromThread(lsWarning, Format('WSJTX listener received unexpected packet magic: 0x%x', [Magic]));
            end;
          end;

          OnPacketReceived(MsgType, ClientID, @Buffer[0], BytesRead);
        end;
      end;
    end;

    if FSocket <> -1 then
    begin
      CloseSocket(FSocket);
      FSocket := -1;
    end;

      if not Terminated then
        Sleep(1000);
    end;
  except
    on E: Exception do
    begin
      LogFromThread(lsError, Format('WSJTX listener thread exception: %s: %s', [E.ClassName, E.Message]));
    end;
  end;
end;

end.
