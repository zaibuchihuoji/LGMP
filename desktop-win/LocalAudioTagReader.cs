using System.Buffers.Binary;
using System.Text;

namespace LGMP.Desktop;

/// <summary>
/// Pure C# zero-dependency streaming audio metadata & embedded cover reader.
/// Parses ID3v2.2/2.3/2.4 (MP3/WAV), RIFF WAVE, FLAC, MP4/M4A (ISO BMFF), and OGG/Opus
/// strictly via bounded FileStream header reads without loading full audio payloads into RAM.
/// </summary>
public static class LocalAudioTagReader
{
    private const int MaxTextFrameBytes = 64 * 1024;
    private const int MaxCoverBytes = 16 * 1024 * 1024;
    private static readonly Encoding Gb18030Encoding;

    static LocalAudioTagReader()
    {
        Encoding.RegisterProvider(CodePagesEncodingProvider.Instance);
        Encoding enc;
        try
        {
            enc = Encoding.GetEncoding("GB18030");
        }
        catch
        {
            enc = Encoding.Latin1;
        }
        Gb18030Encoding = enc;
    }

    private sealed class ParsedTags
    {
        public string Title = "";
        public string Artist = "";
        public string Album = "";
        public double DurationSec = 0;
        public bool HasCover = false;
        public string CoverMime = "";
        public byte[]? CoverBytes = null;
        public int CoverPictureType = -1;
    }

    public static (string Title, string Artist, string Album, double DurationSec, bool HasCover) ReadMetadata(string fullPath)
    {
        var (fbTitle, fbArtist) = SplitFileNameFallback(fullPath);
        try
        {
            if (string.IsNullOrWhiteSpace(fullPath) || !File.Exists(fullPath))
            {
                return (fbTitle, fbArtist, "", 0, false);
            }

            var tags = new ParsedTags();
            using var fs = new FileStream(fullPath, FileMode.Open, FileAccess.Read, FileShare.ReadWrite, 8192, FileOptions.SequentialScan);
            if (fs.Length >= 4)
            {
                ParseContainerStream(fs, fullPath, tags, extractCover: false);
            }

            string title = CleanTagString(tags.Title);
            string artist = CleanTagString(tags.Artist);
            string album = CleanTagString(tags.Album);

            if (string.IsNullOrWhiteSpace(title)) title = fbTitle;
            if (string.IsNullOrWhiteSpace(artist)) artist = fbArtist;
            double dur = double.IsFinite(tags.DurationSec) && tags.DurationSec > 0 ? tags.DurationSec : 0;

            return (title, artist, album, dur, tags.HasCover);
        }
        catch
        {
            return (fbTitle, fbArtist, "", 0, false);
        }
    }

    public static (string ContentType, byte[] Data)? ExtractEmbeddedCover(string fullPath)
    {
        try
        {
            if (string.IsNullOrWhiteSpace(fullPath) || !File.Exists(fullPath)) return null;

            var tags = new ParsedTags();
            using var fs = new FileStream(fullPath, FileMode.Open, FileAccess.Read, FileShare.ReadWrite, 16384, FileOptions.RandomAccess);
            if (fs.Length < 16) return null;

            ParseContainerStream(fs, fullPath, tags, extractCover: true);
            if (tags.CoverBytes != null && tags.CoverBytes.Length > 32)
            {
                var mime = NormalizeImageMime(tags.CoverMime, tags.CoverBytes);
                return (mime, tags.CoverBytes);
            }
        }
        catch
        {
        }
        return null;
    }

    public static (string Title, string Artist) SplitFileNameFallback(string fullPath)
    {
        try
        {
            var stem = (Path.GetFileNameWithoutExtension(fullPath) ?? "").Trim();
            if (string.IsNullOrWhiteSpace(stem)) return ("未知歌曲", "本地音乐");

            string[] seps = { " - ", " – ", " — " };
            foreach (var sep in seps)
            {
                int idx = stem.IndexOf(sep, StringComparison.Ordinal);
                if (idx > 0 && idx + sep.Length < stem.Length)
                {
                    var ar = stem[..idx].Trim();
                    var ti = stem[(idx + sep.Length)..].Trim();
                    if (!string.IsNullOrWhiteSpace(ar) && !string.IsNullOrWhiteSpace(ti))
                    {
                        return (ti, ar);
                    }
                }
            }
            return (stem, "本地音乐");
        }
        catch
        {
            return ("未知歌曲", "本地音乐");
        }
    }

    private static void ParseContainerStream(FileStream fs, string fullPath, ParsedTags tags, bool extractCover)
    {
        Span<byte> head = stackalloc byte[12];
        int n = ReadExactOrLess(fs, head);
        if (n < 4) return;

        long afterId3Offset = 0;
        bool hadLeadingId3 = false;

        // 1. Leading ID3v2 header (MP3, WAV with leading ID3, or ID3-prefixed FLAC)
        if (head[0] == (byte)'I' && head[1] == (byte)'D' && head[2] == (byte)'3' && n >= 10)
        {
            hadLeadingId3 = true;
            int id3Size = ReadSynchsafe32(head.Slice(6, 4));
            afterId3Offset = Math.Min(fs.Length, 10L + id3Size);
            fs.Seek(0, SeekOrigin.Begin);
            ParseId3v2At(fs, 0, fs.Length, tags, extractCover);

            if (afterId3Offset + 12 <= fs.Length)
            {
                fs.Seek(afterId3Offset, SeekOrigin.Begin);
                n = ReadExactOrLess(fs, head);
            }
            else
            {
                n = 0;
            }
        }

        // 2. FLAC ('fLaC' either at offset 0 or immediately after leading ID3v2)
        if (n >= 4 && head[0] == (byte)'f' && head[1] == (byte)'L' && head[2] == (byte)'a' && head[3] == (byte)'C')
        {
            fs.Seek(afterId3Offset + 4, SeekOrigin.Begin);
            ParseFlacBlocks(fs, tags, extractCover);
            return;
        }

        // 3. RIFF WAVE ('RIFF....WAVE')
        if (!hadLeadingId3 && n >= 12 &&
            head[0] == (byte)'R' && head[1] == (byte)'I' && head[2] == (byte)'F' && head[3] == (byte)'F' &&
            head[8] == (byte)'W' && head[9] == (byte)'A' && head[10] == (byte)'V' && head[11] == (byte)'E')
        {
            fs.Seek(12, SeekOrigin.Begin);
            ParseRiffWave(fs, tags, extractCover);
            return;
        }

        // 4. OGG / Opus ('OggS')
        if (!hadLeadingId3 && n >= 4 &&
            head[0] == (byte)'O' && head[1] == (byte)'g' && head[2] == (byte)'g' && head[3] == (byte)'S')
        {
            fs.Seek(0, SeekOrigin.Begin);
            ParseOggStream(fs, tags, extractCover);
            return;
        }

        // 5. MP4 / M4A ('ftyp' at bytes 4..7, or common top-level ISO BMFF atoms)
        if (!hadLeadingId3 && n >= 8 &&
            ((head[4] == (byte)'f' && head[5] == (byte)'t' && head[6] == (byte)'y' && head[7] == (byte)'p') ||
             (head[4] == (byte)'m' && head[5] == (byte)'o' && head[6] == (byte)'o' && head[7] == (byte)'v')))
        {
            fs.Seek(0, SeekOrigin.Begin);
            ParseMp4Boxes(fs, 0, fs.Length, tags, extractCover);
            return;
        }

        // 6. MP3 fallback: ID3v1 at EOF & MPEG frame header duration calculation
        if (!extractCover)
        {
            var ext = Path.GetExtension(fullPath);
            bool looksLikeMp3 = hadLeadingId3 ||
                                ext.Equals(".mp3", StringComparison.OrdinalIgnoreCase) ||
                                (n >= 2 && head[0] == 0xFF && (head[1] & 0xE0) == 0xE0);
            if (looksLikeMp3)
            {
                if (string.IsNullOrWhiteSpace(tags.Title) || string.IsNullOrWhiteSpace(tags.Artist) || string.IsNullOrWhiteSpace(tags.Album))
                {
                    TryParseId3v1AtEnd(fs, tags);
                }
                if (tags.DurationSec <= 0)
                {
                    tags.DurationSec = TryComputeMp3Duration(fs, afterId3Offset);
                }
            }
        }
    }

