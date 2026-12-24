// The paint queue's eyes (tools/paint_queue.ps1 compiles this when its window opens): which Gemini chat a download was asked in, and what a
// picture looks like.
//
// ChatWatch runs on a thread of its own, so a busy window misses no click. At every press of the left button over a browser window showing
// Gemini it notes the chat's address (from the address bar, there at once even when the page is not readable yet) and the name of the button
// under the mouse (Download, "Baixar..."). Four times a second it reads the chat in front, to learn which picture that address is about:
// the "Picture name: ..." every copied prompt begins with. Nothing else of a page is kept, and nothing leaves this PC.
//
// Written for the C# 5 compiler of Windows PowerShell 5.1.
using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Automation;

public class ChatClick {
    public long Time;          // UTC ticks
    public string Chat = "";   // the chat's address, shortened: "2:5363f..." ("" for a new chat, that has none yet)
    public string Element = ""; // the button under the mouse
    public bool InPage;        // under the address bar: not a tab, not the toolbar
    public bool Download;
}

public class ChatWatch {
    [StructLayout(LayoutKind.Sequential)] struct PT { public int X; public int Y; }
    [DllImport("user32.dll")] static extern short GetAsyncKeyState(int k);
    [DllImport("user32.dll")] static extern bool GetPhysicalCursorPos(out PT p);
    [DllImport("user32.dll")] static extern IntPtr WindowFromPhysicalPoint(PT p);
    [DllImport("user32.dll")] static extern IntPtr GetAncestor(IntPtr h, uint f);
    [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);

    public static readonly Regex Address = new Regex(@"gemini\.google\.com/(?:u/(\d+)/)?app/(\w+)");
    static readonly Regex Asked = new Regex(@"Picture name:\s*([\w./-]+)");
    static readonly Regex DownloadName = new Regex(@"download|baixar|transfer[ei]r|tamanho original|full.?size", RegexOptions.IgnoreCase);

    public readonly ConcurrentQueue<ChatClick> Clicks = new ConcurrentQueue<ChatClick>();
    public readonly ConcurrentDictionary<string, string> Names = new ConcurrentDictionary<string, string>();  // a chat's address -> its picture
    public volatile string LastError = "";
    readonly Dictionary<IntPtr, AutomationElement> bars = new Dictionary<IntPtr, AutomationElement>();
    volatile bool stop;
    Thread thread;

    public void Start() {
        thread = new Thread(Run); thread.IsBackground = true; thread.SetApartmentState(ApartmentState.MTA); thread.Start();
    }
    public void Stop() { stop = true; if (thread != null) thread.Join(1500); }

    void Run() {
        bool down = false; int beat = 0;
        while (!stop) {
            try {
                bool now = (GetAsyncKeyState(1) & 0x8000) != 0;
                if (now && !down) {
                    PT p; GetPhysicalCursorPos(out p);
                    ChatClick c = Look(GetAncestor(WindowFromPhysicalPoint(p), 2), p.X, p.Y);
                    if (c != null) Clicks.Enqueue(c);
                }
                down = now;
                if (++beat >= 12) { beat = 0; Learn(GetForegroundWindow()); }
            }
            catch (Exception e) { LastError = e.Message; bars.Clear(); }
            Thread.Sleep(20);
        }
    }

    public static bool IsGemini(IntPtr h) {
        if (h == IntPtr.Zero) return false;
        StringBuilder s = new StringBuilder(300);
        GetClassName(h, s, 300); if (s.ToString() != "Chrome_WidgetWin_1") return false;
        s.Length = 0; GetWindowText(h, s, 300); return s.ToString().Contains("Gemini");
    }

    AutomationElement Bar(IntPtr h) {
        AutomationElement e;
        if (bars.TryGetValue(h, out e)) return e;
        AutomationElement w = AutomationElement.FromHandle(h);
        // Chrome and Edge, then Brave
        e = w.FindFirst(TreeScope.Descendants, new OrCondition(new PropertyCondition(AutomationElement.ClassNameProperty, "OmniboxViewViews"),
            new PropertyCondition(AutomationElement.ClassNameProperty, "BraveOmniboxViewViews")));
        if (e != null) bars[h] = e;
        return e;
    }

