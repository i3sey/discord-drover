library drover;

{$IFDEF FPC}
{$MODE DELPHIUNICODE}
{$ASMMODE INTEL}
{$ENDIF}

uses
{$IFDEF FPC}
  SysUtils,
  Windows,
  DDetours,
  WinSock2,
  IniFiles,
  Base64,
  SocketManager,
  Options,
  Classes,
  DiscordFolders;
{$ELSE}
  System.SysUtils,
  Winapi.Windows,
  DDetours,
  PsAPI,
  TlHelp32,
  WinSock,
  WinSock2,
  System.IniFiles,
  System.RegularExpressions,
  System.NetEncoding,
  SocketManager,
  Options,
  System.IOUtils,
  Classes,
  DiscordFolders;
{$ENDIF}

var
  RealGetFileVersionInfoA: pointer;
  RealGetFileVersionInfoByHandle: pointer;
  RealGetFileVersionInfoExA: pointer;
  RealGetFileVersionInfoExW: pointer;
  RealGetFileVersionInfoSizeA: pointer;
  RealGetFileVersionInfoSizeExA: pointer;
  RealGetFileVersionInfoSizeExW: pointer;
  RealGetFileVersionInfoSizeW: pointer;
  RealGetFileVersionInfoW: pointer;
  RealVerFindFileA: pointer;
  RealVerFindFileW: pointer;
  RealVerInstallFileA: pointer;
  RealVerInstallFileW: pointer;
  RealVerLanguageNameA: pointer;
  RealVerLanguageNameW: pointer;
  RealVerQueryValueA: pointer;
  RealVerQueryValueW: pointer;

  RealGetEnvironmentVariableW: function(lpName: LPCWSTR; lpBuffer: LPWSTR; nSize: DWORD): DWORD; stdcall;
  RealCreateProcessW: function(lpApplicationName: LPCWSTR; lpCommandLine: LPWSTR;
    lpProcessAttributes, lpThreadAttributes: PSecurityAttributes; bInheritHandles: bool; dwCreationFlags: DWORD;
    lpEnvironment: pointer; lpCurrentDirectory: LPCWSTR; const lpStartupInfo: TStartupInfoW;
    var lpProcessInformation: TProcessInformation): bool; stdcall;
  RealGetCommandLineW: function: LPWSTR; stdcall;

  RealSocket: function(af, type_, protocol: integer): TSocket; stdcall;
  RealWSASocket: function(af, type_, protocol: integer; lpProtocolInfo: {$IFDEF FPC}LPWSAPROTOCOL_INFOW{$ELSE}LPWSAPROTOCOL_INFO{$ENDIF}; g: GROUP; dwFlags: DWORD)
    : TSocket; stdcall;
  RealWSASend: function(s: TSocket; lpBuffers: LPWSABUF; dwBufferCount: DWORD; lpNumberOfBytesSent: PDWORD;
    dwFlags: DWORD; lpOverlapped: LPWSAOVERLAPPED; lpCompletionRoutine: LPWSAOVERLAPPED_COMPLETION_ROUTINE)
    : integer; stdcall;
  RealWSASendTo: function(s: TSocket; lpBuffers: LPWSABUF; dwBufferCount: DWORD; lpNumberOfBytesSent: LPDWORD;
    dwFlags: DWORD; const lpTo: TSockAddr; iTolen: integer; lpOverlapped: LPWSAOVERLAPPED;
    lpCompletionRoutine: LPWSAOVERLAPPED_COMPLETION_ROUTINE): integer; stdcall;
  RealSend: function(s: TSocket; const buf; len, flags: integer): integer; stdcall;
  RealRecv: function(s: TSocket; var buf; len, flags: integer): integer; stdcall;

  currentProcessDir: string;
  sockManager: TSocketManager;
  droverOptions: TDroverOptions;
  proxyValue: TProxyValue;
  commandLineCache: string;

procedure MyGetFileVersionInfoA; {$IFDEF FPC}assembler; nostackframe;{$ENDIF}
asm
{$IFDEF FPC}
  {$IFDEF CPUX86_64}
  JMP QWORD PTR [RIP + RealGetFileVersionInfoA]
  {$ELSE}
  JMP DWORD PTR [RealGetFileVersionInfoA]
  {$ENDIF}
{$ELSE}
  JMP [RealGetFileVersionInfoA]
{$ENDIF}
end;

