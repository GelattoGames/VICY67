// VICY67 Launcher.exe: so abre bin\launcher.ps1 (o launcher de verdade) sem janela de console.
// Existe para ter o icone do VICY67 no Explorer e na barra de tarefas. Compilado com:
// csc /target:winexe /win32icon:bin\assets\icon.ico /out:"VICY67 Launcher.exe" bin\assets\launcher-exe.cs
using System;
using System.Diagnostics;
using System.IO;
using System.Windows.Forms;

[assembly: System.Reflection.AssemblyTitle("VICY67 Launcher")]
[assembly: System.Reflection.AssemblyProduct("VICY67")]

static class Vicy67Launcher {
    [STAThread]
    static void Main() {
        string here = AppDomain.CurrentDomain.BaseDirectory;
        string script = Path.Combine(here, "bin", "launcher.ps1");
        if (!File.Exists(script)) {
            MessageBox.Show("Nao achei bin\\launcher.ps1 ao lado deste arquivo.", "VICY67");
            return;
        }
        var psi = new ProcessStartInfo("powershell.exe",
            "-NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File \"" + script + "\"");
        psi.WorkingDirectory = here;
        psi.UseShellExecute = false;
        psi.CreateNoWindow = true;
        Process.Start(psi);
    }
}