    public string ChatOf(IntPtr h) {
        for (int again = 0; again < 2; again++) {
            try {
                AutomationElement bar = Bar(h);
                if (bar == null) return "";
                Match m = Address.Match(((ValuePattern)bar.GetCurrentPattern(ValuePattern.Pattern)).Current.Value);
                return m.Success ? m.Groups[1].Value + ":" + m.Groups[2].Value : "";
            }
            catch (ElementNotAvailableException) { bars.Remove(h); }
            catch (InvalidOperationException) { bars.Remove(h); }
        }
        return "";
    }

    // The picture the page in this window is about, "" if it cannot be read (yet).
    public static string PageName(IntPtr h) {
        AutomationElement doc = AutomationElement.FromHandle(h).FindFirst(TreeScope.Descendants, new PropertyCondition(AutomationElement.ControlTypeProperty, ControlType.Document));
        object p;
        if (doc == null || !doc.TryGetCurrentPattern(TextPattern.Pattern, out p)) return "";
        MatchCollection m = Asked.Matches(((TextPattern)p).DocumentRange.GetText(400000));
        return m.Count > 0 ? m[m.Count - 1].Groups[1].Value : "";
    }

    // Learns which picture the chat in this window is about. The address is read before and after: a tab changed meanwhile teaches nothing.
    public string Learn(IntPtr h) {
        if (!IsGemini(h)) return "";
        string chat = ChatOf(h);
        if (chat == "") return "";
        string name = PageName(h);
        if (name == "" || ChatOf(h) != chat) return "";
        Names[chat] = name;
        return name;
    }

    public ChatClick Look(IntPtr h, int x, int y) {
        if (!IsGemini(h)) return null;
        ChatClick c = new ChatClick(); c.Time = DateTime.UtcNow.Ticks; c.Chat = ChatOf(h);
        AutomationElement bar = Bar(h);
        c.InPage = bar != null && y > bar.Current.BoundingRectangle.Bottom;
        if (!c.InPage) return c;
        try {
            AutomationElement e = AutomationElement.FromPoint(new System.Windows.Point(x, y));
            for (int up = 0; up < 5 && e != null; up++) {  // the icon inside the button, then the button
                string n = e.Current.Name ?? "";
                ControlType t = e.Current.ControlType;
                if (t == ControlType.Document) break;
                if (n != "" && (t == ControlType.Button || t == ControlType.MenuItem || t == ControlType.Hyperlink)) { c.Element = n.Length > 60 ? n.Substring(0, 60) : n; break; }
                e = TreeWalker.ControlViewWalker.GetParent(e);
            }
        }
        catch (ElementNotAvailableException) { }
        c.Download = DownloadName.IsMatch(c.Element);
        return c;
    }
}

// What a picture looks like, small: its shape, the flat colour of its edge, how many pieces stand on it, its colours and its outline.
public class PicSense {
    public int Width, Height;
    public double Ratio, White, Magenta, Green;
    public string Grid = "";      // "6x4", or "" without a flat background
    public float[] Colours = new float[512];
    public float[] Layout = new float[48 * 48];

    static readonly ConcurrentDictionary<string, Lazy<PicSense>> known = new ConcurrentDictionary<string, Lazy<PicSense>>();

    // A picture's facts, worked out once for each version of the file; null if it cannot be drawn (WebP).
    public static PicSense Of(string path) {
        try {
            string key = path + "|" + File.GetLastWriteTimeUtc(path).Ticks;
            return known.GetOrAdd(key, k => new Lazy<PicSense>(() => Read(path))).Value;
        }
        catch { return null; }
    }
    public static void Prefetch(string[] paths) { Task.Run(() => { foreach (string p in paths) Of(p); }); }