    // ==================== ID3v2.2 / v2.3 / v2.4 & ID3v1 ====================

    private static void ParseId3v2At(FileStream fs, long startOffset, long maxEndOffset, ParsedTags tags, bool extractCover)
    {
        fs.Seek(startOffset, SeekOrigin.Begin);
        Span<byte> hdr = stackalloc byte[10];
        if (ReadExactOrLess(fs, hdr) < 10) return;
        if (hdr[0] != (byte)'I' || hdr[1] != (byte)'D' || hdr[2] != (byte)'3') return;

        int verMajor = hdr[3];
        byte tagFlags = hdr[5];
        int tagSize = ReadSynchsafe32(hdr.Slice(6, 4));
        if (verMajor is < 2 or > 4 || tagSize <= 0) return;

        long tagEnd = Math.Min(maxEndOffset, startOffset + 10L + tagSize);
        bool globalUnsync = (tagFlags & 0x80) != 0;

        // Skip optional extended header
        if ((tagFlags & 0x40) != 0 && verMajor >= 3)
        {
            Span<byte> extBuf = stackalloc byte[4];
            if (ReadExactOrLess(fs, extBuf) < 4) return;
            int extSize = verMajor == 4 ? ReadSynchsafe32(extBuf) : BinaryPrimitives.ReadInt32BigEndian(extBuf);
            long skip = verMajor == 4 ? Math.Max(0, extSize - 4) : Math.Max(0, extSize);
            if (fs.Position + skip >= tagEnd) return;
            fs.Seek(skip, SeekOrigin.Current);
        }

        string fallbackAlbumArtist = "";
        Span<byte> fhdr = stackalloc byte[10];

        while (fs.Position + (verMajor == 2 ? 6 : 10) <= tagEnd)
        {
            long frameHeaderPos = fs.Position;
            int hdrLen = verMajor == 2 ? 6 : 10;
            if (ReadExactOrLess(fs, fhdr[..hdrLen]) < hdrLen) break;

            if (fhdr[0] == 0) break; // Reached zero padding
            if (!IsValidFrameId(fhdr[..(verMajor == 2 ? 3 : 4)])) break;

            string frameId;
            int frameSize;
            byte flag1 = 0;

            if (verMajor == 2)
            {
                frameId = Encoding.ASCII.GetString(fhdr[..3]);
                frameSize = (fhdr[3] << 16) | (fhdr[4] << 8) | fhdr[5];
            }
            else
            {
                frameId = Encoding.ASCII.GetString(fhdr[..4]);
                flag1 = fhdr[9];
                if (verMajor == 4)
                {
                    int syncSize = ReadSynchsafe32(fhdr.Slice(4, 4));
                    int beSize = BinaryPrimitives.ReadInt32BigEndian(fhdr.Slice(4, 4));
                    bool hasHighBit = ((fhdr[4] | fhdr[5] | fhdr[6] | fhdr[7]) & 0x80) != 0;
                    if (hasHighBit)
                    {
                        frameSize = beSize;
                    }
                    else if (syncSize != beSize && syncSize > 0 && beSize > 0)
                    {
                        frameSize = DisambiguateV24FrameSize(fs, frameHeaderPos + 10, syncSize, beSize, tagEnd);
                        fs.Seek(frameHeaderPos + 10, SeekOrigin.Begin);
                    }
                    else
                    {
                        frameSize = syncSize;
                    }
                }
                else
                {
                    frameSize = BinaryPrimitives.ReadInt32BigEndian(fhdr.Slice(4, 4));
                }
            }

            if (frameSize <= 0 || frameHeaderPos + hdrLen + frameSize > tagEnd)
            {
                break;
            }

            long nextFramePos = frameHeaderPos + hdrLen + frameSize;

            // Check compression / encryption flags
            bool skipUnsupported = verMajor == 3
                ? (flag1 & 0xC0) != 0
                : (verMajor == 4 && (flag1 & 0x0C) != 0);

            if (!skipUnsupported)
            {
                int extraPrefix = 0;
                if (verMajor == 3 && (flag1 & 0x20) != 0) extraPrefix += 1;
                if (verMajor == 4 && (flag1 & 0x40) != 0) extraPrefix += 1;
                if (verMajor == 4 && (flag1 & 0x01) != 0) extraPrefix += 4;
                bool frameUnsync = globalUnsync || (verMajor == 4 && (flag1 & 0x02) != 0);

                int payloadLen = frameSize - extraPrefix;
                if (payloadLen > 0)
                {
                    if (extraPrefix > 0) fs.Seek(extraPrefix, SeekOrigin.Current);

                    if (frameId is "TIT2" or "TT2" or "TPE1" or "TP1" or "TPE2" or "TP2" or "TALB" or "TAL" or "TLEN" or "TLE")
                    {
                        if (!extractCover && payloadLen <= MaxTextFrameBytes)
                        {
                            var raw = ReadBytes(fs, payloadLen);
                            if (frameUnsync) raw = UndoUnsynchronisation(raw);
                            string val = DecodeId3Text(raw);
                            if (!string.IsNullOrWhiteSpace(val))
                            {
                                switch (frameId)
                                {
                                    case "TIT2":
                                    case "TT2":
                                        if (string.IsNullOrEmpty(tags.Title)) tags.Title = val;
                                        break;
                                    case "TPE1":
                                    case "TP1":
                                        if (string.IsNullOrEmpty(tags.Artist)) tags.Artist = val;
                                        break;
                                    case "TPE2":
                                    case "TP2":
                                        if (string.IsNullOrEmpty(fallbackAlbumArtist)) fallbackAlbumArtist = val;
                                        break;
                                    case "TALB":
                                    case "TAL":
                                        if (string.IsNullOrEmpty(tags.Album)) tags.Album = val;
                                        break;
                                    case "TLEN":
                                    case "TLE":
                                        if (double.TryParse(val, out double ms) && ms > 0)
                                        {
                                            tags.DurationSec = ms / 1000.0;
                                        }
                                        break;
                                }
                            }
                        }
                    }
                    else if (frameId is "APIC" or "PIC")
                    {
                        if (!extractCover)
                        {
                            if (payloadLen > 32) tags.HasCover = true;
                        }
                        else if (payloadLen > 32 && payloadLen <= MaxCoverBytes && tags.CoverPictureType != 3)
                        {
                            var raw = ReadBytes(fs, payloadLen);
                            if (frameUnsync) raw = UndoUnsynchronisation(raw);
                            ParseId3PictureFrame(raw, isV22Pic: frameId == "PIC", tags);
                        }
                    }
                }
            }

            fs.Seek(nextFramePos, SeekOrigin.Begin);
            if (extractCover && tags.CoverPictureType == 3 && tags.CoverBytes != null)
            {
                break;
            }
        }

        if (string.IsNullOrWhiteSpace(tags.Artist) && !string.IsNullOrWhiteSpace(fallbackAlbumArtist))
        {
            tags.Artist = fallbackAlbumArtist;
        }
    }

