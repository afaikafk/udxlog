unit ChunkStreamReader;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TChunkStreamReader = class
  private
    FStream: TStream;
    FBufferSize: SizeInt;
    FBufferPos: SizeInt;
    FBufferBytesInBuffer: SizeInt;
    FBuffer: TBytes;

  private
    function GetConsumableSize(): SizeInt;
    function IsDataAvailable(): Boolean;
    procedure RefillBuffer();

  public
    constructor Create(Stream: TStream; const BufferSize: SizeInt); overload;
    constructor Create(Stream: TStream); overload;
    function ReadUntil(const Delimiter: Byte; var OutputBuffer: TBytes): SizeInt;
  end;

implementation

uses Math;

const
  DefaultBufferSize: SizeInt = 1024;

constructor TChunkStreamReader.Create(Stream: TStream; const BufferSize: SizeInt);
begin
  FStream := Stream;
  FBufferSize := BufferSize;
  FBufferPos := 0;
  FBufferBytesInBuffer := 0;
  SetLength(FBuffer, FBufferSize);
end;

constructor TChunkStreamReader.Create(Stream: TStream);
begin
  Create(Stream, DefaultBufferSize);
end;

function TChunkStreamReader.GetConsumableSize(): SizeInt;
begin
  Result := IfThen(FBufferPos = 0, FBufferBytesInBuffer, FBufferBytesInBuffer -
    FBufferPos);
end;

function TChunkStreamReader.IsDataAvailable(): Boolean;
begin
  Result := (GetConsumableSize > 0);
end;

procedure TChunkStreamReader.RefillBuffer();
begin
  FBufferBytesInBuffer := FStream.Read(FBuffer[0], FBufferSize);
  FBufferPos := 0;
end;

function TChunkStreamReader.ReadUntil(const Delimiter: Byte;
  var OutputBuffer: TBytes): SizeInt;
var
  OutputSize, Index, BytesToConsume, BytesToCopy: SizeInt;
  DelimiterFound: Boolean;
begin
  OutputSize := 0;
  DelimiterFound := False;
  repeat
    if not (IsDataAvailable) then
      RefillBuffer;
    { Recheck whether buffer was actually filled with anything }
    BytesToConsume := GetConsumableSize;
    if BytesToConsume > 0 then
    begin
      { Copy data until the position of the found delimiter, or if not found,
        copy all data from the buffer, delimiter will be found in next refill }
      Index := IndexByte(FBuffer[FBufferPos], BytesToConsume, Delimiter);
      DelimiterFound := not (Index = -1);
      BytesToCopy := IfThen(DelimiterFound, Index + 1, BytesToConsume);
      { Append data to the end of destination buffer }
      SetLength(OutputBuffer, OutputSize + BytesToCopy);
      Move(FBuffer[FBufferPos], OutputBuffer[OutputSize], BytesToCopy);
      Inc(FBufferPos, BytesToCopy);
      Inc(OutputSize, BytesToCopy);
    end;
  until DelimiterFound or (BytesToConsume = 0);
  { Return the number of bytes consumed overall }
  Result := OutputSize;
end;

end.