    static PicSense Read(string path) {
        PicSense s = new PicSense();
        using (MemoryStream ms = new MemoryStream(File.ReadAllBytes(path)))
        using (Image img = Image.FromStream(ms, false, false)) {
            s.Width = img.Width; s.Height = img.Height; s.Ratio = (double)img.Width / img.Height;
            int w = 384, h = Math.Max(1, (int)Math.Round(384 / s.Ratio));
            byte[] px = Small(img, w, h);
            int n = 0, wh = 0, ma = 0, gr = 0;
            for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
                if (x > 2 && x < w - 3 && y > 2 && y < h - 3) continue;
                int i = (y * w + x) * 4; int b = px[i], g = px[i + 1], r = px[i + 2]; n++;
                if (IsWhite(r, g, b)) wh++; else if (IsMagenta(r, g, b)) ma++; else if (IsGreen(r, g, b)) gr++;
            }
            s.White = (double)wh / n; s.Magenta = (double)ma / n; s.Green = (double)gr / n;
            int ground = s.White > 0.6 ? 1 : s.Magenta > 0.6 ? 2 : s.Green > 0.6 ? 3 : 0;
            bool[] ink = new bool[w * h]; float all = 0;
            for (int k = 0; k < w * h; k++) {
                int b = px[k * 4], g = px[k * 4 + 1], r = px[k * 4 + 2];
                ink[k] = !(ground == 1 && IsWhite(r, g, b) || ground == 2 && IsMagenta(r, g, b) || ground == 3 && IsGreen(r, g, b));
                if (ink[k] && !(g > r + 25 && g > b + 25)) { s.Colours[(r / 32) * 64 + (g / 32) * 8 + b / 32]++; all++; }  // (a mannequin's green says nothing)
            }
            for (int k = 0; k < 512; k++) s.Colours[k] /= Math.Max(1, all);
            if (ground > 0) s.Grid = Count(ink, w, h);
            byte[] tiny = ground > 0 ? null : Small(img, 48, 48);
            for (int y = 0; y < 48; y++) for (int x = 0; x < 48; x++) {
                if (tiny != null) { int i = (y * 48 + x) * 4; s.Layout[y * 48 + x] = (tiny[i] * 0.11f + tiny[i + 1] * 0.59f + tiny[i + 2] * 0.3f) / 255; continue; }
                int x0 = x * w / 48, x1 = (x + 1) * w / 48, y0 = y * h / 48, y1 = Math.Max(y0 + 1, (y + 1) * h / 48), on = 0;
                for (int yy = y0; yy < y1; yy++) for (int xx = x0; xx < x1; xx++) if (ink[yy * w + xx]) on++;
                s.Layout[y * 48 + x] = (float)on / ((x1 - x0) * (y1 - y0));
            }
        }
        return s;
    }
    static byte[] Small(Image img, int w, int h) {
        using (Bitmap b = new Bitmap(w, h, PixelFormat.Format32bppArgb)) {
            using (Graphics g = Graphics.FromImage(b))
            using (ImageAttributes edge = new ImageAttributes()) {
                g.InterpolationMode = InterpolationMode.HighQualityBilinear; g.PixelOffsetMode = PixelOffsetMode.Half; edge.SetWrapMode(WrapMode.TileFlipXY);
                g.DrawImage(img, new Rectangle(0, 0, w, h), 0, 0, img.Width, img.Height, GraphicsUnit.Pixel, edge);
            }
            BitmapData d = b.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
            byte[] px = new byte[w * h * 4]; Marshal.Copy(d.Scan0, px, 0, px.Length); b.UnlockBits(d); return px;
        }
    }
    static bool IsWhite(int r, int g, int b) { return r > 232 && g > 232 && b > 232; }
    static bool IsMagenta(int r, int g, int b) { return r > 170 && b > 170 && g < 110; }
    static bool IsGreen(int r, int g, int b) { return g > 130 && r < 120 && b < 120; }

    // How many pieces stand in each row (the commonest number) and how many rows: "6x4".
    static string Count(bool[] ink, int w, int h) {
        bool[] row = new bool[h];
        for (int y = 0; y < h; y++) { int n = 0; for (int x = 0; x < w; x++) if (ink[y * w + x]) n++; row[y] = n > 1; }
        Dictionary<int, int> votes = new Dictionary<int, int>(); int rows = 0;
        foreach (int[] band in Runs(row, 2, 5)) {
            bool[] col = new bool[w];
            for (int x = 0; x < w; x++) for (int y = band[0]; y < band[1] && !col[x]; y++) col[x] = ink[y * w + x];
            int c = Runs(col, 2, 4).Count, v; rows++; votes.TryGetValue(c, out v); votes[c] = v + 1;
        }
        int best = 0, most = 0; foreach (KeyValuePair<int, int> v in votes) if (v.Value > most) { most = v.Value; best = v.Key; }
        return rows == 0 ? "" : best + "x" + rows;
    }
    static List<int[]> Runs(bool[] on, int gap, int least) {
        List<int[]> r = new List<int[]>(); int start = -1, empty = 0;
        for (int i = 0; i <= on.Length; i++) {
            if (i < on.Length && on[i]) { if (start < 0) start = i; empty = 0; }
            else if (start >= 0 && (++empty >= gap || i == on.Length)) { int end = i - empty + 1; if (end - start >= least) r.Add(new int[] { start, end }); start = -1; empty = 0; }
        }
        return r;
    }

    // Whether a picture is made of n big pixels across (the map's sheets: 256): how much stronger its colour steps repeat at that beat than at
    // the others. A sheet on the grid gives 70 and more, one with finer pixels under 5 (measured 2026-12-24). 0 if it cannot be read.
    public static double Beat(string path, int n) {
        try {
            using (MemoryStream ms = new MemoryStream(File.ReadAllBytes(path)))
            using (Bitmap b = new Bitmap(ms)) {
                int w = b.Width, h = b.Height; if (w < n * 3) return 0;
                BitmapData d = b.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
                byte[] row = new byte[w * 4]; double[] g = new double[w - 1];
                for (int y = 0; y < h; y += 2) {
                    Marshal.Copy(d.Scan0 + y * d.Stride, row, 0, row.Length);
                    for (int x = 0; x < w - 1; x++) for (int k = 0; k < 3; k++) g[x] += Math.Abs(row[x * 4 + 4 + k] - row[x * 4 + k]);
                }
                b.UnlockBits(d);
                List<double> all = new List<double>(); double at = 0;
                for (int f = n * 7 / 10; f <= n * 16 / 10; f++) {
                    double re = 0, im = 0; for (int x = 0; x < g.Length; x++) { double t = 2 * Math.PI * f * x / w; re += g[x] * Math.Cos(t); im += g[x] * Math.Sin(t); }
                    double m = Math.Sqrt(re * re + im * im); all.Add(m); if (f == n) at = m;
                }
                all.Sort(); return at / Math.Max(1e-9, all[all.Count / 2]);
            }
        }
        catch { return 0; }
    }

    // How alike this picture is to one that was attached to its prompt: 0 to about 4.5.
    public double Like(PicSense a) {
        double c = 0; for (int i = 0; i < 512; i++) c += Math.Sqrt(Colours[i] * a.Colours[i]);
        double ma = 0, mb = 0; for (int i = 0; i < Layout.Length; i++) { ma += Layout[i]; mb += a.Layout[i]; } ma /= Layout.Length; mb /= Layout.Length;
        double ab = 0, aa = 0, bb = 0; for (int i = 0; i < Layout.Length; i++) { double p = Layout[i] - ma, q = a.Layout[i] - mb; ab += p * q; aa += p * p; bb += q * q; }
        return 3 * c + (aa > 0 && bb > 0 ? 1.5 * ab / Math.Sqrt(aa * bb) : 0);
    }
}