procedure MyGetFileVersionInfoByHandle; {$IFDEF FPC}assembler; nostackframe;{$ENDIF}
asm
{$IFDEF FPC}
  {$IFDEF CPUX86_64}
  JMP QWORD PTR [RIP + RealGetFileVersionInfoByHandle]
  {$ELSE}
  JMP DWORD PTR [RealGetFileVersionInfoByHandle]
  {$ENDIF}
{$ELSE}
  JMP [RealGetFileVersionInfoByHandle]
{$ENDIF}
end;

procedure MyGetFileVersionInfoExA; {$IFDEF FPC}assembler; nostackframe;{$ENDIF}
asm
{$IFDEF FPC}
  {$IFDEF CPUX86_64}
  JMP QWORD PTR [RIP + RealGetFileVersionInfoExA]
  {$ELSE}
  JMP DWORD PTR [RealGetFileVersionInfoExA]
  {$ENDIF}
{$ELSE}
  JMP [RealGetFileVersionInfoExA]
{$ENDIF}
end;

procedure MyGetFileVersionInfoExW; {$IFDEF FPC}assembler; nostackframe;{$ENDIF}
asm
{$IFDEF FPC}
  {$IFDEF CPUX86_64}
  JMP QWORD PTR [RIP + RealGetFileVersionInfoExW]
  {$ELSE}
  JMP DWORD PTR [RealGetFileVersionInfoExW]
  {$ENDIF}
{$ELSE}
  JMP [RealGetFileVersionInfoExW]
{$ENDIF}
end;

procedure MyGetFileVersionInfoSizeA; {$IFDEF FPC}assembler; nostackframe;{$ENDIF}
asm
{$IFDEF FPC}
  {$IFDEF CPUX86_64}
  JMP QWORD PTR [RIP + RealGetFileVersionInfoSizeA]
  {$ELSE}
  JMP DWORD PTR [RealGetFileVersionInfoSizeA]
  {$ENDIF}
{$ELSE}
  JMP [RealGetFileVersionInfoSizeA]
{$ENDIF}
end;

procedure MyGetFileVersionInfoSizeExA; {$IFDEF FPC}assembler; nostackframe;{$ENDIF}
asm
{$IFDEF FPC}
  {$IFDEF CPUX86_64}
  JMP QWORD PTR [RIP + RealGetFileVersionInfoSizeExA]
  {$ELSE}
  JMP DWORD PTR [RealGetFileVersionInfoSizeExA]
  {$ENDIF}
{$ELSE}
  JMP [RealGetFileVersionInfoSizeExA]
{$ENDIF}
end;

procedure MyGetFileVersionInfoSizeExW; {$IFDEF FPC}assembler; nostackframe;{$ENDIF}
asm
{$IFDEF FPC}
  {$IFDEF CPUX86_64}
  JMP QWORD PTR [RIP + RealGetFileVersionInfoSizeExW]
  {$ELSE}
  JMP DWORD PTR [RealGetFileVersionInfoSizeExW]
  {$ENDIF}
{$ELSE}
  JMP [RealGetFileVersionInfoSizeExW]
{$ENDIF}
end;

procedure MyGetFileVersionInfoSizeW; {$IFDEF FPC}assembler; nostackframe;{$ENDIF}
asm
{$IFDEF FPC}
  {$IFDEF CPUX86_64}
  JMP QWORD PTR [RIP + RealGetFileVersionInfoSizeW]
  {$ELSE}
  JMP DWORD PTR [RealGetFileVersionInfoSizeW]
  {$ENDIF}
{$ELSE}
  JMP [RealGetFileVersionInfoSizeW]
{$ENDIF}
end;

procedure MyGetFileVersionInfoW; {$IFDEF FPC}assembler; nostackframe;{$ENDIF}
asm
{$IFDEF FPC}
  {$IFDEF CPUX86_64}
  JMP QWORD PTR [RIP + RealGetFileVersionInfoW]
  {$ELSE}
  JMP DWORD PTR [RealGetFileVersionInfoW]
  {$ENDIF}
{$ELSE}
  JMP [RealGetFileVersionInfoW]
{$ENDIF}
end;

procedure MyVerFindFileA; {$IFDEF FPC}assembler; nostackframe;{$ENDIF}
asm
{$IFDEF FPC}
  {$IFDEF CPUX86_64}
  JMP QWORD PTR [RIP + RealVerFindFileA]
  {$ELSE}
  JMP DWORD PTR [RealVerFindFileA]
  {$ENDIF}
{$ELSE}
  JMP [RealVerFindFileA]
{$ENDIF}
end;

