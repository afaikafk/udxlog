unit Trie;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  EInvalidKeyException = class(Exception);
  ENoMatchException = class(Exception);

  generic TTrie<T> = class
  public
    type
    TTrieArray = array of TTrie;

  private
    FSubTries: TTrieArray;
    FValue: T;
    FInitialValue: T;

  private
    function FindSubTrieIndex(const Key: string): Byte;
    function FindValue(const Key: string; const FallbackValue: T): T;
    procedure InsertSubTrie(const Key: string; const Value: T);
    procedure InsertValue(const Value: T);

  public
    constructor Create(const Initial: T);
    destructor Destroy; override;

    procedure Add(const Key: string; const Value: T);
    function FindExact(const Key: string): T;
    function FindPartial(const Key: string): T;
  end;

implementation

constructor TTrie.Create(const Initial: T);
const
  CharRangeSize: SizeInt = 94;
begin
  FValue := Initial;
  FInitialValue := Initial;
  SetLength(FSubTries, CharRangeSize);
end;

destructor TTrie.Destroy;
var
  Index: SizeInt;
begin
  for Index := Low(FSubTries) to High(FSubTries) do
    FreeAndNil(FSubTries[Index]);
end;

function TTrie.FindSubTrieIndex(const Key: string): Byte;
const
  MinAllowedChar: Byte = 33;
  MaxAllowedChar: Byte = 127;
var
  FirstChar: Byte;
  ErrorMessage: string;
begin
  { Only ASCII codes in the range of 33..127 (inclusive) are allowed to be used
    as characters in keys }
  FirstChar := Ord(Key[1]);
  if (FirstChar < MinAllowedChar) or (FirstChar > MaxAllowedChar) then
  begin
    ErrorMessage := format('Invalid character in key: $%d', [FirstChar]);
    raise EInvalidKeyException.Create(ErrorMessage);
  end;
  { Compute array index based on the ASCII code of the character }
  Result := FirstChar - MinAllowedChar;
end;

procedure TTrie.InsertSubTrie(const Key: string; const Value: T);
var
  Index: Byte;
begin
  Index := FindSubTrieIndex(Key);
  { If no sub-trie exists already, create it }
  if FSubTries[Index] = nil then
  begin
    FSubTries[Index] := TTrie.Create(FInitialValue);
  end;
  FSubTries[Index].Add(Key.Substring(1, Length(Key) - 1), Value);
end;

procedure TTrie.InsertValue(const Value: T);
begin
  FValue := Value;
end;

procedure TTrie.Add(const Key: string; const Value: T);
begin
  if Key.IsEmpty then
    InsertValue(Value)
  else
    InsertSubTrie(Key, Value);
end;

function TTrie.FindValue(const Key: string; const FallbackValue: T): T;
var
  Index: Byte;
  ResultOrNextValue: T;
begin
  { If the current level has an explicitly stored value, use it, otherwise use
    the value from the last preceding level that had one stored explicitly }
  if FValue <> FInitialValue then
    ResultOrNextValue := FValue
  else
    ResultOrNextValue := FallbackValue;
  { If the end of key is reached, return whatever result is obtained so far }
  if Key.IsEmpty then
    Exit(ResultOrNextValue);
  { Search on the next level if a sub-trie exists for the current character }
  Index := FindSubTrieIndex(Key);
  if FSubTries[Index] <> nil then
    Result := FSubTries[Index].FindValue(Key.Substring(1, Length(Key) - 1),
      ResultOrNextValue)
  else
    Result := ResultOrNextValue;
end;

function TTrie.FindExact(const Key: string): T;
var
  Index: Byte;
begin
  if Key.IsEmpty then
    Exit(FValue);
  { Otherwise search on the next level }
  Index := FindSubTrieIndex(Key);
  if FSubTries[Index] <> nil then
    Result := FSubTries[Index].FindExact(Key.Substring(1, Length(Key) - 1))
  else
    raise ENoMatchException.Create('No match found for the given key.');
end;

function TTrie.FindPartial(const Key: string): T;
begin
  Result := FindValue(Key, FValue);
end;

end.