// The best way to give each row a column of its own: the largest sum (the Hungarian method). At least as many columns as rows.
public static class Matching {
    public static int[] Best(double[,] score) {
        int n = score.GetLength(0), m = score.GetLength(1);
        double[] u = new double[n + 1], v = new double[m + 1]; int[] p = new int[m + 1], way = new int[m + 1];
        for (int i = 1; i <= n; i++) {
            p[0] = i; int j0 = 0; double[] min = new double[m + 1]; bool[] used = new bool[m + 1];
            for (int j = 0; j <= m; j++) min[j] = double.MaxValue;
            do {
                used[j0] = true; int i0 = p[j0], j1 = 0; double delta = double.MaxValue;
                for (int j = 1; j <= m; j++) if (!used[j]) {
                    double cur = -score[i0 - 1, j - 1] - u[i0] - v[j];
                    if (cur < min[j]) { min[j] = cur; way[j] = j0; }
                    if (min[j] < delta) { delta = min[j]; j1 = j; }
                }
                for (int j = 0; j <= m; j++) if (used[j]) { u[p[j]] += delta; v[j] -= delta; } else min[j] -= delta;
                j0 = j1;
            } while (p[j0] != 0);
            do { int j1 = way[j0]; p[j0] = p[j1]; j0 = j1; } while (j0 != 0);
        }
        int[] r = new int[n]; for (int j = 1; j <= m; j++) if (p[j] > 0) r[p[j] - 1] = j - 1;
        return r;
    }
}