procedure MyVerFindFileW; {$IFDEF FPC}assembler; nostackframe;{$ENDIF}
asm
{$IFDEF FPC}
  {$IFDEF CPUX86_64}
  JMP QWORD PTR [RIP + RealVerFindFileW]
  {$ELSE}
  JMP DWORD PTR [RealVerFindFileW]
  {$ENDIF}
{$ELSE}
  JMP [RealVerFindFileW]
{$ENDIF}
end;

procedure MyVerInstallFileA; {$IFDEF FPC}assembler; nostackframe;{$ENDIF}
asm
{$IFDEF FPC}
  {$IFDEF CPUX86_64}
  JMP QWORD PTR [RIP + RealVerInstallFileA]
  {$ELSE}
  JMP DWORD PTR [RealVerInstallFileA]
  {$ENDIF}
{$ELSE}
  JMP [RealVerInstallFileA]
{$ENDIF}
end;

procedure MyVerInstallFileW; {$IFDEF FPC}assembler; nostackframe;{$ENDIF}
asm
{$IFDEF FPC}
  {$IFDEF CPUX86_64}
  JMP QWORD PTR [RIP + RealVerInstallFileW]
  {$ELSE}
  JMP DWORD PTR [RealVerInstallFileW]
  {$ENDIF}
{$ELSE}
  JMP [RealVerInstallFileW]
{$ENDIF}
end;

procedure MyVerLanguageNameA; {$IFDEF FPC}assembler; nostackframe;{$ENDIF}
asm
{$IFDEF FPC}
  {$IFDEF CPUX86_64}
  JMP QWORD PTR [RIP + RealVerLanguageNameA]
  {$ELSE}
  JMP DWORD PTR [RealVerLanguageNameA]
  {$ENDIF}
{$ELSE}
  JMP [RealVerLanguageNameA]
{$ENDIF}
end;

procedure MyVerLanguageNameW; {$IFDEF FPC}assembler; nostackframe;{$ENDIF}
asm
{$IFDEF FPC}
  {$IFDEF CPUX86_64}
  JMP QWORD PTR [RIP + RealVerLanguageNameW]
  {$ELSE}
  JMP DWORD PTR [RealVerLanguageNameW]
  {$ENDIF}
{$ELSE}
  JMP [RealVerLanguageNameW]
{$ENDIF}
end;

procedure MyVerQueryValueA; {$IFDEF FPC}assembler; nostackframe;{$ENDIF}
asm
{$IFDEF FPC}
  {$IFDEF CPUX86_64}
  JMP QWORD PTR [RIP + RealVerQueryValueA]
  {$ELSE}
  JMP DWORD PTR [RealVerQueryValueA]
  {$ENDIF}
{$ELSE}
  JMP [RealVerQueryValueA]
{$ENDIF}
end;

procedure MyVerQueryValueW; {$IFDEF FPC}assembler; nostackframe;{$ENDIF}
asm
{$IFDEF FPC}
  {$IFDEF CPUX86_64}
  JMP QWORD PTR [RIP + RealVerQueryValueW]
  {$ELSE}
  JMP DWORD PTR [RealVerQueryValueW]
  {$ENDIF}
{$ELSE}
  JMP [RealVerQueryValueW]
{$ENDIF}
end;

function MyGetEnvironmentVariableW(lpName: LPCWSTR; lpBuffer: LPWSTR; nSize: DWORD): DWORD; stdcall;
var
  s: string;
  newValue: string;
  requiredSize: DWORD;
begin
  if proxyValue.isSpecified then
  begin
    s := lpName;
    if SameText(s, 'http_proxy') or SameText(s, 'https_proxy') then
    begin
      newValue := proxyValue.FormatToHttpEnv;
      requiredSize := DWORD(Length(newValue)) + 1;
      if (lpBuffer = nil) or (nSize < requiredSize) then
        exit(requiredSize);
{$IFDEF FPC}
      Move(PWideChar(newValue)^, lpBuffer^, requiredSize * SizeOf(WideChar));
{$ELSE}
      StringToWideChar(newValue, lpBuffer, nSize);
{$ENDIF}
      result := Length(newValue);
      exit;
    end;
  end;

  result := RealGetEnvironmentVariableW(lpName, lpBuffer, nSize);
end;

procedure FindDiscordDirs(list: TStringList);
{$IFDEF FPC}
var
  sr: TSearchRec;
  s, baseDir: string;
