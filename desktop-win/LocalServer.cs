using System.Collections.Concurrent;
using System.Net;
using System.Net.Http.Headers;
using System.Net.Sockets;
using System.Reflection;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace LGMP.Desktop;

public sealed class LocalServer : IDisposable
{
    public sealed class LocalTrackItem
    {
        [JsonPropertyName("id")] public string Id { get; init; } = "";
        [JsonPropertyName("title")] public string Title { get; init; } = "";
        [JsonPropertyName("artist")] public string Artist { get; init; } = "";
        [JsonPropertyName("album")] public string Album { get; init; } = "";
        [JsonPropertyName("duration")] public double Duration { get; init; }
        [JsonPropertyName("durationSec")] public double DurationSec { get; init; }
        [JsonPropertyName("durationMs")] public long DurationMs { get; init; }
        [JsonPropertyName("uri")] public string Uri { get; init; } = "";
        [JsonPropertyName("cover")] public string Cover { get; init; } = "";
    }

    private sealed record RegisteredLocalEntry(string FullPath, long LastWriteTicks, long OrderSeq, LocalTrackItem Track);

    private static readonly Encoding StrictUtf8 = new UTF8Encoding(encoderShouldEmitUTF8Identifier: false, throwOnInvalidBytes: true);
    private static readonly Encoding Gb18030Encoding;

    static LocalServer()
    {
        Encoding.RegisterProvider(CodePagesEncodingProvider.Instance);
        Encoding enc;
        try
        {
            enc = Encoding.GetEncoding("GB18030");
        }
        catch
        {
            enc = Encoding.UTF8;
        }
        Gb18030Encoding = enc;
    }

    private readonly TcpListener _listener;
    private readonly CancellationTokenSource _cts = new();
    private readonly HttpClient _redirectClient;
    private readonly HttpClient _noRedirectClient;
    private readonly HttpClient _streamClient;

    private readonly object _imgCacheLock = new();
    private readonly Dictionary<string, LinkedListNode<(string Key, string ContentType, byte[] Data)>> _imgMap = new();
    private readonly LinkedList<(string Key, string ContentType, byte[] Data)> _imgLru = new();
    private long _imgCacheBytes = 0;
    private const int ImgCacheMaxItems = 320;
    private const long ImgCacheMaxItemBytes = 4L * 1024 * 1024;
    private const long ImgCacheMaxTotalBytes = 96L * 1024 * 1024;

    private readonly ConcurrentDictionary<string, string> _localFiles = new();
    private readonly ConcurrentDictionary<string, RegisteredLocalEntry> _localTracks = new();
    private long _localTrackSeq = 0;

    private readonly byte[] _cachedHtmlBytes;
    private readonly byte[] _cachedFaviconBytes;

    public int Port { get; }
    public string BaseUrl => $"http://127.0.0.1:{Port}";

