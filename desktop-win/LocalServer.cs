using System.Collections.Concurrent;
using System.Net;
using System.Net.Http.Headers;
using System.Net.Sockets;
using System.Reflection;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;

namespace LGMP.Desktop;

public sealed class LocalServer : IDisposable
{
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
    private const long ImgCacheMaxItemBytes = 4 * 1024 * 1024;

    private readonly ConcurrentDictionary<string, string> _localFiles = new();
    private readonly byte[] _cachedHtmlBytes;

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

    private static byte[] BuildPatchedHtml()
    {
        string html = ReadEmbeddedText("LGMP.liquid_glass_music_player.html");
        string css = ReadEmbeddedText("LGMP.desktop_polish.css");
        string js = ReadEmbeddedText("LGMP.desktop_bridge.js");

        // 1. Inject desktop bridge script right after <head> so window.AndroidBridge & image proxy hook exist before app JS runs
        string jsInject = $"<head>\n<script id=\"lgmp-desktop-bridge\">\n{js}\n</script>";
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

    public string RegisterLocalFile(string fullPath)
    {
        var hash = Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(fullPath.ToLowerInvariant())))[..16];
        _localFiles[hash] = fullPath;
        return $"{BaseUrl}/__win/local?id={hash}";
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

                if (req.Method == "OPTIONS")
                {
                    await WriteResponseAsync(stream, 204, "No Content", "text/plain", Array.Empty<byte>()).ConfigureAwait(false);
                    return;
                }

                var (path, query) = SplitPathQuery(req.RawTarget);

                if (req.Method == "GET" && (path == "/" || path == "/index.html" || path == "/liquid_glass_music_player.html"))
                {
                    await WriteResponseAsync(stream, 200, "OK", "text/html; charset=utf-8", _cachedHtmlBytes).ConfigureAwait(false);
                    return;
                }

                if (req.Method == "POST" && path == "/__win/ncm_api")
                {
                    await HandleNcmApiAsync(stream, req.Body).ConfigureAwait(false);
                    return;
                }

                if (req.Method == "POST" && path == "/__win/http_proxy")
                {
                    await HandleHttpProxyAsync(stream, req.Body).ConfigureAwait(false);
                    return;
                }

                if (req.Method == "GET" && path == "/__win/img")
                {
                    await HandleImageProxyAsync(stream, query).ConfigureAwait(false);
                    return;
                }

                if (req.Method == "GET" && path == "/__win/stream")
                {
                    await HandleStreamProxyAsync(stream, query, req.Headers).ConfigureAwait(false);
                    return;
                }

                if (req.Method == "GET" && path == "/__win/local")
                {
                    await HandleLocalFileAsync(stream, query, req.Headers).ConfigureAwait(false);
                    return;
                }

                if (req.Method == "GET" && path == "/__win/cache_stat")
                {
                    var json = Encoding.UTF8.GetBytes($"{{\"bytes\":{GetCacheBytes()}}}");
                    await WriteResponseAsync(stream, 200, "OK", "application/json; charset=utf-8", json).ConfigureAwait(false);
                    return;
                }

                if (req.Method == "POST" && path == "/__win/cache_clear")
                {
                    var freed = ClearCache();
                    var json = Encoding.UTF8.GetBytes($"{{\"freed\":{freed}}}");
                    await WriteResponseAsync(stream, 200, "OK", "application/json; charset=utf-8", json).ConfigureAwait(false);
                    return;
                }