begin
  baseDir := IncludeTrailingPathDelimiter(ExtractFilePath(ExcludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)))));
  if DirectoryExists(baseDir) then
  begin
    if FindFirst(baseDir + 'app-*', faDirectory, sr) = 0 then
    begin
      try
        repeat
          if ((sr.Attr and faDirectory) <> 0) and (sr.Name <> '.') and (sr.Name <> '..') then
          begin
            s := IncludeTrailingPathDelimiter(baseDir + sr.Name);
            if DirHasDiscordExecutable(s) then
            begin
              list.Add(s);
            end;
          end;
        until FindNext(sr) <> 0;
      finally
        SysUtils.FindClose(sr);
      end;
    end;
  end;
end;
{$ELSE}
var
  subdirs: TArray<string>;
  s, subdir, baseDir: string;
begin
  baseDir := IncludeTrailingPathDelimiter(ExtractFilePath(ExcludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)))));
  if TDirectory.Exists(baseDir) then
  begin
    subdirs := TDirectory.GetDirectories(baseDir, 'app-*', TSearchOption.soTopDirectoryOnly);
    for subdir in subdirs do
    begin
      s := IncludeTrailingPathDelimiter(subdir);
      if DirHasDiscordExecutable(s) then
      begin
        list.Add(s);
      end;
    end;
  end;
end;
{$ENDIF}

procedure CopyFilesToAllDiscordDirs;
var
  dirs: TStringList;
  dir, filename, srcPath: string;
  srcOptionsPath, srcDllPath, dstOptionsPath, dstDllPath: string;
  extraFilenames: TArray<string>;
begin
  srcOptionsPath := currentProcessDir + OPTIONS_FILENAME;
  srcDllPath := currentProcessDir + DLL_FILENAME;

  if not FileExists(srcOptionsPath) or not FileExists(srcDllPath) then
    exit;

  extraFilenames := GetExtraFilenames(currentProcessDir, false);

  dirs := TStringList.Create;
  try
    FindDiscordDirs(dirs);

    for dir in dirs do
    begin
      dstOptionsPath := dir + OPTIONS_FILENAME;
      dstDllPath := dir + DLL_FILENAME;

      if DirHasDiscordExecutable(dir) and not FileExists(dstOptionsPath) and not FileExists(dstDllPath) then
      begin
{$IFDEF FPC}
        CopyFileW(PWideChar(srcOptionsPath), PWideChar(dstOptionsPath), true);
        CopyFileW(PWideChar(srcDllPath), PWideChar(dstDllPath), true);

        for filename in extraFilenames do
        begin
          srcPath := currentProcessDir + filename;
          if FileExists(srcPath) then
            CopyFileW(PWideChar(srcPath), PWideChar(dir + filename), true);
        end;
{$ELSE}
        CopyFile(PChar(srcOptionsPath), PChar(dstOptionsPath), true);
        CopyFile(PChar(srcDllPath), PChar(dstDllPath), true);

        for filename in extraFilenames do
        begin
          srcPath := currentProcessDir + filename;
          if FileExists(srcPath) then
            CopyFile(PChar(srcPath), PChar(dir + filename), true);
        end;
{$ENDIF}
      end;
    end;
  finally
    dirs.Free;
  end;
end;

procedure CopyFilesOnCreateProcessIfNeeded(lpApplicationName: LPCWSTR);
var
  appName: string;
begin
  if lpApplicationName = nil then
    exit;

  appName := ExtractFileName(lpApplicationName);

  if IsDiscordExecutable(appName) or SameText(appName, 'reg.exe') then
    CopyFilesToAllDiscordDirs;
end;

function MyCreateProcessW(lpApplicationName: LPCWSTR; lpCommandLine: LPWSTR;
  lpProcessAttributes, lpThreadAttributes: PSecurityAttributes; bInheritHandles: bool; dwCreationFlags: DWORD;
  lpEnvironment: pointer; lpCurrentDirectory: LPCWSTR; const lpStartupInfo: TStartupInfoW;
  var lpProcessInformation: TProcessInformation): bool; stdcall;
begin
  CopyFilesOnCreateProcessIfNeeded(lpApplicationName);

  result := RealCreateProcessW(lpApplicationName, lpCommandLine, lpProcessAttributes, lpThreadAttributes,
    bInheritHandles, dwCreationFlags, lpEnvironment, lpCurrentDirectory, lpStartupInfo, lpProcessInformation);
end;

procedure BuildCommandLineCache;
var
  s: string;