    public LocalServer()
    {
        var handlerRedirect = new HttpClientHandler
        {
            AllowAutoRedirect = true,
            AutomaticDecompression = DecompressionMethods.GZip | DecompressionMethods.Deflate | DecompressionMethods.Brotli,
            UseCookies = false
        };
        _redirectClient = new HttpClient(handlerRedirect) { Timeout = TimeSpan.FromSeconds(14) };

        var handlerNoRedirect = new HttpClientHandler
        {
            AllowAutoRedirect = false,
            AutomaticDecompression = DecompressionMethods.GZip | DecompressionMethods.Deflate | DecompressionMethods.Brotli,
            UseCookies = false
        };
        _noRedirectClient = new HttpClient(handlerNoRedirect) { Timeout = TimeSpan.FromSeconds(14) };

        var handlerStream = new HttpClientHandler
        {
            AllowAutoRedirect = true,
            AutomaticDecompression = DecompressionMethods.None,
            UseCookies = false
        };
        _streamClient = new HttpClient(handlerStream) { Timeout = Timeout.InfiniteTimeSpan };

        _cachedHtmlBytes = BuildPatchedHtml();
        _cachedFaviconBytes = ReadEmbeddedBytes("LGMP.app.ico");

        TcpListener? bound = null;
        int chosenPort = 38925;
        for (int p = 38925; p <= 38945; p++)
        {
            try
            {
                var l = new TcpListener(IPAddress.Loopback, p);
                l.Start();
                bound = l;
                chosenPort = p;
                break;
            }
            catch
            {
            }
        }
        if (bound == null)
        {
            var l = new TcpListener(IPAddress.Loopback, 0);
            l.Start();
            bound = l;
            chosenPort = ((IPEndPoint)l.LocalEndpoint).Port;
        }
        _listener = bound;
        Port = chosenPort;
        try
        {
            var dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "LGMP");
            Directory.CreateDirectory(dir);
            File.WriteAllText(Path.Combine(dir, "active_port.txt"), Port.ToString(), Encoding.UTF8);
        }
        catch
        {
        }
        _ = Task.Run(AcceptLoopAsync);
    }

    private static string ReadEmbeddedText(string name)
    {
        var asm = Assembly.GetExecutingAssembly();
        using var stream = asm.GetManifestResourceStream(name)
            ?? throw new InvalidOperationException($"Missing embedded resource: {name}");
        using var reader = new StreamReader(stream, Encoding.UTF8);
        return reader.ReadToEnd();
    }

    private static byte[] ReadEmbeddedBytes(string name)
    {
        try
        {
            var asm = Assembly.GetExecutingAssembly();
            using var stream = asm.GetManifestResourceStream(name);
            if (stream == null) return Array.Empty<byte>();
            using var ms = new MemoryStream();
            stream.CopyTo(ms);
            return ms.ToArray();
        }
        catch
        {
            return Array.Empty<byte>();
        }
    }

    private static byte[] BuildPatchedHtml()
    {
        string html = ReadEmbeddedText("LGMP.liquid_glass_music_player.html");
        string css = ReadEmbeddedText("LGMP.desktop_polish.css");
        string glJs = ReadEmbeddedText("LGMP.desktop_immersive_gl.js");
        string js = ReadEmbeddedText("LGMP.desktop_bridge.js");

        // 1. Inject WebGL2 immersive engine & desktop bridge right after <head> so window.AndroidBridge & image proxy hook exist before app JS runs
        string jsInject = $"<head>\n<script id=\"lgmp-desktop-imm-gl\">\n{glJs}\n</script>\n<script id=\"lgmp-desktop-bridge\">\n{js}\n</script>";
        int headIdx = html.IndexOf("<head>", StringComparison.OrdinalIgnoreCase);
        if (headIdx >= 0)
        {
            html = html.Substring(0, headIdx) + jsInject + html.Substring(headIdx + 6);
        }

        // 2. Inject desktop CSS right before </head> (AFTER all original app styles) so PC overrides win cleanly over tablet CSS
        string cssInject = $"\n<style id=\"lgmp-desktop-css\">\n{css}\n</style>\n</head>";
        int headEndIdx = html.IndexOf("</head>", StringComparison.OrdinalIgnoreCase);
        if (headEndIdx >= 0)
        {
            html = html.Substring(0, headEndIdx) + cssInject + html.Substring(headEndIdx + 7);
        }

        const string oldPrefix = "const LGMP_NATIVE_STREAM_PROXY_PREFIX = \"https://appassets.lgmp.local/stream?u=\";";
        const string newPrefix = "const LGMP_NATIVE_STREAM_PROXY_PREFIX = \"/__win/stream?u=\";";
        html = html.Replace(oldPrefix, newPrefix, StringComparison.Ordinal);

        return Encoding.UTF8.GetBytes(html);
    }

    public static string ComputeLocalFileId(string fullPath)
    {
        string normalized;
        try
        {
            normalized = Path.GetFullPath(fullPath).Trim().ToLowerInvariant();
        }
        catch
        {
            normalized = fullPath.Trim().ToLowerInvariant();
        }
        return Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(normalized)))[..16];
    }

    public string RegisterLocalFile(string fullPath)
    {
        var hash = ComputeLocalFileId(fullPath);
        _localFiles[hash] = fullPath;
        return $"/__win/local?id={hash}";
    }

    public LocalTrackItem RegisterLocalTrack(string fullPath)
    {
        string normalizedPath;
        try
        {
            normalizedPath = Path.GetFullPath(fullPath);
        }
        catch
        {
            normalizedPath = fullPath;
        }

        var id = ComputeLocalFileId(normalizedPath);
        _localFiles[id] = normalizedPath;

        long writeTicks = 0;
        try
        {
            if (File.Exists(normalizedPath))
            {
                writeTicks = File.GetLastWriteTimeUtc(normalizedPath).Ticks;
            }
        }
        catch
        {
        }

        if (_localTracks.TryGetValue(id, out var existing) && existing.LastWriteTicks == writeTicks && writeTicks != 0)
        {
            return existing.Track;
        }

        var meta = LocalAudioTagReader.ReadMetadata(normalizedPath);
        double durSec = Math.Round(Math.Max(0, meta.DurationSec), 2);
        var item = new LocalTrackItem
        {
            Id = id,
            Title = meta.Title,
            Artist = meta.Artist,
            Album = meta.Album,
            Duration = durSec,
            DurationSec = durSec,
            DurationMs = (long)Math.Round(durSec * 1000.0),
            Uri = $"/__win/local?id={id}",
            Cover = meta.HasCover ? $"/__win/local_cover?id={id}" : ""
        };

        long seq = existing != null ? existing.OrderSeq : Interlocked.Increment(ref _localTrackSeq);
        _localTracks[id] = new RegisteredLocalEntry(normalizedPath, writeTicks, seq, item);
        return item;
    }

    public List<LocalTrackItem> GetRegisteredLocalTracks()
    {
        var validEntries = new List<RegisteredLocalEntry>();
        foreach (var kv in _localTracks)
        {
            if (File.Exists(kv.Value.FullPath))
            {
                validEntries.Add(kv.Value);
            }
            else
            {
                _localTracks.TryRemove(kv.Key, out _);
                _localFiles.TryRemove(kv.Key, out _);
            }
        }
        validEntries.Sort((a, b) => a.OrderSeq.CompareTo(b.OrderSeq));

        var result = new List<LocalTrackItem>(validEntries.Count);
        foreach (var entry in validEntries)
        {
            result.Add(entry.Track);
        }
        return result;
    }

    public long GetCacheBytes()
    {
        lock (_imgCacheLock) return _imgCacheBytes;
    }

    public long ClearCache()
    {
        lock (_imgCacheLock)
        {
            long prev = _imgCacheBytes;
            _imgMap.Clear();
            _imgLru.Clear();
            _imgCacheBytes = 0;
            return prev;
        }
    }

    private (bool Allowed, string CorsOrigin) EvaluateOrigin(Dictionary<string, string> headers)
    {
        string localIpOrigin = $"http://127.0.0.1:{Port}";
        string localhostOrigin = $"http://localhost:{Port}";

        if (!headers.TryGetValue("Origin", out var rawOrigin) || string.IsNullOrWhiteSpace(rawOrigin))
        {
            return (true, localIpOrigin);
        }

        var origin = rawOrigin.Trim().TrimEnd('/');
        if (origin.Equals(localIpOrigin, StringComparison.OrdinalIgnoreCase))
        {
            return (true, localIpOrigin);
        }
        if (origin.Equals(localhostOrigin, StringComparison.OrdinalIgnoreCase))
        {
            return (true, localhostOrigin);
        }
        if (origin.Equals("null", StringComparison.OrdinalIgnoreCase))
        {
            return (true, localIpOrigin);
        }
        return (false, localIpOrigin);
    }

    private async Task AcceptLoopAsync()
    {
        while (!_cts.IsCancellationRequested)
        {
            try
            {
                var client = await _listener.AcceptTcpClientAsync(_cts.Token).ConfigureAwait(false);
                client.NoDelay = true;
                _ = Task.Run(() => HandleClientAsync(client));
            }
            catch (OperationCanceledException)
            {
                break;
            }
            catch
            {
            }
        }
    }

    private async Task HandleClientAsync(TcpClient client)
    {
        using (client)
        {
            try
            {
                using var stream = client.GetStream();
                stream.ReadTimeout = 15000;
                stream.WriteTimeout = 30000;

                var req = await ReadHttpRequestAsync(stream, _cts.Token).ConfigureAwait(false);
                if (req == null) return;

                var (path, query) = SplitPathQuery(req.RawTarget);
                var (originAllowed, corsOrigin) = EvaluateOrigin(req.Headers);

                // Cross-site local port protection against external webpage CSRF / SSRF
                if (!originAllowed && (path.StartsWith("/__win/", StringComparison.OrdinalIgnoreCase) || path.Equals("/__win", StringComparison.OrdinalIgnoreCase)))
                {
                    await WriteResponseAsync(stream, 403, "Forbidden", "text/plain; charset=utf-8",
                        "Forbidden"u8.ToArray(), corsOrigin, headOnly: req.Method == "HEAD").ConfigureAwait(false);
                    return;
                }

                if (req.Method == "OPTIONS")
                {
                    await WriteResponseAsync(stream, 204, "No Content", "text/plain; charset=utf-8",
                        Array.Empty<byte>(), corsOrigin).ConfigureAwait(false);
                    return;
                }

                bool isHead = req.Method == "HEAD";
                bool isGetOrHead = req.Method == "GET" || isHead;

                if (isGetOrHead && (path == "/" || path == "/index.html" || path == "/liquid_glass_music_player.html"))
                {
                    await WriteResponseAsync(stream, 200, "OK", "text/html; charset=utf-8", _cachedHtmlBytes,
                        corsOrigin, "Accept-Ranges: bytes\r\nCache-Control: no-store, must-revalidate\r\n", headOnly: isHead).ConfigureAwait(false);
                    return;
                }

                if (isGetOrHead && path == "/favicon.ico")
                {
                    await WriteResponseAsync(stream, 200, "OK", "image/x-icon", _cachedFaviconBytes,
                        corsOrigin, "Accept-Ranges: bytes\r\nCache-Control: public, max-age=86400\r\n", headOnly: isHead).ConfigureAwait(false);
                    return;
                }

                if (req.Method == "POST" && path == "/__win/ncm_api")
                {
                    await HandleNcmApiAsync(stream, req.Body, corsOrigin).ConfigureAwait(false);
                    return;
                }

                if (req.Method == "POST" && path == "/__win/http_proxy")
                {
                    await HandleHttpProxyAsync(stream, req.Body, corsOrigin).ConfigureAwait(false);
                    return;
                }

                if (isGetOrHead && path == "/__win/img")
                {
                    await HandleImageProxyAsync(stream, query, corsOrigin, isHead).ConfigureAwait(false);
                    return;
                }

                if (isGetOrHead && path == "/__win/stream")
                {
                    await HandleStreamProxyAsync(stream, query, req.Headers, corsOrigin, isHead).ConfigureAwait(false);
                    return;
                }

                if (isGetOrHead && path == "/__win/local")
                {
                    await HandleLocalFileAsync(stream, query, req.Headers, corsOrigin, isHead).ConfigureAwait(false);
                    return;
                }

                if (isGetOrHead && path == "/__win/local_cover")
                {
                    await HandleLocalCoverAsync(stream, query, corsOrigin, isHead).ConfigureAwait(false);
                    return;
                }

                if (isGetOrHead && path == "/__win/local_library")
                {
                    var tracks = GetRegisteredLocalTracks();
                    var payload = JsonSerializer.SerializeToUtf8Bytes(new { ok = true, tracks });
                    await WriteResponseAsync(stream, 200, "OK", "application/json; charset=utf-8",
                        payload, corsOrigin, headOnly: isHead).ConfigureAwait(false);
                    return;
                }

                if (isGetOrHead && path == "/__win/cache_stat")
                {
                    var json = Encoding.UTF8.GetBytes($"{{\"bytes\":{GetCacheBytes()}}}");
                    await WriteResponseAsync(stream, 200, "OK", "application/json; charset=utf-8",
                        json, corsOrigin, headOnly: isHead).ConfigureAwait(false);
                    return;
                }

                if (req.Method == "POST" && path == "/__win/cache_clear")
                {
                    var freed = ClearCache();
                    var json = Encoding.UTF8.GetBytes($"{{\"freed\":{freed}}}");
                    await WriteResponseAsync(stream, 200, "OK", "application/json; charset=utf-8",
                        json, corsOrigin).ConfigureAwait(false);
                    return;
                }

                await WriteResponseAsync(stream, 404, "Not Found", "text/plain; charset=utf-8",
                    "Not Found"u8.ToArray(), corsOrigin, headOnly: isHead).ConfigureAwait(false);
            }
            catch
            {
            }
        }
    }

    private sealed class SimpleHttpRequest
    {
        public string Method { get; init; } = "GET";
        public string RawTarget { get; init; } = "/";
        public Dictionary<string, string> Headers { get; init; } = new(StringComparer.OrdinalIgnoreCase);
        public byte[] Body { get; init; } = Array.Empty<byte>();
    }

    private static async Task<SimpleHttpRequest?> ReadHttpRequestAsync(NetworkStream stream, CancellationToken ct)
    {
        var headerBuf = new MemoryStream();
        var temp = new byte[4096];
        int headerEnd = -1;

        while (headerBuf.Length < 65536)
        {
            int n = await stream.ReadAsync(temp.AsMemory(0, temp.Length), ct).ConfigureAwait(false);
            if (n <= 0) return null;
            headerBuf.Write(temp, 0, n);
            var arr = headerBuf.GetBuffer();
            int len = (int)headerBuf.Length;
            for (int i = Math.Max(0, len - n - 3); i <= len - 4; i++)
            {
                if (arr[i] == '\r' && arr[i + 1] == '\n' && arr[i + 2] == '\r' && arr[i + 3] == '\n')
                {
                    headerEnd = i;
                    break;
                }
            }
            if (headerEnd >= 0) break;
        }
        if (headerEnd < 0) return null;

        var rawArr = headerBuf.GetBuffer();
        var headerText = Encoding.UTF8.GetString(rawArr, 0, headerEnd);
        var lines = headerText.Split("\r\n");
        if (lines.Length == 0) return null;

        var parts = lines[0].Split(' ', 3);
        if (parts.Length < 2) return null;

        var headers = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        for (int i = 1; i < lines.Length; i++)
        {
            int colon = lines[i].IndexOf(':');
            if (colon > 0)
            {
                var k = lines[i][..colon].Trim();
                var v = lines[i][(colon + 1)..].Trim();
                headers[k] = v;
            }
        }

        int contentLen = 0;
        if (headers.TryGetValue("Content-Length", out var clStr))
        {
            int.TryParse(clStr, out contentLen);
        }

        int bodyStart = headerEnd + 4;
        int alreadyRead = (int)headerBuf.Length - bodyStart;
        byte[] body = Array.Empty<byte>();

        if (contentLen > 0 && contentLen <= 20 * 1024 * 1024)
        {
            body = new byte[contentLen];
            int copied = Math.Min(alreadyRead, contentLen);
            if (copied > 0)
            {
                Buffer.BlockCopy(rawArr, bodyStart, body, 0, copied);
            }
            int offset = copied;
            while (offset < contentLen)
            {
                int n = await stream.ReadAsync(body.AsMemory(offset, contentLen - offset), ct).ConfigureAwait(false);
                if (n <= 0) break;
                offset += n;
            }
        }

        return new SimpleHttpRequest
        {
            Method = parts[0].ToUpperInvariant(),
            RawTarget = parts[1],
            Headers = headers,
            Body = body
        };
    }

    private static (string Path, Dictionary<string, string> Query) SplitPathQuery(string rawTarget)
    {
        var query = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        int qIdx = rawTarget.IndexOf('?');
        if (qIdx < 0) return (rawTarget, query);
        string path = rawTarget[..qIdx];
        string qs = rawTarget[(qIdx + 1)..];
        foreach (var pair in qs.Split('&', StringSplitOptions.RemoveEmptyEntries))
        {
            int eq = pair.IndexOf('=');
            if (eq > 0)
            {
                var k = Uri.UnescapeDataString(pair[..eq].Replace('+', ' '));
                var v = Uri.UnescapeDataString(pair[(eq + 1)..].Replace('+', ' '));
                query[k] = v;
            }
        }
        return (path, query);
    }

    private static async Task WriteResponseAsync(
        Stream stream,
        int statusCode,
        string reason,
        string contentType,
        byte[] body,
        string corsOrigin,
        string? extraHeaders = null,
        bool headOnly = false)
    {
        var sb = new StringBuilder();
        sb.Append($"HTTP/1.1 {statusCode} {reason}\r\n");
        sb.Append($"Content-Type: {contentType}\r\n");
        sb.Append($"Content-Length: {body.Length}\r\n");
        sb.Append($"Access-Control-Allow-Origin: {corsOrigin}\r\n");
        sb.Append("Access-Control-Allow-Methods: GET, HEAD, POST, OPTIONS\r\n");
        sb.Append("Access-Control-Allow-Headers: *\r\n");
        sb.Append("Vary: Origin\r\n");
        if (string.IsNullOrEmpty(extraHeaders))
        {
            sb.Append("Cache-Control: no-store, must-revalidate\r\n");
        }
        else
        {
            sb.Append(extraHeaders);
        }
        sb.Append("Connection: close\r\n\r\n");

        var hdrBytes = Encoding.UTF8.GetBytes(sb.ToString());
        await stream.WriteAsync(hdrBytes).ConfigureAwait(false);
        if (!headOnly && body.Length > 0)
        {
            await stream.WriteAsync(body).ConfigureAwait(false);
        }
        await stream.FlushAsync().ConfigureAwait(false);
    }

    private async Task HandleNcmApiAsync(Stream outStream, byte[] body, string corsOrigin)
    {
        try
        {
            using var doc = JsonDocument.Parse(body.Length > 0 ? body : "{}"u8.ToArray());
            var root = doc.RootElement;
            string path = root.TryGetProperty("path", out var pEl) ? pEl.GetString() ?? "" : "";
            string formParams = root.TryGetProperty("params", out var prEl) ? prEl.GetString() ?? "" : "";
            string cookie = root.TryGetProperty("cookie", out var ckEl) ? ckEl.GetString() ?? "" : "";

            if (!path.StartsWith('/'))
            {
                await WriteResponseAsync(outStream, 200, "OK", "application/json; charset=utf-8", "{}"u8.ToArray(), corsOrigin).ConfigureAwait(false);
                return;
            }

            using var req = new HttpRequestMessage(HttpMethod.Post, "https://music.163.com" + path);
            req.Content = new StringContent(formParams, Encoding.UTF8, "application/x-www-form-urlencoded");
            req.Headers.TryAddWithoutValidation("Referer", "https://music.163.com/");
            req.Headers.TryAddWithoutValidation("Origin", "https://music.163.com");
            req.Headers.TryAddWithoutValidation("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/126.0.0.0 Safari/537.36");
            req.Headers.TryAddWithoutValidation("Cookie", "os=pc; appver=2.10.13; " + cookie);

            using var resp = await _redirectClient.SendAsync(req, _cts.Token).ConfigureAwait(false);
            var bytes = await resp.Content.ReadAsByteArrayAsync(_cts.Token).ConfigureAwait(false);
            if (bytes.Length == 0) bytes = "{}"u8.ToArray();
            await WriteResponseAsync(outStream, 200, "OK", "application/json; charset=utf-8", bytes, corsOrigin).ConfigureAwait(false);
        }
        catch
        {
            await WriteResponseAsync(outStream, 200, "OK", "application/json; charset=utf-8", "{}"u8.ToArray(), corsOrigin).ConfigureAwait(false);
        }
    }

    private async Task HandleHttpProxyAsync(Stream outStream, byte[] body, string corsOrigin)
    {
        try
        {
            using var doc = JsonDocument.Parse(body.Length > 0 ? body : "{}"u8.ToArray());
            var root = doc.RootElement;
            string url = root.TryGetProperty("url", out var uEl) ? uEl.GetString() ?? "" : "";
            string method = root.TryGetProperty("method", out var mEl) ? (mEl.GetString() ?? "GET").ToUpperInvariant() : "GET";
            string headersJson = root.TryGetProperty("headersJson", out var hEl) ? hEl.GetString() ?? "{}" : "{}";
            string reqBody = root.TryGetProperty("body", out var bEl) ? bEl.GetString() ?? "" : "";
            bool follow = !root.TryGetProperty("followRedirects", out var fEl) || fEl.ValueKind != JsonValueKind.False;

            if (!url.StartsWith("http://", StringComparison.OrdinalIgnoreCase) &&
                !url.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
            {
                await WriteResponseAsync(outStream, 200, "OK", "application/json; charset=utf-8",
                    Encoding.UTF8.GetBytes("{\"ok\":false,\"error\":\"invalid_url\"}"), corsOrigin).ConfigureAwait(false);
                return;
            }

            using var req = new HttpRequestMessage(new HttpMethod(method), url);
            string? customContentType = null;
            bool hasCustomUa = false;

            try
            {
                using var hDoc = JsonDocument.Parse(headersJson);
                if (hDoc.RootElement.ValueKind == JsonValueKind.Object)
                {
                    foreach (var prop in hDoc.RootElement.EnumerateObject())
                    {
                        var val = prop.Value.ValueKind == JsonValueKind.String ? prop.Value.GetString() : prop.Value.ToString();
                        if (string.IsNullOrEmpty(prop.Name) || val == null) continue;
                        if (prop.Name.Equals("Content-Type", StringComparison.OrdinalIgnoreCase))
                        {
                            customContentType = val;
                        }
                        else if (prop.Name.Equals("User-Agent", StringComparison.OrdinalIgnoreCase))
                        {
                            hasCustomUa = true;
                            req.Headers.TryAddWithoutValidation(prop.Name, val);
                        }
                        else if (!prop.Name.Equals("Content-Length", StringComparison.OrdinalIgnoreCase) &&
                                 !prop.Name.Equals("Host", StringComparison.OrdinalIgnoreCase) &&
                                 !prop.Name.Equals("Accept-Encoding", StringComparison.OrdinalIgnoreCase))
                        {
                            req.Headers.TryAddWithoutValidation(prop.Name, val);
                        }
                    }
                }
            }
            catch
            {
            }

            if (!hasCustomUa)
            {
                req.Headers.TryAddWithoutValidation("User-Agent",
                    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/126.0.0.0 Safari/537.36");
            }

            if (method is "POST" or "PUT" or "PATCH")
            {
                var rawBytes = Encoding.UTF8.GetBytes(reqBody);
                var content = new ByteArrayContent(rawBytes);
                if (!string.IsNullOrEmpty(customContentType))
                {
                    content.Headers.TryAddWithoutValidation("Content-Type", customContentType);
                }
                else
                {
                    content.Headers.ContentType = new MediaTypeHeaderValue("application/x-www-form-urlencoded") { CharSet = "UTF-8" };
                }
                req.Content = content;
            }

            var client = follow ? _redirectClient : _noRedirectClient;
            using var resp = await client.SendAsync(req, _cts.Token).ConfigureAwait(false);
            var respBytes = await resp.Content.ReadAsByteArrayAsync(_cts.Token).ConfigureAwait(false);

            string ct = resp.Content.Headers.ContentType?.ToString() ?? "";
            string loc = resp.Headers.Location?.ToString() ?? "";
            var cookiePairs = new List<string>();
            if (resp.Headers.TryGetValues("Set-Cookie", out var setCookies))
            {
                foreach (var sc in setCookies)
                {
                    int semi = sc.IndexOf(';');
                    var part = (semi >= 0 ? sc[..semi] : sc).Trim();
                    if (!string.IsNullOrEmpty(part)) cookiePairs.Add(part);
                }
            }

            bool isBinary = IsBinaryPayload(respBytes, ct);
            var outObj = new Dictionary<string, object>
            {
                ["ok"] = true,
                ["status"] = (int)resp.StatusCode,
                ["location"] = loc,
                ["contentType"] = ct,
                ["setCookie"] = string.Join("; ", cookiePairs),
                ["isBinary"] = isBinary,
                ["base64"] = isBinary ? Convert.ToBase64String(respBytes) : "",
                ["body"] = isBinary ? "" : DecodeTextPayload(respBytes, ct)
            };

            var outBytes = JsonSerializer.SerializeToUtf8Bytes(outObj);
            await WriteResponseAsync(outStream, 200, "OK", "application/json; charset=utf-8", outBytes, corsOrigin).ConfigureAwait(false);
        }
        catch (Exception ex)
        {
            var errBytes = JsonSerializer.SerializeToUtf8Bytes(new { ok = false, error = ex.Message });
            await WriteResponseAsync(outStream, 200, "OK", "application/json; charset=utf-8", errBytes, corsOrigin).ConfigureAwait(false);
        }
    }

    private static string DecodeTextPayload(byte[] respBytes, string contentType)
    {
        if (respBytes.Length == 0) return "";
        var lowCt = (contentType ?? "").ToLowerInvariant();
        if (lowCt.Contains("gb18030") || lowCt.Contains("gbk") || lowCt.Contains("gb2312"))
        {
            return Gb18030Encoding.GetString(respBytes);
        }
        try
        {
            return StrictUtf8.GetString(respBytes);
        }
        catch
        {
            return Gb18030Encoding.GetString(respBytes);
        }
    }

    private static bool IsImageMagic(ReadOnlySpan<byte> data)
        => LocalAudioTagReader.SniffImageMime(data) != null;

    private static bool IsBinaryPayload(byte[] data, string contentType)
    {
        var ct = (contentType ?? "").ToLowerInvariant();
        if (ct.Contains("image/") || ct.Contains("audio/") || ct.Contains("video/") || ct.Contains("octet-stream")) return true;
        if (IsImageMagic(data)) return true; // PNG, JPEG, GIF, WebP (RIFF....WEBP)
        if (data.Length >= 4)
        {
            if (data[0] == (byte)'f' && data[1] == (byte)'L' && data[2] == (byte)'a' && data[3] == (byte)'C') return true; // FLAC
            if (data[0] == (byte)'O' && data[1] == (byte)'g' && data[2] == (byte)'g' && data[3] == (byte)'S') return true; // OGG
        }
        return false;
    }

    private static string InferReferer(string url)
    {
        var low = url.ToLowerInvariant();
        if (low.Contains("qq.com") || low.Contains("gtimg.cn")) return "https://y.qq.com/";
        if (low.Contains("kugou.com") || low.Contains("kgimg.com")) return "https://www.kugou.com/";
        return "https://music.163.com/";
    }

    private static string InferAudioMime(string? ct, string urlOrPath)
    {
        var cleanPath = urlOrPath.Split('?', '#')[0].ToLowerInvariant();
        if (cleanPath.EndsWith(".flac")) return "audio/flac";
        if (cleanPath.EndsWith(".m4a") || cleanPath.EndsWith(".mp4")) return "audio/mp4";
        if (cleanPath.EndsWith(".mp3")) return "audio/mpeg";
        if (cleanPath.EndsWith(".ogg") || cleanPath.EndsWith(".opus")) return "audio/ogg";
        if (cleanPath.EndsWith(".wav")) return "audio/wav";
        if (cleanPath.EndsWith(".aac")) return "audio/aac";
        if (cleanPath.EndsWith(".wma")) return "audio/x-ms-wma";
        if (!string.IsNullOrWhiteSpace(ct))
        {
            var main = ct.Split(';')[0].Trim().ToLowerInvariant();
            if (!string.IsNullOrEmpty(main) && !main.Contains("octet-stream") && !main.StartsWith("text/"))
            {
                return main;
            }
        }
        return "audio/mpeg";
    }

    private bool TryGetCachedImage(string cacheKey, out string contentType, out byte[] data)
    {
        lock (_imgCacheLock)
        {
            if (_imgMap.TryGetValue(cacheKey, out var node))
            {
                _imgLru.Remove(node);
                _imgLru.AddLast(node);
                contentType = node.Value.ContentType;
                data = node.Value.Data;
                return true;
            }
        }
        contentType = "";
        data = Array.Empty<byte>();
        return false;
    }

    private void PutCachedImage(string cacheKey, string contentType, byte[] data)
    {
        if (data.Length <= 32 || data.Length > ImgCacheMaxItemBytes) return;
        lock (_imgCacheLock)
        {
            if (_imgMap.TryGetValue(cacheKey, out var existing))
            {
                _imgLru.Remove(existing);
                _imgMap.Remove(cacheKey);
                _imgCacheBytes -= existing.Value.Data.Length;
            }

            var node = new LinkedListNode<(string Key, string ContentType, byte[] Data)>((cacheKey, contentType, data));
            _imgLru.AddLast(node);
            _imgMap[cacheKey] = node;
            _imgCacheBytes += data.Length;

            while ((_imgLru.Count > ImgCacheMaxItems || _imgCacheBytes > ImgCacheMaxTotalBytes) && _imgLru.First != null)
            {
                var oldest = _imgLru.First;
                _imgLru.RemoveFirst();
                _imgMap.Remove(oldest.Value.Key);
                _imgCacheBytes -= oldest.Value.Data.Length;
            }
            if (_imgCacheBytes < 0) _imgCacheBytes = 0;
        }
    }

    private async Task HandleImageProxyAsync(Stream outStream, Dictionary<string, string> query, string corsOrigin, bool isHead)
    {
        if (!query.TryGetValue("u", out var target) ||
            (!target.StartsWith("http://", StringComparison.OrdinalIgnoreCase) &&
             !target.StartsWith("https://", StringComparison.OrdinalIgnoreCase)))
        {
            await WriteResponseAsync(outStream, 403, "Forbidden", "text/plain; charset=utf-8",
                Array.Empty<byte>(), corsOrigin, headOnly: isHead).ConfigureAwait(false);
            return;
        }

        if (TryGetCachedImage(target, out var cachedCt, out var cachedData))
        {
            await WriteResponseAsync(outStream, 200, "OK", cachedCt, cachedData, corsOrigin,
                "Accept-Ranges: bytes\r\nCache-Control: public, max-age=3600\r\n", headOnly: isHead).ConfigureAwait(false);
            return;
        }

        try
        {
            using var req = new HttpRequestMessage(HttpMethod.Get, target);
            req.Headers.TryAddWithoutValidation("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/126.0.0.0 Safari/537.36");
            req.Headers.TryAddWithoutValidation("Referer", InferReferer(target));

            using var resp = await _redirectClient.SendAsync(req, _cts.Token).ConfigureAwait(false);
            if (!resp.IsSuccessStatusCode)
            {
                int errCode = (int)resp.StatusCode;
                if (errCode < 400 || errCode > 599) errCode = 502;
                string errReason = resp.ReasonPhrase ?? "Bad Gateway";
                await WriteResponseAsync(outStream, errCode, errReason, "text/plain; charset=utf-8",
                    Array.Empty<byte>(), corsOrigin, headOnly: isHead).ConfigureAwait(false);
                return;
            }

            var rawCt = (resp.Content.Headers.ContentType?.MediaType ?? "").Trim();
            var data = await resp.Content.ReadAsByteArrayAsync(_cts.Token).ConfigureAwait(false);
            var sniffedMime = LocalAudioTagReader.SniffImageMime(data);
            bool validImage = data.Length > 32 &&
                              (rawCt.StartsWith("image/", StringComparison.OrdinalIgnoreCase) || sniffedMime != null);

            if (!validImage)
            {
                await WriteResponseAsync(outStream, 502, "Bad Gateway", "text/plain; charset=utf-8",
                    Array.Empty<byte>(), corsOrigin, headOnly: isHead).ConfigureAwait(false);
                return;
            }

            string finalCt = sniffedMime ?? (rawCt.StartsWith("image/", StringComparison.OrdinalIgnoreCase) ? rawCt : "image/jpeg");
            PutCachedImage(target, finalCt, data);

            await WriteResponseAsync(outStream, 200, "OK", finalCt, data, corsOrigin,
                "Accept-Ranges: bytes\r\nCache-Control: public, max-age=3600\r\n", headOnly: isHead).ConfigureAwait(false);
        }
        catch
        {
            await WriteResponseAsync(outStream, 502, "Bad Gateway", "text/plain; charset=utf-8",
                Array.Empty<byte>(), corsOrigin, headOnly: isHead).ConfigureAwait(false);
        }
    }

    private async Task HandleLocalCoverAsync(Stream outStream, Dictionary<string, string> query, string corsOrigin, bool isHead)
    {
        if (!query.TryGetValue("id", out var id) || !_localFiles.TryGetValue(id, out var fullPath) || !File.Exists(fullPath))
        {
            await WriteResponseAsync(outStream, 404, "Not Found", "text/plain; charset=utf-8",
                Array.Empty<byte>(), corsOrigin, headOnly: isHead).ConfigureAwait(false);
            return;
        }

        string cacheKey = "local_cover:" + id;
        if (TryGetCachedImage(cacheKey, out var cachedCt, out var cachedData))
        {
            await WriteResponseAsync(outStream, 200, "OK", cachedCt, cachedData, corsOrigin,
                "Accept-Ranges: bytes\r\nCache-Control: public, max-age=86400\r\n", headOnly: isHead).ConfigureAwait(false);
            return;
        }

        var extracted = LocalAudioTagReader.ExtractEmbeddedCover(fullPath);
        if (extracted == null || extracted.Value.Data.Length <= 32)
        {
            await WriteResponseAsync(outStream, 404, "Not Found", "text/plain; charset=utf-8",
                Array.Empty<byte>(), corsOrigin, headOnly: isHead).ConfigureAwait(false);
            return;
        }

        PutCachedImage(cacheKey, extracted.Value.ContentType, extracted.Value.Data);
        await WriteResponseAsync(outStream, 200, "OK", extracted.Value.ContentType, extracted.Value.Data, corsOrigin,
            "Accept-Ranges: bytes\r\nCache-Control: public, max-age=86400\r\n", headOnly: isHead).ConfigureAwait(false);
    }

    private async Task HandleStreamProxyAsync(
        Stream outStream,
        Dictionary<string, string> query,
        Dictionary<string, string> reqHeaders,
        string corsOrigin,
        bool isHead)
    {
        if (!query.TryGetValue("u", out var target) ||
            (!target.StartsWith("http://", StringComparison.OrdinalIgnoreCase) &&
             !target.StartsWith("https://", StringComparison.OrdinalIgnoreCase)))
        {
            await WriteResponseAsync(outStream, 403, "Forbidden", "text/plain; charset=utf-8",
                Array.Empty<byte>(), corsOrigin, headOnly: isHead).ConfigureAwait(false);
            return;
        }

        bool headersSent = false;
        try
        {
            using var headerCts = CancellationTokenSource.CreateLinkedTokenSource(_cts.Token);
            headerCts.CancelAfter(TimeSpan.FromSeconds(20));

            HttpResponseMessage? resp = null;
            try
            {
                if (isHead)
                {
                    using var headReq = BuildUpstreamAudioRequest(HttpMethod.Head, target, reqHeaders);
                    resp = await _streamClient.SendAsync(headReq, HttpCompletionOption.ResponseHeadersRead, headerCts.Token).ConfigureAwait(false);
                    if ((int)resp.StatusCode is 405 or 400 or 501)
                    {
                        resp.Dispose();
                        resp = null;
                    }
                }

                if (resp == null)
                {
                    using var getReq = BuildUpstreamAudioRequest(HttpMethod.Get, target, reqHeaders);
                    resp = await _streamClient.SendAsync(getReq, HttpCompletionOption.ResponseHeadersRead, headerCts.Token).ConfigureAwait(false);
                }

                var mime = InferAudioMime(resp.Content.Headers.ContentType?.ToString(), target);
                int code = (int)resp.StatusCode;
                string reason = resp.ReasonPhrase ?? (code == 206 ? "Partial Content" : "OK");

                var sb = new StringBuilder();
                sb.Append($"HTTP/1.1 {code} {reason}\r\n");
                sb.Append($"Content-Type: {mime}\r\n");
                sb.Append("Accept-Ranges: bytes\r\n");
                sb.Append($"Access-Control-Allow-Origin: {corsOrigin}\r\n");
                sb.Append("Vary: Origin\r\n");
                if (resp.Content.Headers.ContentRange != null)
                {
                    sb.Append($"Content-Range: {resp.Content.Headers.ContentRange}\r\n");
                }
                if (resp.Content.Headers.ContentLength.HasValue)
                {
                    sb.Append($"Content-Length: {resp.Content.Headers.ContentLength.Value}\r\n");
                }
                sb.Append("Connection: close\r\n\r\n");

                await outStream.WriteAsync(Encoding.UTF8.GetBytes(sb.ToString()), _cts.Token).ConfigureAwait(false);
                headersSent = true;

                if (!isHead)
                {
                    using var upStream = await resp.Content.ReadAsStreamAsync(_cts.Token).ConfigureAwait(false);
                    await upStream.CopyToAsync(outStream, 32768, _cts.Token).ConfigureAwait(false);
                }
                await outStream.FlushAsync(_cts.Token).ConfigureAwait(false);
            }
            finally
            {
                resp?.Dispose();
            }
        }
        catch
        {
            if (!headersSent)
            {
                try
                {
                    await WriteResponseAsync(outStream, 504, "Gateway Timeout", "text/plain; charset=utf-8",
                        Array.Empty<byte>(), corsOrigin, headOnly: isHead).ConfigureAwait(false);
                }
                catch
                {
                }
            }
        }
    }

    private static HttpRequestMessage BuildUpstreamAudioRequest(HttpMethod method, string target, Dictionary<string, string> reqHeaders)
    {
        var req = new HttpRequestMessage(method, target);
        req.Headers.TryAddWithoutValidation("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/126.0.0.0 Safari/537.36");
        req.Headers.TryAddWithoutValidation("Referer", InferReferer(target));
        req.Headers.TryAddWithoutValidation("Accept-Encoding", "identity");
        if (reqHeaders.TryGetValue("Range", out var rangeVal) && !string.IsNullOrEmpty(rangeVal))
        {
            req.Headers.TryAddWithoutValidation("Range", rangeVal);
        }
        return req;
    }

    private async Task HandleLocalFileAsync(
        Stream outStream,
        Dictionary<string, string> query,
        Dictionary<string, string> reqHeaders,
        string corsOrigin,
        bool isHead)
    {
        if (!query.TryGetValue("id", out var id) || !_localFiles.TryGetValue(id, out var fullPath) || !File.Exists(fullPath))
        {
            await WriteResponseAsync(outStream, 404, "Not Found", "text/plain; charset=utf-8",
                Array.Empty<byte>(), corsOrigin, headOnly: isHead).ConfigureAwait(false);
            return;
        }

        try
        {
            var fi = new FileInfo(fullPath);
            long totalLen = fi.Length;
            var mime = InferAudioMime(null, fullPath);
            bool hasRange = reqHeaders.TryGetValue("Range", out var rangeVal) &&
                            !string.IsNullOrWhiteSpace(rangeVal) &&
                            rangeVal.StartsWith("bytes=", StringComparison.OrdinalIgnoreCase);

            if (totalLen <= 0)
            {
                if (hasRange)
                {
                    await WriteRangeNotSatisfiableAsync(outStream, 0, corsOrigin).ConfigureAwait(false);
                    return;
                }
                await WriteResponseAsync(outStream, 200, "OK", mime, Array.Empty<byte>(), corsOrigin,
                    "Accept-Ranges: bytes\r\nCache-Control: no-store\r\n", headOnly: isHead).ConfigureAwait(false);
                return;
            }

            long start = 0;
            long end = totalLen - 1;
            bool isPartial = false;

            if (hasRange && rangeVal != null)
            {
                var spec = rangeVal[6..].Split(',')[0].Trim();
                int dash = spec.IndexOf('-');
                if (dash < 0)
                {
                    await WriteRangeNotSatisfiableAsync(outStream, totalLen, corsOrigin).ConfigureAwait(false);
                    return;
                }

                string left = spec[..dash].Trim();
                string right = spec[(dash + 1)..].Trim();

                if (left.Length == 0 && right.Length == 0)
                {
                    await WriteRangeNotSatisfiableAsync(outStream, totalLen, corsOrigin).ConfigureAwait(false);
                    return;
                }

                if (left.Length == 0)
                {
                    // Suffix byte-range-spec: bytes=-suffixLen (essential for MP4/M4A trailing moov seeking)
                    if (!long.TryParse(right, out long suffixLen) || suffixLen <= 0)
                    {
                        await WriteRangeNotSatisfiableAsync(outStream, totalLen, corsOrigin).ConfigureAwait(false);
                        return;
                    }
                    start = suffixLen >= totalLen ? 0 : totalLen - suffixLen;
                    end = totalLen - 1;
                    isPartial = true;
                }
                else if (right.Length == 0)
                {
                    // Open-ended range: bytes=start-
                    if (!long.TryParse(left, out long s) || s < 0 || s >= totalLen)
                    {
                        await WriteRangeNotSatisfiableAsync(outStream, totalLen, corsOrigin).ConfigureAwait(false);
                        return;
                    }
                    start = s;
                    end = totalLen - 1;
                    isPartial = true;
                }
                else
                {
                    // Bounded range: bytes=start-end
                    if (!long.TryParse(left, out long s) || !long.TryParse(right, out long e) ||
                        s < 0 || e < s || s >= totalLen)
                    {
                        await WriteRangeNotSatisfiableAsync(outStream, totalLen, corsOrigin).ConfigureAwait(false);
                        return;
                    }
                    start = s;
                    end = Math.Min(e, totalLen - 1);
                    isPartial = true;
                }
            }

            long sendLen = end - start + 1;

            var sb = new StringBuilder();
            sb.Append(isPartial ? "HTTP/1.1 206 Partial Content\r\n" : "HTTP/1.1 200 OK\r\n");
            sb.Append($"Content-Type: {mime}\r\n");
            sb.Append("Accept-Ranges: bytes\r\n");
            sb.Append($"Access-Control-Allow-Origin: {corsOrigin}\r\n");
            sb.Append("Vary: Origin\r\n");
            if (isPartial)
            {
                sb.Append($"Content-Range: bytes {start}-{end}/{totalLen}\r\n");
            }
            sb.Append($"Content-Length: {sendLen}\r\n");
            sb.Append("Connection: close\r\n\r\n");
            await outStream.WriteAsync(Encoding.UTF8.GetBytes(sb.ToString()), _cts.Token).ConfigureAwait(false);

            if (!isHead && sendLen > 0)
            {
                using var fs = new FileStream(fullPath, FileMode.Open, FileAccess.Read, FileShare.ReadWrite, 65536, true);
                fs.Seek(start, SeekOrigin.Begin);
                var buf = new byte[65536];
                long remaining = sendLen;
                while (remaining > 0)
                {
                    int toRead = (int)Math.Min(buf.Length, remaining);
                    int n = await fs.ReadAsync(buf.AsMemory(0, toRead), _cts.Token).ConfigureAwait(false);
                    if (n <= 0) break;
                    await outStream.WriteAsync(buf.AsMemory(0, n), _cts.Token).ConfigureAwait(false);
                    remaining -= n;
                }
            }
            await outStream.FlushAsync(_cts.Token).ConfigureAwait(false);
        }
        catch
        {
        }
    }

    private static async Task WriteRangeNotSatisfiableAsync(Stream outStream, long totalLen, string corsOrigin)
    {
        var sb = new StringBuilder();
        sb.Append("HTTP/1.1 416 Range Not Satisfiable\r\n");
        sb.Append("Content-Type: text/plain; charset=utf-8\r\n");
        sb.Append("Accept-Ranges: bytes\r\n");
        sb.Append($"Content-Range: bytes */{totalLen}\r\n");
        sb.Append($"Access-Control-Allow-Origin: {corsOrigin}\r\n");
        sb.Append("Vary: Origin\r\n");
        sb.Append("Content-Length: 0\r\n");
        sb.Append("Connection: close\r\n\r\n");
        await outStream.WriteAsync(Encoding.UTF8.GetBytes(sb.ToString())).ConfigureAwait(false);
        await outStream.FlushAsync().ConfigureAwait(false);
    }

    public void Dispose()
    {
        try { _cts.Cancel(); } catch { }
        try { _listener.Stop(); } catch { }
        _redirectClient.Dispose();
        _noRedirectClient.Dispose();
        _streamClient.Dispose();
        _cts.Dispose();
    }
}
