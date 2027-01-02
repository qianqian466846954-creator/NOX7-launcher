using System.Drawing;
using System.Windows.Forms;

namespace NOX7.Launcher.Services;

public sealed class TrayHost : IDisposable
{
    readonly NotifyIcon _icon;
    readonly ContextMenuStrip _menu;
    readonly ToolStripMenuItem _statusItem;
    readonly ToolStripMenuItem _wallItem;

    public event Action? PlayRequested;
    public event Action? CancelRequested;
    public event Action? QuitRequested;
    public event Action? ToggleWallRequested;

    public TrayHost()
    {
        _statusItem = new ToolStripMenuItem("方舟 Windows v07") { Enabled = false };
        _wallItem = new ToolStripMenuItem("隐藏 / 恢复壁纸", null, (_, _) => ToggleWallRequested?.Invoke());
        _menu = new ContextMenuStrip();
        _menu.Items.Add(_statusItem);
        _menu.Items.Add(new ToolStripSeparator());
        _menu.Items.Add(new ToolStripMenuItem("播放开场", null, (_, _) => PlayRequested?.Invoke()));
        _menu.Items.Add(new ToolStripMenuItem("结束本次开场", null, (_, _) => CancelRequested?.Invoke()));
        _menu.Items.Add(_wallItem);
        _menu.Items.Add(new ToolStripSeparator());
        _menu.Items.Add(new ToolStripMenuItem("退出 CODE X - BAILI", null, (_, _) => QuitRequested?.Invoke()));

        _icon = new NotifyIcon
        {
            Text = "CODE X - BAILI",
            Icon = SystemIcons.Application,
            Visible = true,
            ContextMenuStrip = _menu
        };
    }

    public void SetStatus(string value)
    {
        _statusItem.Text = value;
        _icon.Text = value.Length > 63 ? value[..63] : value;
    }

    public void Dispose()
    {
        _icon.Visible = false;
        _icon.Dispose();
        _menu.Dispose();
    }
}