begin
  if Assigned(RealGetCommandLineW) then
    s := RealGetCommandLineW
  else
    s := GetCommandLineW;
  if proxyValue.isSpecified then
  begin
    if IsDiscordExecutable(ExtractFileName(ParamStr(0))) then
      s := s + ' --proxy-server=' + proxyValue.FormatToChromeProxy;
  end;
  commandLineCache := s;
end;

function MyGetCommandLineW: LPWSTR; stdcall;
begin
  result := PChar(commandLineCache);
end;

function MySocket(af, type_, protocol: integer): TSocket; stdcall;
begin
  result := RealSocket(af, type_, protocol);
  sockManager.Add(result, type_, protocol);
end;

function MyWSASocket(af, type_, protocol: integer; lpProtocolInfo: {$IFDEF FPC}LPWSAPROTOCOL_INFOW{$ELSE}LPWSAPROTOCOL_INFO{$ENDIF}; g: GROUP; dwFlags: DWORD)
  : TSocket; stdcall;
begin
  result := RealWSASocket(af, type_, protocol, lpProtocolInfo, g, dwFlags);
  sockManager.Add(result, type_, protocol);
end;

function AddHttpProxyAuthorizationHeader(socketManagerItem: TSocketManagerItem; lpBuffers: LPWSABUF;
  dwBufferCount: DWORD; lpNumberOfBytesSent: PDWORD; dwFlags: DWORD; lpOverlapped: LPWSAOVERLAPPED;
  lpCompletionRoutine: LPWSAOVERLAPPED_COMPLETION_ROUTINE): boolean;
var
  pck, injectedData, filler: RawByteString;
  uaStartPos, uaEndPos, uaLen, fillerLen: integer;
