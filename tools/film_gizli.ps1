# Oyundan film çeker; pencere kullanıcının masaüstünde AÇILMAZ (ayrı, görünmeyen bir Windows masaüstünde çalışır).
# powershell -NoProfile -ExecutionPolicy Bypass -File tools/film_gizli.ps1 -Proje <klasor> -Sahne res://tools/x.tscn -Film <cikti.avi> -Veri <.../kut_demo_ad> [-Ek "kirmak"] [-Sure 60]
# Süre dolarsa yalnız kendi açtığı süreci durdurur. Çıkış: oyunun çıkış kodu, süre dolduysa 124.
param([string]$Proje, [string]$Sahne, [string]$Film, [string]$Veri, [string]$Ek = "", [int]$Sure = 60)
Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices;
public static class Gizli {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct SI { public int cb; public string r; public string desk; public string title; public int x, y, w, h, cx, cy, fill, flags; public short show, r2; public IntPtr r3, i, o, e; }
  [StructLayout(LayoutKind.Sequential)] struct PI { public IntPtr p, t; public int pid, tid; }
  [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern IntPtr CreateDesktop(string n, IntPtr d, IntPtr m, int f, uint a, IntPtr s);
  [DllImport("user32.dll")] static extern bool CloseDesktop(IntPtr h);
  [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern bool CreateProcess(string a, System.Text.StringBuilder c, IntPtr p, IntPtr t, bool inh, uint f, IntPtr env, string dir, ref SI s, out PI i);
  [DllImport("kernel32.dll")] static extern uint WaitForSingleObject(IntPtr h, uint ms);
  [DllImport("kernel32.dll")] static extern bool GetExitCodeProcess(IntPtr h, out int c);
  [DllImport("kernel32.dll")] static extern bool TerminateProcess(IntPtr h, uint c);
  [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);
  public static int Calistir(string komut, int sn) {
    IntPtr d = CreateDesktop("kut_film", IntPtr.Zero, IntPtr.Zero, 0, 0x10000000, IntPtr.Zero);
    if (d == IntPtr.Zero) throw new System.ComponentModel.Win32Exception();
    SI s = new SI(); s.cb = Marshal.SizeOf(typeof(SI)); s.desk = "kut_film"; PI i;
    if (!CreateProcess(null, new System.Text.StringBuilder(komut), IntPtr.Zero, IntPtr.Zero, false, 0x08000000, IntPtr.Zero, null, ref s, out i)) { int h = Marshal.GetLastWin32Error(); CloseDesktop(d); throw new System.ComponentModel.Win32Exception(h); }
    int k = 124;
    if (WaitForSingleObject(i.p, (uint)sn * 1000) == 0) GetExitCodeProcess(i.p, out k); else { TerminateProcess(i.p, 124); WaitForSingleObject(i.p, 5000); }
    CloseHandle(i.p); CloseHandle(i.t); CloseDesktop(d); return k;
  }
}
'@
New-Item -ItemType Directory -Force $Veri | Out-Null
$env:APPDATA = (Resolve-Path $Veri).Path
$k = "`"C:\Godot\Godot_v4.8-stable_win64.exe`" --path `"$Proje`" --resolution 1440x810 --fixed-fps 60 --log-file `"$Film.log`" --write-movie `"$Film`" $Sahne"
if ($Ek) { $k += " -- $Ek" }
$c = [Gizli]::Calistir($k, $Sure)
Write-Output "cikis $c"
exit $c