    private static int DisambiguateV24FrameSize(FileStream fs, long dataStart, int syncSize, int beSize, long tagEnd)
    {
        long syncNext = dataStart + syncSize;
        if (syncNext == tagEnd) return syncSize;
        if (syncNext + 4 <= tagEnd)
        {
            fs.Seek(syncNext, SeekOrigin.Begin);
            Span<byte> peek = stackalloc byte[4];
            if (ReadExactOrLess(fs, peek) == 4 && (peek[0] == 0 || IsValidFrameId(peek)))
            {
                return syncSize;
            }
        }
        long beNext = dataStart + beSize;
        if (beNext == tagEnd) return beSize;
        if (beNext > dataStart && beNext + 4 <= tagEnd)
        {
            fs.Seek(beNext, SeekOrigin.Begin);
            Span<byte> peek = stackalloc byte[4];
            if (ReadExactOrLess(fs, peek) == 4 && (peek[0] == 0 || IsValidFrameId(peek)))
            {
                return beSize;
            }
        }
        return syncSize;
    }

    private static bool IsValidFrameId(ReadOnlySpan<byte> id)
    {
        for (int i = 0; i < id.Length; i++)
        {
            byte c = id[i];
            bool ok = (c >= (byte)'A' && c <= (byte)'Z') || (c >= (byte)'0' && c <= (byte)'9');
            if (!ok) return false;
        }
        return true;
    }

    private static byte[] UndoUnsynchronisation(byte[] src)
    {
        bool hasPattern = false;
        for (int i = 0; i < src.Length - 1; i++)
        {
            if (src[i] == 0xFF && src[i + 1] == 0x00) { hasPattern = true; break; }
        }
        if (!hasPattern) return src;

        var dst = new byte[src.Length];
        int w = 0;
        for (int i = 0; i < src.Length; i++)
        {
            dst[w++] = src[i];
            if (src[i] == 0xFF && i + 1 < src.Length && src[i + 1] == 0x00)
            {
                i++;
            }
        }
        return dst[..w];
    }