begin
  result := false;

  if (not proxyValue.isSpecified) or (not proxyValue.isHttp) or (not proxyValue.isAuth) or (not socketManagerItem.isTcp)
  then
    exit;

  if (lpBuffers = nil) or (dwBufferCount <> 1) or (lpBuffers.len < 1) then
    exit;

  SetLength(pck, lpBuffers.len);
  Move(lpBuffers.buf^, pck[1], lpBuffers.len);

  if Pos(RawByteString(#13#10 + 'Proxy-Authorization: '), pck) > 0 then
    exit;

  uaStartPos := Pos(RawByteString('User-Agent:'), pck);
  if uaStartPos < 1 then
    exit;

{$IFDEF FPC}
  uaEndPos := Pos(RawByteString(#13#10), Copy(pck, uaStartPos, MaxInt));
  if uaEndPos < 1 then
    exit;
  uaEndPos := uaEndPos + uaStartPos - 1;
{$ELSE}
  uaEndPos := Pos(RawByteString(#13#10), pck, uaStartPos);
  if uaEndPos < 1 then
    exit;
{$ENDIF}

  uaLen := uaEndPos - uaStartPos;

{$IFDEF FPC}
  injectedData := 'Proxy-Authorization: Basic ' +
    RawByteString(EncodeStringBase64(AnsiString(proxyValue.login + ':' + proxyValue.password)));
{$ELSE}
  injectedData := 'Proxy-Authorization: Basic ' +
    RawByteString(TNetEncoding.Base64.EncodeBytesToString(BytesOf(RawByteString(proxyValue.login + ':' +
    proxyValue.password))));
{$ENDIF}

  fillerLen := uaLen - Length(injectedData);
  if fillerLen < 6 then
    exit;

  filler := #13#10 + 'X: ' + RawByteString(StringOfChar('X', fillerLen - 5));
  injectedData := injectedData + filler;
  if Length(injectedData) <> uaLen then
    exit;

  Move(injectedData[1], pck[uaStartPos], uaLen);
  Move(pck[1], lpBuffers.buf^, lpBuffers.len);

  result := true;
end;

function MyWSASend(sock: TSocket; lpBuffers: LPWSABUF; dwBufferCount: DWORD; lpNumberOfBytesSent: PDWORD;
  dwFlags: DWORD; lpOverlapped: LPWSAOVERLAPPED; lpCompletionRoutine: LPWSAOVERLAPPED_COMPLETION_ROUTINE)
  : integer; stdcall;
var
  sockManagerItem: TSocketManagerItem;
begin
  if sockManager.IsFirstSend(sock, sockManagerItem) then
  begin
    AddHttpProxyAuthorizationHeader(sockManagerItem, lpBuffers, dwBufferCount, lpNumberOfBytesSent, dwFlags,
      lpOverlapped, lpCompletionRoutine);
  end;

  result := RealWSASend(sock, lpBuffers, dwBufferCount, lpNumberOfBytesSent, dwFlags, lpOverlapped,
    lpCompletionRoutine);
end;

function MyWSASendTo(sock: TSocket; lpBuffers: LPWSABUF; dwBufferCount: DWORD; lpNumberOfBytesSent: LPDWORD;
  dwFlags: DWORD; const lpTo: TSockAddr; iTolen: integer; lpOverlapped: LPWSAOVERLAPPED;
  lpCompletionRoutine: LPWSAOVERLAPPED_COMPLETION_ROUTINE): integer; stdcall;
var
  payload: byte;
  sockManagerItem: TSocketManagerItem;
  packetData: TBytes;
  packetPath: string;
{$IFDEF FPC}
  fs: TFileStream;
{$ENDIF}
begin
  if sockManager.IsFirstSend(sock, sockManagerItem) then
  begin
    if sockManagerItem.isUdp and (lpBuffers <> nil) and (dwBufferCount > 0) and (lpBuffers.len = 74) then
    begin
      packetPath := currentProcessDir + PACKET_FILENAME;
      if FileExists(packetPath) then
      begin
        try
{$IFDEF FPC}
          fs := TFileStream.Create(packetPath, fmOpenRead or fmShareDenyNone);
          try
            SetLength(packetData, fs.Size);
            if fs.Size > 0 then
              fs.ReadBuffer(packetData[0], fs.Size);
          finally
            fs.Free;
          end;
{$ELSE}
          packetData := TFile.ReadAllBytes(packetPath);
{$ENDIF}
          if Length(packetData) > 0 then
{$IFDEF FPC}
            sendto(sock, @packetData[0], Length(packetData), 0, @lpTo, iTolen);
{$ELSE}
            sendto(sock, packetData[0], Length(packetData), 0, @lpTo, iTolen);
{$ENDIF}
        except
        end;
      end;
      payload := 0;
{$IFDEF FPC}
      sendto(sock, @payload, 1, 0, @lpTo, iTolen);
      payload := 1;
      sendto(sock, @payload, 1, 0, @lpTo, iTolen);
{$ELSE}
      sendto(sock, pointer(@payload)^, 1, 0, @lpTo, iTolen);
      payload := 1;
      sendto(sock, pointer(@payload)^, 1, 0, @lpTo, iTolen);
{$ENDIF}
      Sleep(50);
    end;
  end;

  result := RealWSASendTo(sock, lpBuffers, dwBufferCount, lpNumberOfBytesSent, dwFlags, lpTo, iTolen, lpOverlapped,
    lpCompletionRoutine);
end;

function ConvertHttpToSocks5(socketManagerItem: TSocketManagerItem; const buf; len, flags: integer): boolean;
var
  s, targetHost: RawByteString;
  targetPort: word;
  fdSet: TFDSet;
  tv: TTimeVal;
  i: integer;
{$IFDEF FPC}
  hostStart, hostEnd, portStart, portEnd: integer;
{$ELSE}
  match: TMatch;
{$ENDIF}
  sock: TSocket;
begin
  result := false;

  if (not proxyValue.isSpecified) or (not proxyValue.isSocks5) or (not socketManagerItem.isTcp) then
    exit;

  i := 8;
  if len < i then
    exit;
  SetLength(s, i);
  Move(buf, s[1], i);
  if s <> 'CONNECT ' then
    exit;

  SetLength(s, len);
  Move(buf, s[1], len);
{$IFDEF FPC}
  hostStart := 9;
  hostEnd := hostStart;
  while (hostEnd <= Length(s)) and (s[hostEnd] in ['a'..'z', 'A'..'Z', '0'..'9', '.', '-']) do
    Inc(hostEnd);
  if (hostEnd = hostStart) or (hostEnd > Length(s)) or (s[hostEnd] <> ':') then
    exit;
  portStart := hostEnd + 1;
  portEnd := portStart;
  while (portEnd <= Length(s)) and (s[portEnd] in ['0'..'9']) do
    Inc(portEnd);
  if portEnd = portStart then
    exit;
  targetHost := Copy(s, hostStart, hostEnd - hostStart);
  targetPort := StrToIntDef(string(Copy(s, portStart, portEnd - portStart)), 0);
{$ELSE}
  match := TRegEx.match(string(s), '\ACONNECT ([a-z\d.-]+):(\d+)', [roIgnoreCase]);
  if not match.Success then
    exit;
  targetHost := RawByteString(match.Groups[1].Value);
  targetPort := StrToIntDef(match.Groups[2].Value, 0);
{$ENDIF}

  sock := socketManagerItem.sock;

  s := #$05#$01#$00;
  i := Length(s);
  if RealSend(sock, s[1], i, flags) <> i then
    exit;

  FD_ZERO(fdSet);
{$IFDEF FPC}
  FD_SET(sock, fdSet);
{$ELSE}
  _FD_SET(sock, fdSet);
{$ENDIF}
  tv.tv_sec := 10;
  tv.tv_usec := 0;

  if select(0, @fdSet, nil, nil, @tv) < 1 then
    exit;
  if not FD_ISSET(sock, fdSet) then
    exit;

  i := 2;
  SetLength(s, i);
  if RealRecv(sock, s[1], i, 0) <> i then
    exit;

  if s <> #$05#$00 then
    exit;

  s := #$05#$01#$00#$03 + RawByteString(AnsiChar(Length(targetHost))) + targetHost +
    RawByteString(AnsiChar(Hi(targetPort))) + RawByteString(AnsiChar(Lo(targetPort)));
  i := Length(s);
  if RealSend(sock, s[1], i, flags) <> i then
    exit;

  sockManager.SetFakeHttpProxyFlag(sock);

  result := true;
end;

function MySend(sock: TSocket; const buf; len, flags: integer): integer; stdcall;
var
  sockManagerItem: TSocketManagerItem;
begin
  if sockManager.IsFirstSend(sock, sockManagerItem) then
  begin
    if ConvertHttpToSocks5(sockManagerItem, buf, len, flags) then
      exit(len);
  end;

  result := RealSend(sock, buf, len, flags);
end;

function MyRecv(sock: TSocket; var buf; len, flags: integer): integer; stdcall;
var
  s: RawByteString;
  i: integer;
begin
  result := RealRecv(sock, buf, len, flags);

  if (result > 0) and sockManager.ResetFakeHttpProxyFlag(sock) then
  begin
    if result >= 10 then
    begin
      // Potential issue: real server data may mix with the SOCKS5 response
      SetLength(s, result);
      Move(buf, s[1], result);
      if Copy(s, 1, 3) = #$05#$00#$00 then
      begin
        s := 'HTTP/1.1 200 Connection Established' + #13#10 + #13#10;
        i := Length(s);
        if i <= len then
        begin
          Move(s[1], buf, i);
          exit(i);
        end;
      end;
    end;
  end;
end;

function GetSystemFolder: string;
var
  s: string;
begin
  SetLength(s, MAX_PATH);
{$IFDEF FPC}
  GetSystemDirectoryW(PWideChar(s), MAX_PATH);
  result := IncludeTrailingPathDelimiter(PWideChar(s));
{$ELSE}
  GetSystemDirectory(PChar(s), MAX_PATH);
  result := IncludeTrailingPathDelimiter(PChar(s));
{$ENDIF}
end;

procedure LoadOriginalVersionDll;
var
  hOriginal: THandle;
begin
{$IFDEF FPC}
  hOriginal := LoadLibraryW(PWideChar(GetSystemFolder + 'version.dll'));
{$ELSE}
  hOriginal := LoadLibrary(PChar(GetSystemFolder + 'version.dll'));
{$ENDIF}
  if hOriginal = 0 then
    raise Exception.Create('Error.');

  RealGetFileVersionInfoA := GetProcAddress(hOriginal, 'GetFileVersionInfoA');
  RealGetFileVersionInfoByHandle := GetProcAddress(hOriginal, 'GetFileVersionInfoByHandle');
  RealGetFileVersionInfoExA := GetProcAddress(hOriginal, 'GetFileVersionInfoExA');
  RealGetFileVersionInfoExW := GetProcAddress(hOriginal, 'GetFileVersionInfoExW');
  RealGetFileVersionInfoSizeA := GetProcAddress(hOriginal, 'GetFileVersionInfoSizeA');
  RealGetFileVersionInfoSizeExA := GetProcAddress(hOriginal, 'GetFileVersionInfoSizeExA');
  RealGetFileVersionInfoSizeExW := GetProcAddress(hOriginal, 'GetFileVersionInfoSizeExW');
  RealGetFileVersionInfoSizeW := GetProcAddress(hOriginal, 'GetFileVersionInfoSizeW');
  RealGetFileVersionInfoW := GetProcAddress(hOriginal, 'GetFileVersionInfoW');
  RealVerFindFileA := GetProcAddress(hOriginal, 'VerFindFileA');
  RealVerFindFileW := GetProcAddress(hOriginal, 'VerFindFileW');
  RealVerInstallFileA := GetProcAddress(hOriginal, 'VerInstallFileA');
  RealVerInstallFileW := GetProcAddress(hOriginal, 'VerInstallFileW');
  RealVerLanguageNameA := GetProcAddress(hOriginal, 'VerLanguageNameA');
  RealVerLanguageNameW := GetProcAddress(hOriginal, 'VerLanguageNameW');
  RealVerQueryValueA := GetProcAddress(hOriginal, 'VerQueryValueA');
  RealVerQueryValueW := GetProcAddress(hOriginal, 'VerQueryValueW');
end;

exports
  MyGetFileVersionInfoA index 1 name 'GetFileVersionInfoA',
  MyGetFileVersionInfoByHandle index 2 name 'GetFileVersionInfoByHandle',
  MyGetFileVersionInfoExA index 3 name 'GetFileVersionInfoExA',
  MyGetFileVersionInfoExW index 4 name 'GetFileVersionInfoExW',
  MyGetFileVersionInfoSizeA index 5 name 'GetFileVersionInfoSizeA',
  MyGetFileVersionInfoSizeExA index 6 name 'GetFileVersionInfoSizeExA',
  MyGetFileVersionInfoSizeExW index 7 name 'GetFileVersionInfoSizeExW',
  MyGetFileVersionInfoSizeW index 8 name 'GetFileVersionInfoSizeW',
  MyGetFileVersionInfoW index 9 name 'GetFileVersionInfoW',
  MyVerFindFileA index 10 name 'VerFindFileA',
  MyVerFindFileW index 11 name 'VerFindFileW',
  MyVerInstallFileA index 12 name 'VerInstallFileA',
  MyVerInstallFileW index 13 name 'VerInstallFileW',
  MyVerLanguageNameA index 14 name 'VerLanguageNameA',
  MyVerLanguageNameW index 15 name 'VerLanguageNameW',
  MyVerQueryValueA index 16 name 'VerQueryValueA',
  MyVerQueryValueW index 17 name 'VerQueryValueW';

begin
  currentProcessDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  sockManager := TSocketManager.Create;

  droverOptions := LoadOptions(currentProcessDir + OPTIONS_FILENAME);

  proxyValue.ParseFromString(droverOptions.proxy);

  LoadOriginalVersionDll;

  BuildCommandLineCache;

{$IFDEF FPC}
  RealGetEnvironmentVariableW := InterceptCreate(Pointer(@GetEnvironmentVariableW), Pointer(@MyGetEnvironmentVariableW));
  RealCreateProcessW := InterceptCreate(Pointer(@CreateProcessW), Pointer(@MyCreateProcessW));
  RealGetCommandLineW := InterceptCreate(Pointer(@GetCommandLineW), Pointer(@MyGetCommandLineW));

  RealSocket := InterceptCreate(Pointer(@socket), Pointer(@MySocket));
  RealWSASocket := InterceptCreate(Pointer(@WSASocketW), Pointer(@MyWSASocket));
  RealWSASend := InterceptCreate(Pointer(@WSASend), Pointer(@MyWSASend));
  RealWSASendTo := InterceptCreate(Pointer(@WSASendTo), Pointer(@MyWSASendTo));
  RealSend := InterceptCreate(Pointer(@send), Pointer(@MySend));
  RealRecv := InterceptCreate(Pointer(@recv), Pointer(@MyRecv));
{$ELSE}
  RealGetEnvironmentVariableW := InterceptCreate(@GetEnvironmentVariableW, @MyGetEnvironmentVariableW, nil);
  RealCreateProcessW := InterceptCreate(@CreateProcessW, @MyCreateProcessW, nil);
  RealGetCommandLineW := InterceptCreate(@GetCommandLineW, @MyGetCommandLineW, nil);

  RealSocket := InterceptCreate(@socket, @MySocket, nil);
  RealWSASocket := InterceptCreate(@WSASocket, @MyWSASocket, nil);
  RealWSASend := InterceptCreate(@WSASend, @MyWSASend, nil);
  RealWSASendTo := InterceptCreate(@WSASendTo, @MyWSASendTo, nil);
  RealSend := InterceptCreate(@send, @MySend, nil);
  RealRecv := InterceptCreate(@recv, @MyRecv, nil);
{$ENDIF}

end.
