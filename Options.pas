unit Options;

{$IFDEF FPC}
{$MODE DELPHIUNICODE}
{$ENDIF}

interface

uses
{$IFDEF FPC}
  SysUtils,
  IniFiles;
{$ELSE}
  System.SysUtils,
  System.IniFiles,
  System.RegularExpressions;
{$ENDIF}

const
  DLL_FILENAME = 'version.dll';
  OPTIONS_FILENAME = 'drover.ini';
  PACKET_FILENAME = 'drover-packet.bin';

type
  TDroverOptions = record
    proxy: string;
  end;

  TProxyValue = record
    isSpecified: boolean;
    prot: string;
    login: string;
    password: string;
    host: string;
    port: integer;
    isHttp: boolean;
    isSocks5: boolean;
    isAuth: boolean;

    procedure ParseFromString(url: string);
    function FormatToHttpEnv: string;
    function FormatToChromeProxy: string;
  end;

function LoadOptions(filename: string): TDroverOptions;
function SaveOptions(filename: string; opt: TDroverOptions): boolean;
function GetExtraFilenames(const dir: string; forUninstall: boolean): TArray<string>;

implementation

procedure TProxyValue.ParseFromString(url: string);
{$IFDEF FPC}
var
  s, schemeStr, authStr, hostPortStr, portStr: string;
  p, colonPos, atPos, i: integer;
  validScheme: boolean;
begin
  isSpecified := false;
  prot := '';
  login := '';
  password := '';
  host := '';
  port := 0;
  isHttp := false;
  isSocks5 := false;
  isAuth := false;

  s := Trim(url);
  if s = '' then
    exit;

  p := Pos('://', s);
  if p > 1 then
  begin
    schemeStr := Copy(s, 1, p - 1);
    validScheme := true;
    for i := 1 to Length(schemeStr) do
      if not CharInSet(schemeStr[i], ['a'..'z', 'A'..'Z', '0'..'9']) then
      begin
        validScheme := false;
        break;
      end;
    if validScheme then
    begin
      prot := LowerCase(schemeStr);
      Delete(s, 1, p + 2);
    end;
  end;

  hostPortStr := s;
  atPos := LastDelimiter('@', s);
  if atPos > 0 then
  begin
    authStr := Copy(s, 1, atPos - 1);
    colonPos := LastDelimiter(':', authStr);
    if (colonPos > 1) and (colonPos < Length(authStr)) then
    begin
      login := Trim(Copy(authStr, 1, colonPos - 1));
      password := Trim(Copy(authStr, colonPos + 1, MaxInt));
      hostPortStr := Copy(s, atPos + 1, MaxInt);
    end;
  end;

  colonPos := LastDelimiter(':', hostPortStr);
  if (colonPos <= 1) or (colonPos >= Length(hostPortStr)) then
    exit;

  host := Trim(Copy(hostPortStr, 1, colonPos - 1));
  portStr := Copy(hostPortStr, colonPos + 1, MaxInt);
  if (host = '') or (portStr = '') then
    exit;

  for i := 1 to Length(portStr) do
    if not CharInSet(portStr[i], ['0'..'9']) then
      exit;

  isSpecified := true;

  if (prot = '') or (prot = 'https') then
    prot := 'http';

  port := StrToIntDef(portStr, 0);

  isHttp := (prot = 'http');
  isSocks5 := (prot = 'socks5');
  isAuth := (login <> '') and (password <> '');
end;
{$ELSE}
var
  match: TMatch;
begin
  isSpecified := false;
  prot := '';
  login := '';
  password := '';
  host := '';
  port := 0;
  isHttp := false;
  isSocks5 := false;
  isAuth := false;

  match := TRegEx.match(Trim(url), '\A(?:([a-z\d]+)://)?(?:(.+):(.+)@)?(.+):(\d+)\z', [roIgnoreCase]);
  if not match.Success then
    exit;

  isSpecified := true;

  prot := LowerCase(Trim(match.Groups[1].Value));
  if (prot = '') or (prot = 'https') then
    prot := 'http';

  login := Trim(match.Groups[2].Value);
  password := Trim(match.Groups[3].Value);

  host := Trim(match.Groups[4].Value);
  port := StrToIntDef(match.Groups[5].Value, 0);

  isHttp := (prot = 'http');
  isSocks5 := (prot = 'socks5');
  isAuth := (login <> '') and (password <> '');
end;
{$ENDIF}

function TProxyValue.FormatToHttpEnv: string;
begin
  if not isSpecified then
    exit('');

  result := 'http://';
  if isAuth then
    result := result + login + ':' + password + '@';
  result := result + host + ':' + IntToStr(port);
end;

function TProxyValue.FormatToChromeProxy: string;
begin
  if isSpecified then
    result := Format('%s://%s:%d', [prot, host, port])
  else
    result := '';
end;

function LoadOptions(filename: string): TDroverOptions;
var
  f: TIniFile;
begin
  result := Default (TDroverOptions);

  try
    f := TIniFile.Create(filename);
    try
      with f do
      begin
        result.proxy := ReadString('drover', 'proxy', '');
      end;
    finally
      f.Free;
    end;
  except
  end;
end;

function GetExtraFilenames(const dir: string; forUninstall: boolean): TArray<string>;
begin
{$IFDEF FPC}
  SetLength(result, 1);
  result[0] := PACKET_FILENAME;
{$ELSE}
  result := [PACKET_FILENAME];
{$ENDIF}
end;

function SaveOptions(filename: string; opt: TDroverOptions): boolean;
var
  f: TextFile;
begin
  try
    AssignFile(f, filename);
    try
      Rewrite(f);
      WriteLn(f, '[drover]');
      WriteLn(f, Trim('proxy = ' + opt.proxy));
    finally
      CloseFile(f);
    end;
    result := true;
  except
    result := false;
  end;
end;

end.
