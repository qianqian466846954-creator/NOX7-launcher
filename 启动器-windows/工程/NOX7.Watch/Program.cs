using System.Diagnostics;

if (Process.GetProcessesByName("NOX7.Launcher").Length > 0)
    return 0;

var dir = AppContext.BaseDirectory.TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar);
var launcher = Path.Combine(dir, "NOX7.Launcher.exe");
if (!File.Exists(launcher))
{
    Console.Error.WriteLine("Keep NOX7.Launcher.exe and NOX7.Watch.exe together.");
    return 1;
}

Process.Start(new ProcessStartInfo(launcher, "--watch") { UseShellExecute = true });
return 0;