using System; using System.Globalization;
class Prog { static int Main(string[] a) {
  CultureInfo.DefaultThreadCurrentCulture = CultureInfo.CurrentCulture = CultureInfo.InvariantCulture; Effekseer.Core.Initialize("en"); int r = 0;
  for (int i = 0; i + 1 < a.Length; i += 2) { var x = new System.Xml.XmlDocument(); if (a[i].EndsWith("efkefc")) { var z = new Effekseer.IO.EfkEfc(); z.Load(a[i]); x = z.EditorData; } else x.Load(a[i]); var full = System.IO.Path.GetFullPath(a[i + 1]);
    var root = Effekseer.Core.LoadFromXml(x, full); root.SetFullPath(full); var e = new Effekseer.IO.EfkEfc(); e.RootNode = root; e.EditorData = Effekseer.Core.SaveAsXmlDocument(root); if (Environment.GetEnvironmentVariable("XML") != null) e.EditorData.Save(full + ".xml"); bool ok = e.Save(full); Console.WriteLine((ok ? "ok " : "RATE ") + a[i + 1]); if (!ok) r = 1; }
  return r; } }