                await WriteResponseAsync(stream, 404, "Not Found", "text/plain; charset=utf-8", Encoding.UTF8.GetBytes("Not Found")).ConfigureAwait(false);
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
        var headerText = Encoding.ASCII.GetString(rawArr, 0, headerEnd);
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
        string? extraHeaders = null)
    {
        var sb = new StringBuilder();
        sb.Append($"HTTP/1.1 {statusCode} {reason}\r\n");
        sb.Append($"Content-Type: {contentType}\r\n");
        sb.Append($"Content-Length: {body.Length}\r\n");
        sb.Append("Access-Control-Allow-Origin: *\r\n");
        sb.Append("Access-Control-Allow-Methods: GET, POST, OPTIONS\r\n");
        sb.Append("Access-Control-Allow-Headers: *\r\n");
        if (string.IsNullOrEmpty(extraHeaders))
        {
            sb.Append("Cache-Control: no-store, must-revalidate\r\n");
        }
        else
        {
            sb.Append(extraHeaders);
        }
        sb.Append("Connection: close\r\n\r\n");

        var hdrBytes = Encoding.ASCII.GetBytes(sb.ToString());
        await stream.WriteAsync(hdrBytes).ConfigureAwait(false);
        if (body.Length > 0)
        {
            await stream.WriteAsync(body).ConfigureAwait(false);
        }
        await stream.FlushAsync().ConfigureAwait(false);
    }

    private async Task HandleNcmApiAsync(Stream outStream, byte[] body)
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
                await WriteResponseAsync(outStream, 200, "OK", "application/json; charset=utf-8", "{}"u8.ToArray()).ConfigureAwait(false);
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
            await WriteResponseAsync(outStream, 200, "OK", "application/json; charset=utf-8", bytes).ConfigureAwait(false);
        }
        catch
        {
            await WriteResponseAsync(outStream, 200, "OK", "application/json; charset=utf-8", "{}"u8.ToArray()).ConfigureAwait(false);
        }
    }

    private async Task HandleHttpProxyAsync(Stream outStream, byte[] body)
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
                    Encoding.UTF8.GetBytes("{\"ok\":false,\"error\":\"invalid_url\"}")).ConfigureAwait(false);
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
                ["body"] = isBinary ? "" : Encoding.UTF8.GetString(respBytes)
            };

            var outBytes = JsonSerializer.SerializeToUtf8Bytes(outObj);
            await WriteResponseAsync(outStream, 200, "OK", "application/json; charset=utf-8", outBytes).ConfigureAwait(false);
        }
        catch (Exception ex)
        {
            var errBytes = JsonSerializer.SerializeToUtf8Bytes(new { ok = false, error = ex.Message });
            await WriteResponseAsync(outStream, 200, "OK", "application/json; charset=utf-8", errBytes).ConfigureAwait(false);
        }
    }

    private static bool IsBinaryPayload(byte[] data, string contentType)
    {
        var ct = (contentType ?? "").ToLowerInvariant();
        if (ct.Contains("image/") || ct.Contains("audio/") || ct.Contains("octet-stream")) return true;
        if (data.Length >= 4)
        {
            if (data[0] == 0x89 && data[1] == 0x50 && data[2] == 0x4E && data[3] == 0x47) return true; // PNG
            if (data[0] == 0xFF && data[1] == 0xD8 && data[2] == 0xFF) return true; // JPEG
            if (data[0] == 0x47 && data[1] == 0x49 && data[2] == 0x46 && data[3] == 0x38) return true; // GIF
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

    private async Task HandleImageProxyAsync(Stream outStream, Dictionary<string, string> query)
    {
        if (!query.TryGetValue("u", out var target) ||
            (!target.StartsWith("http://", StringComparison.OrdinalIgnoreCase) &&
             !target.StartsWith("https://", StringComparison.OrdinalIgnoreCase)))
        {
            await WriteResponseAsync(outStream, 403, "Forbidden", "text/plain", Array.Empty<byte>()).ConfigureAwait(false);
            return;
        }

        string? cachedCt = null;
        byte[]? cachedData = null;
        lock (_imgCacheLock)
        {
            if (_imgMap.TryGetValue(target, out var node))
            {
                _imgLru.Remove(node);
                _imgLru.AddLast(node);
                cachedCt = node.Value.ContentType;
                cachedData = node.Value.Data;
            }
        }
        if (cachedData != null && cachedCt != null)
        {
            await WriteResponseAsync(outStream, 200, "OK", cachedCt, cachedData, "Cache-Control: public, max-age=3600\r\n").ConfigureAwait(false);
            return;
        }

        try
        {
            using var req = new HttpRequestMessage(HttpMethod.Get, target);
            req.Headers.TryAddWithoutValidation("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/126.0.0.0 Safari/537.36");
            req.Headers.TryAddWithoutValidation("Referer", InferReferer(target));

            using var resp = await _redirectClient.SendAsync(req, _cts.Token).ConfigureAwait(false);
            var ct = resp.Content.Headers.ContentType?.MediaType ?? "image/jpeg";
            var data = await resp.Content.ReadAsByteArrayAsync(_cts.Token).ConfigureAwait(false);

            if (data.Length > 0 && data.Length < ImgCacheMaxItemBytes)
            {
                lock (_imgCacheLock)
                {
                    if (!_imgMap.ContainsKey(target))
                    {
                        var node = new LinkedListNode<(string, string, byte[])>((target, ct, data));
                        _imgLru.AddLast(node);
                        _imgMap[target] = node;
                        _imgCacheBytes += data.Length;
                        while (_imgLru.Count > ImgCacheMaxItems && _imgLru.First != null)
                        {
                            var oldest = _imgLru.First;
                            _imgLru.RemoveFirst();
                            _imgMap.Remove(oldest.Value.Key);
                            _imgCacheBytes -= oldest.Value.Data.Length;
                        }
                    }
                }
            }

            await WriteResponseAsync(outStream, 200, "OK", ct, data, "Cache-Control: public, max-age=3600\r\n").ConfigureAwait(false);
        }
        catch
        {
            await WriteResponseAsync(outStream, 502, "Bad Gateway", "text/plain", Array.Empty<byte>()).ConfigureAwait(false);
        }
    }

    private async Task HandleStreamProxyAsync(Stream outStream, Dictionary<string, string> query, Dictionary<string, string> reqHeaders)
    {
        if (!query.TryGetValue("u", out var target) ||
            (!target.StartsWith("http://", StringComparison.OrdinalIgnoreCase) &&
             !target.StartsWith("https://", StringComparison.OrdinalIgnoreCase)))
        {
            await WriteResponseAsync(outStream, 403, "Forbidden", "text/plain", Array.Empty<byte>()).ConfigureAwait(false);
            return;
        }

        try
        {
            using var req = new HttpRequestMessage(HttpMethod.Get, target);
            req.Headers.TryAddWithoutValidation("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/126.0.0.0 Safari/537.36");
            req.Headers.TryAddWithoutValidation("Referer", InferReferer(target));
            req.Headers.TryAddWithoutValidation("Accept-Encoding", "identity");
            if (reqHeaders.TryGetValue("Range", out var rangeVal) && !string.IsNullOrEmpty(rangeVal))
            {
                req.Headers.TryAddWithoutValidation("Range", rangeVal);
            }

            using var resp = await _streamClient.SendAsync(req, HttpCompletionOption.ResponseHeadersRead, _cts.Token).ConfigureAwait(false);
            var mime = InferAudioMime(resp.Content.Headers.ContentType?.ToString(), target);
            int code = (int)resp.StatusCode;
            string reason = resp.ReasonPhrase ?? (code == 206 ? "Partial Content" : "OK");

            var sb = new StringBuilder();
            sb.Append($"HTTP/1.1 {code} {reason}\r\n");
            sb.Append($"Content-Type: {mime}\r\n");
            sb.Append("Accept-Ranges: bytes\r\n");
            sb.Append("Access-Control-Allow-Origin: *\r\n");
            if (resp.Content.Headers.ContentRange != null)
            {
                sb.Append($"Content-Range: {resp.Content.Headers.ContentRange}\r\n");
            }
            if (resp.Content.Headers.ContentLength.HasValue)
            {
                sb.Append($"Content-Length: {resp.Content.Headers.ContentLength.Value}\r\n");
            }
            sb.Append("Connection: close\r\n\r\n");

            await outStream.WriteAsync(Encoding.ASCII.GetBytes(sb.ToString()), _cts.Token).ConfigureAwait(false);
            using var upStream = await resp.Content.ReadAsStreamAsync(_cts.Token).ConfigureAwait(false);
            await upStream.CopyToAsync(outStream, 32768, _cts.Token).ConfigureAwait(false);
            await outStream.FlushAsync(_cts.Token).ConfigureAwait(false);
        }
        catch
        {
        }
    }

    private async Task HandleLocalFileAsync(Stream outStream, Dictionary<string, string> query, Dictionary<string, string> reqHeaders)
    {
        if (!query.TryGetValue("id", out var id) || !_localFiles.TryGetValue(id, out var fullPath) || !File.Exists(fullPath))
        {
            await WriteResponseAsync(outStream, 404, "Not Found", "text/plain", Array.Empty<byte>()).ConfigureAwait(false);
            return;
        }

        try
        {
            var fi = new FileInfo(fullPath);
            long totalLen = fi.Length;
            long start = 0;
            long end = totalLen - 1;
            bool isPartial = false;

            if (reqHeaders.TryGetValue("Range", out var rangeVal) && rangeVal.StartsWith("bytes=", StringComparison.OrdinalIgnoreCase))
            {
                var spec = rangeVal[6..].Split(',')[0].Trim();
                var parts = spec.Split('-');
                if (parts.Length == 2)
                {
                    if (long.TryParse(parts[0], out var s)) start = Math.Clamp(s, 0, Math.Max(0, totalLen - 1));
                    if (long.TryParse(parts[1], out var e)) end = Math.Clamp(e, start, Math.Max(0, totalLen - 1));
                    isPartial = true;
                }
            }

            long sendLen = Math.Max(0, end - start + 1);
            var mime = InferAudioMime(null, fullPath);

            var sb = new StringBuilder();
            sb.Append(isPartial ? "HTTP/1.1 206 Partial Content\r\n" : "HTTP/1.1 200 OK\r\n");
            sb.Append($"Content-Type: {mime}\r\n");
            sb.Append("Accept-Ranges: bytes\r\n");
            sb.Append("Access-Control-Allow-Origin: *\r\n");
            if (isPartial)
            {
                sb.Append($"Content-Range: bytes {start}-{end}/{totalLen}\r\n");
            }
            sb.Append($"Content-Length: {sendLen}\r\n");
            sb.Append("Connection: close\r\n\r\n");
            await outStream.WriteAsync(Encoding.ASCII.GetBytes(sb.ToString()), _cts.Token).ConfigureAwait(false);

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
            await outStream.FlushAsync(_cts.Token).ConfigureAwait(false);
        }
        catch
        {
        }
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