    private static string DecodeId3Text(ReadOnlySpan<byte> payload)
    {
        if (payload.Length <= 1) return "";
        byte enc = payload[0];
        var body = payload[1..];

        string raw;
        switch (enc)
        {
            case 0: // GB18030 / Latin-1
                raw = DecodeUtf8OrGb18030(body);
                break;
            case 1: // UTF-16 with BOM
                if (body.Length >= 2 && body[0] == 0xFF && body[1] == 0xFE)
                    raw = Encoding.Unicode.GetString(body[2..]);
                else if (body.Length >= 2 && body[0] == 0xFE && body[1] == 0xFF)
                    raw = Encoding.BigEndianUnicode.GetString(body[2..]);
                else
                    raw = Encoding.Unicode.GetString(body);
                break;
            case 2: // UTF-16BE without BOM
                raw = Encoding.BigEndianUnicode.GetString(body);
                break;
            case 3: // UTF-8
                raw = Encoding.UTF8.GetString(body);
                break;
            default:
                raw = DecodeUtf8OrGb18030(payload);
                break;
        }

        // Join multi-value ID3v2.4 null-separated strings (e.g. "Artist1\0Artist2") cleanly
        if (raw.IndexOf('\0') >= 0)
        {
            var parts = raw.Split('\0', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
            return string.Join(" / ", parts);
        }
        return raw.Trim();
    }

    private static string DecodeUtf8OrGb18030(ReadOnlySpan<byte> bytes)
    {
        int end = bytes.IndexOf((byte)0);
        if (end >= 0) bytes = bytes[..end];
        if (bytes.IsEmpty) return "";

        bool allAscii = true;
        for (int i = 0; i < bytes.Length; i++)
        {
            if (bytes[i] >= 0x80) { allAscii = false; break; }
        }
        if (allAscii) return Encoding.ASCII.GetString(bytes);

        return Gb18030Encoding.GetString(bytes);
    }

    private static void ParseId3PictureFrame(byte[] raw, bool isV22Pic, ParsedTags tags)
    {
        if (raw.Length <= 16) return;
        byte enc = raw[0];
        int pos = 1;
        string mime;

        if (isV22Pic)
        {
            if (pos + 3 > raw.Length) return;
            var fmt = Encoding.ASCII.GetString(raw, pos, 3).ToLowerInvariant();
            mime = fmt == "png" ? "image/png" : "image/jpeg";
            pos += 3;
        }
        else
        {
            int nullIdx = Array.IndexOf(raw, (byte)0, pos);
            if (nullIdx < 0 || nullIdx - pos > 64) return;
            mime = Encoding.ASCII.GetString(raw, pos, nullIdx - pos).Trim();
            pos = nullIdx + 1;
        }

        if (pos >= raw.Length) return;
        int picType = raw[pos++];

        // Skip null-terminated description
        if (enc is 1 or 2)
        {
            while (pos + 1 < raw.Length)
            {
                if (raw[pos] == 0 && raw[pos + 1] == 0) { pos += 2; break; }
                pos += 2;
            }
        }
        else
        {
            int descEnd = Array.IndexOf(raw, (byte)0, pos);
            if (descEnd >= 0) pos = descEnd + 1;
        }

        // Fallback magic scan if tagger wrote extra zero padding before image header
        while (pos < raw.Length - 4 && raw[pos] == 0)
        {
            pos++;
        }

        int imgLen = raw.Length - pos;
        if (imgLen <= 32)
        {
            int magicPos = FindImageMagicOffset(raw, 4);
            if (magicPos < 0 || raw.Length - magicPos <= 32) return;
            pos = magicPos;
            imgLen = raw.Length - pos;
        }
        else if (SniffImageMime(raw.AsSpan(pos)) == null)
        {
            int magicPos = FindImageMagicOffset(raw, Math.Max(4, pos - 8));
            if (magicPos >= 0 && raw.Length - magicPos > 32)
            {
                pos = magicPos;
                imgLen = raw.Length - pos;
            }
        }

        var imgData = new byte[imgLen];
        Buffer.BlockCopy(raw, pos, imgData, 0, imgLen);

        if (tags.CoverBytes == null || picType == 3)
        {
            tags.HasCover = true;
            tags.CoverMime = NormalizeImageMime(mime, imgData);
            tags.CoverBytes = imgData;
            tags.CoverPictureType = picType;
        }
    }

    private static void TryParseId3v1AtEnd(FileStream fs, ParsedTags tags)
    {
        if (fs.Length < 128) return;
        fs.Seek(-128, SeekOrigin.End);
        Span<byte> buf = stackalloc byte[128];
        if (ReadExactOrLess(fs, buf) < 128) return;
        if (buf[0] != (byte)'T' || buf[1] != (byte)'A' || buf[2] != (byte)'G') return;

        if (string.IsNullOrWhiteSpace(tags.Title))
            tags.Title = DecodeUtf8OrGb18030(buf.Slice(3, 30)).Trim();
        if (string.IsNullOrWhiteSpace(tags.Artist))
            tags.Artist = DecodeUtf8OrGb18030(buf.Slice(33, 30)).Trim();
        if (string.IsNullOrWhiteSpace(tags.Album))
            tags.Album = DecodeUtf8OrGb18030(buf.Slice(63, 30)).Trim();
    }

    private static readonly int[,] MpegBitratesLayer3 =
    {
        // Row 0: MPEG 1 Layer III; Row 1: MPEG 2 / 2.5 Layer III
        { 0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, 0 },
        { 0,  8, 16, 24, 32, 40, 48, 56,  64,  80,  96, 112, 128, 144, 160, 0 }
    };

    private static readonly int[,] MpegSampleRates =
    {
        { 11025, 12000, 8000, 0 },  // MPEG 2.5 (verBits == 0)
        { 0, 0, 0, 0 },             // Reserved (verBits == 1)
        { 22050, 24000, 16000, 0 }, // MPEG 2   (verBits == 2)
        { 44100, 48000, 32000, 0 }  // MPEG 1   (verBits == 3)
    };

    private static double TryComputeMp3Duration(FileStream fs, long startOffset)
    {
        if (startOffset >= fs.Length - 16) return 0;

        bool hasId3v1 = false;
        if (fs.Length >= 128)
        {
            fs.Seek(-128, SeekOrigin.End);
            Span<byte> tail = stackalloc byte[3];
            if (ReadExactOrLess(fs, tail) == 3 && tail[0] == (byte)'T' && tail[1] == (byte)'A' && tail[2] == (byte)'G')
            {
                hasId3v1 = true;
            }
        }

        fs.Seek(startOffset, SeekOrigin.Begin);
        var scan = ReadBytes(fs, (int)Math.Min(16384, fs.Length - startOffset));
        for (int i = 0; i <= scan.Length - 48; i++)
        {
            if (scan[i] != 0xFF || (scan[i + 1] & 0xE0) != 0xE0) continue;

            int verBits = (scan[i + 1] >> 3) & 0x03;
            int layerBits = (scan[i + 1] >> 1) & 0x03;
            int bitrateIdx = (scan[i + 2] >> 4) & 0x0F;
            int srIdx = (scan[i + 2] >> 2) & 0x03;
            int chanMode = (scan[i + 3] >> 6) & 0x03;

            if (verBits == 1 || layerBits != 1 || bitrateIdx is 0 or 15 || srIdx == 3) continue;

            int sampleRate = MpegSampleRates[verBits, srIdx];
            int bitrateKbps = MpegBitratesLayer3[verBits == 3 ? 0 : 1, bitrateIdx];
            if (sampleRate <= 0 || bitrateKbps <= 0) continue;

            int samplesPerFrame = verBits == 3 ? 1152 : 576;
            int xingRel = verBits == 3 ? (chanMode == 3 ? 21 : 36) : (chanMode == 3 ? 13 : 21);

            if (i + xingRel + 12 <= scan.Length)
            {
                var tag4 = scan.AsSpan(i + xingRel, 4);
                if (tag4.SequenceEqual("Xing"u8) || tag4.SequenceEqual("Info"u8))
                {
                    uint xFlags = BinaryPrimitives.ReadUInt32BigEndian(scan.AsSpan(i + xingRel + 4, 4));
                    if ((xFlags & 0x01) != 0)
                    {
                        uint totalFrames = BinaryPrimitives.ReadUInt32BigEndian(scan.AsSpan(i + xingRel + 8, 4));
                        if (totalFrames > 0) return (double)totalFrames * samplesPerFrame / sampleRate;
                    }
                }
            }

            if (i + 36 + 18 <= scan.Length && scan.AsSpan(i + 36, 4).SequenceEqual("VBRI"u8))
            {
                uint totalFrames = BinaryPrimitives.ReadUInt32BigEndian(scan.AsSpan(i + 36 + 14, 4));
                if (totalFrames > 0) return (double)totalFrames * samplesPerFrame / sampleRate;
            }

            long audioBytes = Math.Max(0, fs.Length - (startOffset + i) - (hasId3v1 ? 128 : 0));
            return (audioBytes * 8.0) / (bitrateKbps * 1000.0);
        }
        return 0;
    }

    // ==================== RIFF WAVE (.wav) ====================

    private static void ParseRiffWave(FileStream fs, ParsedTags tags, bool extractCover)
    {
        uint byteRate = 0;
        long dataBytes = 0;
        Span<byte> ch = stackalloc byte[8];
        Span<byte> fmt = stackalloc byte[16];
        Span<byte> listType = stackalloc byte[4];

        while (fs.Position + 8 <= fs.Length)
        {
            if (ReadExactOrLess(fs, ch) < 8) break;
            string chunkId = Encoding.ASCII.GetString(ch[..4]);
            uint chunkSize = BinaryPrimitives.ReadUInt32LittleEndian(ch.Slice(4, 4));
            long chunkDataStart = fs.Position;
            long nextChunkPos = chunkDataStart + chunkSize + (chunkSize & 1);

            if (chunkId == "fmt " && chunkSize >= 16 && !extractCover)
            {
                if (ReadExactOrLess(fs, fmt) == 16)
                {
                    byteRate = BinaryPrimitives.ReadUInt32LittleEndian(fmt.Slice(8, 4));
                }
            }
            else if (chunkId == "data")
            {
                dataBytes = chunkSize;
            }
            else if (chunkId == "LIST" && chunkSize >= 4 && chunkSize <= 256 * 1024 && !extractCover)
            {
                if (ReadExactOrLess(fs, listType) == 4 && listType.SequenceEqual("INFO"u8))
                {
                    ParseWaveInfoList(fs, Math.Min(fs.Length, chunkDataStart + chunkSize), tags);
                }
            }
            else if (chunkId.Equals("id3 ", StringComparison.OrdinalIgnoreCase) && chunkSize > 10)
            {
                ParseId3v2At(fs, chunkDataStart, Math.Min(fs.Length, chunkDataStart + chunkSize), tags, extractCover);
                if (extractCover && tags.CoverBytes != null) return;
            }

            if (nextChunkPos <= chunkDataStart || nextChunkPos > fs.Length) break;
            fs.Seek(nextChunkPos, SeekOrigin.Begin);
        }

        if (!extractCover && tags.DurationSec <= 0 && byteRate > 0 && dataBytes > 0)
        {
            tags.DurationSec = dataBytes / (double)byteRate;
        }
    }

    private static void ParseWaveInfoList(FileStream fs, long listEnd, ParsedTags tags)
    {
        Span<byte> sh = stackalloc byte[8];
        while (fs.Position + 8 <= listEnd)
        {
            if (ReadExactOrLess(fs, sh) < 8) break;
            string subId = Encoding.ASCII.GetString(sh[..4]);
            uint subSize = BinaryPrimitives.ReadUInt32LittleEndian(sh.Slice(4, 4));
            long next = fs.Position + subSize + (subSize & 1);
            if (subSize > 0 && subSize <= 4096 && fs.Position + subSize <= listEnd)
            {
                var buf = ReadBytes(fs, (int)subSize);
                var val = DecodeUtf8OrGb18030(buf).Trim();
                if (!string.IsNullOrWhiteSpace(val))
                {
                    if (subId == "INAM" && string.IsNullOrEmpty(tags.Title)) tags.Title = val;
                    else if (subId == "IART" && string.IsNullOrEmpty(tags.Artist)) tags.Artist = val;
                    else if (subId == "IPRD" && string.IsNullOrEmpty(tags.Album)) tags.Album = val;
                }
            }
            if (next <= fs.Position || next > listEnd) break;
            fs.Seek(next, SeekOrigin.Begin);
        }
    }

    // ==================== FLAC ('fLaC') ====================

    private static void ParseFlacBlocks(FileStream fs, ParsedTags tags, bool extractCover)
    {
        Span<byte> bh = stackalloc byte[4];
        Span<byte> si = stackalloc byte[18];
        int blocksSeen = 0;

        while (fs.Position + 4 <= fs.Length && blocksSeen < 64)
        {
            blocksSeen++;
            if (ReadExactOrLess(fs, bh) < 4) break;
            bool isLast = (bh[0] & 0x80) != 0;
            int blockType = bh[0] & 0x7F;
            int blockLen = (bh[1] << 16) | (bh[2] << 8) | bh[3];
            if (blockLen < 0 || fs.Position + blockLen > fs.Length) break;

            long nextPos = fs.Position + blockLen;

            if (blockType == 0 && blockLen >= 18 && !extractCover) // STREAMINFO
            {
                if (ReadExactOrLess(fs, si) == 18)
                {
                    int sampleRate = (si[10] << 12) | (si[11] << 4) | (si[12] >> 4);
                    long totalSamples = (((long)(si[13] & 0x0F)) << 32)
                                      | ((long)si[14] << 24)
                                      | ((long)si[15] << 16)
                                      | ((long)si[16] << 8)
                                      | si[17];
                    if (sampleRate > 0 && totalSamples > 0)
                    {
                        tags.DurationSec = totalSamples / (double)sampleRate;
                    }
                }
            }
            else if (blockType == 4 && blockLen > 8 && blockLen <= 2 * 1024 * 1024 && !extractCover) // VORBIS_COMMENT
            {
                var vc = ReadBytes(fs, blockLen);
                ParseVorbisCommentPayload(vc, tags, extractCover: false);
            }
            else if (blockType == 6 && blockLen > 32) // PICTURE
            {
                if (!extractCover)
                {
                    tags.HasCover = true;
                }
                else if (blockLen <= MaxCoverBytes && tags.CoverPictureType != 3)
                {
                    var pic = ReadBytes(fs, blockLen);
                    ParseFlacPictureBlock(pic, tags);
                }
            }

            fs.Seek(nextPos, SeekOrigin.Begin);
            if (isLast || (extractCover && tags.CoverPictureType == 3 && tags.CoverBytes != null))
            {
                break;
            }
        }
    }

    private static void ParseVorbisCommentPayload(ReadOnlySpan<byte> vc, ParsedTags tags, bool extractCover)
    {
        if (vc.Length < 8) return;
        uint vendorLen = BinaryPrimitives.ReadUInt32LittleEndian(vc[..4]);
        long pos = 4L + vendorLen;
        if (pos + 4 > vc.Length) return;

        uint count = BinaryPrimitives.ReadUInt32LittleEndian(vc.Slice((int)pos, 4));
        pos += 4;
        string fallbackAlbumArtist = "";

        uint maxEntries = Math.Min(count, 256u);
        for (uint i = 0; i < maxEntries && pos + 4 <= vc.Length; i++)
        {
            uint len = BinaryPrimitives.ReadUInt32LittleEndian(vc.Slice((int)pos, 4));
            pos += 4;
            if (len == 0 || pos + len > vc.Length)
            {
                if (pos + len > vc.Length) break;
                continue;
            }

            var entrySpan = vc.Slice((int)pos, (int)len);
            pos += len;

            int eq = entrySpan.IndexOf((byte)'=');
            if (eq <= 0 || eq > 64) continue;

            string key = Encoding.ASCII.GetString(entrySpan[..eq]).Trim();
            var valSpan = entrySpan[(eq + 1)..];

            if (key.Equals("METADATA_BLOCK_PICTURE", StringComparison.OrdinalIgnoreCase))
            {
                if (!extractCover)
                {
                    if (valSpan.Length > 48) tags.HasCover = true;
                }
                else if (valSpan.Length > 48 && valSpan.Length <= MaxCoverBytes && tags.CoverPictureType != 3)
                {
                    try
                    {
                        var b64Str = Encoding.ASCII.GetString(valSpan).Trim();
                        var picBytes = Convert.FromBase64String(b64Str);
                        ParseFlacPictureBlock(picBytes, tags);
                    }
                    catch
                    {
                    }
                }
                continue;
            }

            if (extractCover || valSpan.Length > MaxTextFrameBytes) continue;
            string val = Encoding.UTF8.GetString(valSpan).Trim();
            if (string.IsNullOrEmpty(val)) continue;

            if (key.Equals("TITLE", StringComparison.OrdinalIgnoreCase))
            {
                if (string.IsNullOrEmpty(tags.Title)) tags.Title = val;
            }
            else if (key.Equals("ARTIST", StringComparison.OrdinalIgnoreCase))
            {
                tags.Artist = string.IsNullOrEmpty(tags.Artist) ? val : $"{tags.Artist} / {val}";
            }
            else if (key.Equals("ALBUMARTIST", StringComparison.OrdinalIgnoreCase))
            {
                if (string.IsNullOrEmpty(fallbackAlbumArtist)) fallbackAlbumArtist = val;
            }
            else if (key.Equals("ALBUM", StringComparison.OrdinalIgnoreCase))
            {
                if (string.IsNullOrEmpty(tags.Album)) tags.Album = val;
            }
        }

        if (string.IsNullOrWhiteSpace(tags.Artist) && !string.IsNullOrWhiteSpace(fallbackAlbumArtist))
        {
            tags.Artist = fallbackAlbumArtist;
        }
    }

    private static void ParseFlacPictureBlock(ReadOnlySpan<byte> pic, ParsedTags tags)
    {
        if (pic.Length < 32) return;
        int pos = 0;
        int picType = (int)BinaryPrimitives.ReadUInt32BigEndian(pic.Slice(pos, 4));
        pos += 4;

        uint mimeLen = BinaryPrimitives.ReadUInt32BigEndian(pic.Slice(pos, 4));
        pos += 4;
        if (mimeLen > 128 || pos + mimeLen + 4 > pic.Length) return;
        string mime = Encoding.ASCII.GetString(pic.Slice(pos, (int)mimeLen)).Trim();
        pos += (int)mimeLen;

        uint descLen = BinaryPrimitives.ReadUInt32BigEndian(pic.Slice(pos, 4));
        pos += 4;
        if (descLen > 65536 || pos + descLen + 20 > pic.Length) return;
        pos += (int)descLen;

        pos += 16; // width, height, color depth, indexed color count
        uint dataLen = BinaryPrimitives.ReadUInt32BigEndian(pic.Slice(pos, 4));
        pos += 4;
        if (dataLen <= 32 || dataLen > MaxCoverBytes || pos + dataLen > pic.Length) return;

        var imgData = pic.Slice(pos, (int)dataLen).ToArray();
        if (tags.CoverBytes == null || picType == 3)
        {
            tags.HasCover = true;
            tags.CoverMime = NormalizeImageMime(mime, imgData);
            tags.CoverBytes = imgData;
            tags.CoverPictureType = picType;
        }
    }

    // ==================== MP4 / M4A (ISO BMFF) ====================

    private static void ParseMp4Boxes(FileStream fs, long start, long end, ParsedTags tags, bool extractCover)
    {
        fs.Seek(start, SeekOrigin.Begin);
        Span<byte> bh = stackalloc byte[16];
        Span<byte> probe = stackalloc byte[8];

        while (fs.Position + 8 <= end)
        {
            long boxStart = fs.Position;
            if (ReadExactOrLess(fs, bh[..8]) < 8) break;

            ulong size32 = BinaryPrimitives.ReadUInt32BigEndian(bh[..4]);
            string boxType = Encoding.Latin1.GetString(bh.Slice(4, 4));

            long headerLen = 8;
            long boxSize;
            if (size32 == 1)
            {
                if (ReadExactOrLess(fs, bh.Slice(8, 8)) < 8) break;
                ulong size64 = BinaryPrimitives.ReadUInt64BigEndian(bh.Slice(8, 8));
                if (size64 < 16 || size64 > (ulong)(end - boxStart)) break;
                boxSize = (long)size64;
                headerLen = 16;
            }
            else if (size32 == 0)
            {
                boxSize = end - boxStart;
            }
            else
            {
                if (size32 < 8) break;
                boxSize = (long)size32;
            }

            long boxEnd = Math.Min(end, boxStart + boxSize);
            long payloadStart = boxStart + headerLen;
            if (boxEnd <= payloadStart) break;

            if (boxType is "moov" or "udta")
            {
                ParseMp4Boxes(fs, payloadStart, boxEnd, tags, extractCover);
            }
            else if (boxType == "meta")
            {
                // ISO 'meta' is normally a FullBox (4-byte version/flags); probe whether child box starts at +4 or +0
                long childStart = payloadStart + 4;
                if (payloadStart + 8 <= boxEnd)
                {
                    fs.Seek(payloadStart, SeekOrigin.Begin);
                    if (ReadExactOrLess(fs, probe) == 8)
                    {
                        string possibleType = Encoding.Latin1.GetString(probe.Slice(4, 4));
                        if (possibleType is "hdlr" or "ilst" or "keys")
                        {
                            childStart = payloadStart;
                        }
                    }
                }
                if (childStart + 8 <= boxEnd)
                {
                    ParseMp4Boxes(fs, childStart, boxEnd, tags, extractCover);
                }
            }
            else if (boxType == "mvhd" && !extractCover)
            {
                ParseMp4Mvhd(fs, payloadStart, boxEnd, tags);
            }
            else if (boxType == "ilst")
            {
                ParseMp4Ilst(fs, payloadStart, boxEnd, tags, extractCover);
            }

            fs.Seek(boxEnd, SeekOrigin.Begin);
            if (extractCover && tags.CoverBytes != null) return;
        }
    }

    private static void ParseMp4Mvhd(FileStream fs, long start, long end, ParsedTags tags)
    {
        long len = end - start;
        if (len < 20) return;
        fs.Seek(start, SeekOrigin.Begin);
        Span<byte> buf = stackalloc byte[32];
        int n = ReadExactOrLess(fs, buf[..(int)Math.Min(32, len)]);
        if (n < 20) return;

        byte version = buf[0];
        if (version == 0)
        {
            uint timeScale = BinaryPrimitives.ReadUInt32BigEndian(buf.Slice(12, 4));
            uint duration = BinaryPrimitives.ReadUInt32BigEndian(buf.Slice(16, 4));
            if (timeScale > 0 && duration > 0 && duration != uint.MaxValue)
            {
                tags.DurationSec = duration / (double)timeScale;
            }
        }
        else if (version == 1 && n >= 32)
        {
            uint timeScale = BinaryPrimitives.ReadUInt32BigEndian(buf.Slice(20, 4));
            ulong duration = BinaryPrimitives.ReadUInt64BigEndian(buf.Slice(24, 8));
            if (timeScale > 0 && duration > 0 && duration != ulong.MaxValue)
            {
                tags.DurationSec = duration / (double)timeScale;
            }
        }
    }

    private static void ParseMp4Ilst(FileStream fs, long start, long end, ParsedTags tags, bool extractCover)
    {
        fs.Seek(start, SeekOrigin.Begin);
        Span<byte> ih = stackalloc byte[8];
        string fallbackAlbumArtist = "";

        // FourCC constants: ©nam = 0xA96E616D, ©ART = 0xA9415254, aART = 0x61415254, ©alb = 0xA9616C62, covr = 0x636F7672
        const uint FourCcNam = 0xA96E616Du;
        const uint FourCcArt = 0xA9415254u;
        const uint FourCcaArt = 0x61415254u;
        const uint FourCcAlb = 0xA9616C62u;
        const uint FourCcCovr = 0x636F7672u;

        while (fs.Position + 8 <= end)
        {
            long itemStart = fs.Position;
            if (ReadExactOrLess(fs, ih) < 8) break;
            uint itemSize = BinaryPrimitives.ReadUInt32BigEndian(ih[..4]);
            uint itemCode = BinaryPrimitives.ReadUInt32BigEndian(ih.Slice(4, 4));
            if (itemSize < 8) break;
            long itemEnd = Math.Min(end, itemStart + itemSize);

            if (itemCode == FourCcCovr)
            {
                ReadMp4DataAtom(fs, itemStart + 8, itemEnd, isCover: true, extractCover: extractCover, out _, tags);
            }
            else if (!extractCover && itemCode is FourCcNam or FourCcArt or FourCcaArt or FourCcAlb)
            {
                if (ReadMp4DataAtom(fs, itemStart + 8, itemEnd, isCover: false, extractCover: false, out string textVal, tags) &&
                    !string.IsNullOrWhiteSpace(textVal))
                {
                    if (itemCode == FourCcNam && string.IsNullOrEmpty(tags.Title)) tags.Title = textVal;
                    else if (itemCode == FourCcArt && string.IsNullOrEmpty(tags.Artist)) tags.Artist = textVal;
                    else if (itemCode == FourCcaArt && string.IsNullOrEmpty(fallbackAlbumArtist)) fallbackAlbumArtist = textVal;
                    else if (itemCode == FourCcAlb && string.IsNullOrEmpty(tags.Album)) tags.Album = textVal;
                }
            }

            fs.Seek(itemEnd, SeekOrigin.Begin);
            if (extractCover && tags.CoverBytes != null) return;
        }

        if (string.IsNullOrWhiteSpace(tags.Artist) && !string.IsNullOrWhiteSpace(fallbackAlbumArtist))
        {
            tags.Artist = fallbackAlbumArtist;
        }
    }

    private static bool ReadMp4DataAtom(
        FileStream fs,
        long start,
        long end,
        bool isCover,
        bool extractCover,
        out string textResult,
        ParsedTags tags)
    {
        textResult = "";
        fs.Seek(start, SeekOrigin.Begin);
        Span<byte> dh = stackalloc byte[16];

        while (fs.Position + 16 <= end)
        {
            long subStart = fs.Position;
            if (ReadExactOrLess(fs, dh) < 16) break;
            uint subSize = BinaryPrimitives.ReadUInt32BigEndian(dh[..4]);
            string subType = Encoding.Latin1.GetString(dh.Slice(4, 4));
            if (subSize < 16) break;
            long subEnd = Math.Min(end, subStart + subSize);

            if (subType == "data")
            {
                uint dataType = BinaryPrimitives.ReadUInt32BigEndian(dh.Slice(8, 4)) & 0x00FFFFFFu;
                long valLen = subEnd - (subStart + 16);
                if (valLen > 0)
                {
                    if (isCover)
                    {
                        if (!extractCover)
                        {
                            if (valLen > 32) tags.HasCover = true;
                            return true;
                        }
                        if (valLen > 32 && valLen <= MaxCoverBytes && tags.CoverBytes == null)
                        {
                            var img = ReadBytes(fs, (int)valLen);
                            string fallbackMime = dataType == 14 ? "image/png" : "image/jpeg";
                            tags.HasCover = true;
                            tags.CoverMime = NormalizeImageMime(fallbackMime, img);
                            tags.CoverBytes = img;
                            tags.CoverPictureType = 3;
                            return true;
                        }
                    }
                    else if (valLen <= MaxTextFrameBytes)
                    {
                        var bytes = ReadBytes(fs, (int)valLen);
                        textResult = dataType == 2
                            ? Encoding.BigEndianUnicode.GetString(bytes).Trim()
                            : Encoding.UTF8.GetString(bytes).Trim();
                        return true;
                    }
                }
            }

            fs.Seek(subEnd, SeekOrigin.Begin);
        }
        return false;
    }

    // ==================== OGG / Opus ('OggS') ====================

    private static void ParseOggStream(FileStream fs, ParsedTags tags, bool extractCover)
    {
        int sampleRate = 0;
        int preSkip = 0;
        bool isOpus = false;
        int packetsCompleted = 0;
        int maxPacketCap = extractCover ? (MaxCoverBytes + 65536) : (2 * 1024 * 1024);

        using var packetBuf = new MemoryStream();
        Span<byte> pageHdr = stackalloc byte[27];
        Span<byte> segTable = stackalloc byte[255];

        int pagesRead = 0;
        while (fs.Position + 27 <= fs.Length && pagesRead < 48 && packetsCompleted < 2)
        {
            pagesRead++;
            if (ReadExactOrLess(fs, pageHdr) < 27) break;
            if (pageHdr[0] != (byte)'O' || pageHdr[1] != (byte)'g' || pageHdr[2] != (byte)'g' || pageHdr[3] != (byte)'S')
            {
                break;
            }

            int segCount = pageHdr[26];
            if (segCount > 0 && ReadExactOrLess(fs, segTable[..segCount]) < segCount) break;

            for (int s = 0; s < segCount && packetsCompleted < 2; s++)
            {
                int lace = segTable[s];
                if (lace > 0)
                {
                    if (fs.Position + lace > fs.Length) return;
                    if (packetBuf.Length + lace <= maxPacketCap)
                    {
                        var chunk = ReadBytes(fs, lace);
                        packetBuf.Write(chunk, 0, chunk.Length);
                    }
                    else
                    {
                        fs.Seek(lace, SeekOrigin.Current);
                    }
                }

                if (lace < 255)
                {
                    packetsCompleted++;
                    var pkt = packetBuf.ToArray();
                    packetBuf.SetLength(0);

                    if (packetsCompleted == 1)
                    {
                        if (pkt.Length >= 16 && pkt[0] == 0x01 && pkt.AsSpan(1, 6).SequenceEqual("vorbis"u8))
                        {
                            sampleRate = (int)BinaryPrimitives.ReadUInt32LittleEndian(pkt.AsSpan(12, 4));
                        }
                        else if (pkt.Length >= 12 && pkt.AsSpan(0, 8).SequenceEqual("OpusHead"u8))
                        {
                            isOpus = true;
                            sampleRate = 48000;
                            preSkip = BinaryPrimitives.ReadUInt16LittleEndian(pkt.AsSpan(10, 2));
                        }
                    }
                    else if (packetsCompleted == 2)
                    {
                        if (pkt.Length > 15 && pkt[0] == 0x03 && pkt.AsSpan(1, 6).SequenceEqual("vorbis"u8))
                        {
                            ParseVorbisCommentPayload(pkt.AsSpan(7), tags, extractCover);
                        }
                        else if (pkt.Length > 16 && pkt.AsSpan(0, 8).SequenceEqual("OpusTags"u8))
                        {
                            ParseVorbisCommentPayload(pkt.AsSpan(8), tags, extractCover);
                        }
                    }
                }
            }
        }

        // Compute Ogg/Opus duration from final page granule position in last 64 KB
        if (!extractCover && tags.DurationSec <= 0 && sampleRate > 0)
        {
            long tailSize = Math.Min(65536, fs.Length);
            fs.Seek(fs.Length - tailSize, SeekOrigin.Begin);
            var tail = ReadBytes(fs, (int)tailSize);
            for (int i = tail.Length - 27; i >= 0; i--)
            {
                if (tail[i] == (byte)'O' && tail[i + 1] == (byte)'g' && tail[i + 2] == (byte)'g' && tail[i + 3] == (byte)'S' && tail[i + 4] == 0)
                {
                    long granule = BinaryPrimitives.ReadInt64LittleEndian(tail.AsSpan(i + 6, 8));
                    if (granule > 0)
                    {
                        long effectiveSamples = isOpus ? Math.Max(0, granule - preSkip) : granule;
                        tags.DurationSec = effectiveSamples / (double)sampleRate;
                        break;
                    }
                }
            }
        }
    }

    // ==================== Shared Binary & MIME Helpers ====================

    private static int ReadSynchsafe32(ReadOnlySpan<byte> b)
        => ((b[0] & 0x7F) << 21) | ((b[1] & 0x7F) << 14) | ((b[2] & 0x7F) << 7) | (b[3] & 0x7F);

    private static int ReadExactOrLess(Stream s, Span<byte> buffer)
    {
        int total = 0;
        while (total < buffer.Length)
        {
            int n = s.Read(buffer[total..]);
            if (n <= 0) break;
            total += n;
        }
        return total;
    }

    private static byte[] ReadBytes(Stream s, int count)
    {
        var buf = new byte[count];
        int n = ReadExactOrLess(s, buf);
        return n == count ? buf : buf[..n];
    }

    private static string CleanTagString(string? s)
    {
        if (string.IsNullOrWhiteSpace(s)) return "";
        return s.Replace("\0", "").Trim();
    }

    public static string? SniffImageMime(ReadOnlySpan<byte> data)
    {
        if (data.Length >= 4)
        {
            if (data[0] == 0xFF && data[1] == 0xD8 && data[2] == 0xFF) return "image/jpeg";
            if (data[0] == 0x89 && data[1] == 0x50 && data[2] == 0x4E && data[3] == 0x47) return "image/png";
            if (data[0] == 0x47 && data[1] == 0x49 && data[2] == 0x46 && data[3] == 0x38) return "image/gif";
        }
        if (data.Length >= 12 &&
            data[0] == (byte)'R' && data[1] == (byte)'I' && data[2] == (byte)'F' && data[3] == (byte)'F' &&
            data[8] == (byte)'W' && data[9] == (byte)'E' && data[10] == (byte)'B' && data[11] == (byte)'P')
        {
            return "image/webp";
        }
        return null;
    }

    private static int FindImageMagicOffset(byte[] data, int startIdx)
    {
        int limit = Math.Min(data.Length - 4, startIdx + 512);
        for (int i = Math.Max(0, startIdx); i <= limit; i++)
        {
            if (SniffImageMime(data.AsSpan(i)) != null) return i;
        }
        return -1;
    }

    private static string NormalizeImageMime(string? declaredMime, ReadOnlySpan<byte> data)
    {
        var sniffed = SniffImageMime(data);
        if (sniffed != null) return sniffed;
        var m = (declaredMime ?? "").Trim().ToLowerInvariant();
        if (m.StartsWith("image/")) return m;
        if (m.Contains("png")) return "image/png";
        if (m.Contains("webp")) return "image/webp";
        if (m.Contains("gif")) return "image/gif";
        return "image/jpeg";
    }
}
