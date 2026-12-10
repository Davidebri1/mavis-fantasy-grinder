$ErrorActionPreference='Continue'
$src = @'
using System;
using System.Runtime.InteropServices;
public class Cred {
  [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)]
  public struct CREDENTIAL {
    public uint Flags; public uint Type; public IntPtr TargetName; public IntPtr Comment;
    public long LastWritten; public uint CredentialBlobSize; public IntPtr CredentialBlob;
    public uint Persist; public uint AttributeCount; public IntPtr Attributes;
    public IntPtr TargetAlias; public IntPtr UserName;
  }
  [DllImport("advapi32.dll", EntryPoint="CredReadW", CharSet=CharSet.Unicode, SetLastError=true)]
  public static extern bool CredRead(string target, uint type, uint flags, out IntPtr credPtr);
  [DllImport("advapi32.dll", EntryPoint="CredFree", SetLastError=true)]
  public static extern void CredFree(IntPtr credPtr);
}
'@
Add-Type -TypeDefinition $src
$ptr = [IntPtr]::Zero
$target = 'git:https://x-access-token@github.com'
if([Cred]::CredRead($target, 1, 0, [ref]$ptr)){
  $c = [Runtime.InteropServices.Marshal]::PtrToStructure($ptr, [type][Cred+CREDENTIAL])
  $bytes = [byte[]]::new($c.CredentialBlobSize)
  [Runtime.InteropServices.Marshal]::Copy($c.CredentialBlob, $bytes, 0, $c.CredentialBlobSize)
  $token = [Text.Encoding]::Unicode.GetString($bytes).TrimEnd([char]0)
  [Cred]::CredFree($ptr)
  Write-Output ('token len=' + $token.Length + ' prefix=' + $token.Substring(0,[Math]::Min(8,$token.Length)))
  $hdr = @{ Authorization = "Bearer $token"; 'User-Agent'='mavis-closeout' }
  try { $u = Invoke-RestMethod -Uri 'https://api.github.com/user' -Headers $hdr -TimeoutSec 25; Write-Output ('user: ' + $u.login + ' type=' + $u.type) } catch { Write-Output ('api error: ' + $_.Exception.Message) }
} else { Write-Output ('CredRead failed, err=' + [Runtime.InteropServices.Marshal]::GetLastWin32Error()) }