#pragma once

// Small, dependency-free pieces of the HTTP server, kept apart so they can be
// tested without sockets.

#include <windows.h>

#include <cstdint>
#include <filesystem>
#include <optional>
#include <string>
#include <string_view>

namespace pons {

struct RequestHead {
    std::string method;
    std::string path;   // decoded, without the query
    std::string query;  // raw, without the '?'
    uint64_t contentLength = 0;
    bool hasContentLength = false;
    bool keepAlive = true;
};

// Parses the request line and headers (everything before the blank line).
std::optional<RequestHead> ParseRequestHead(std::string_view head);

// Percent-decoding; '+' becomes a space when `plusIsSpace` (query strings).
std::string UrlDecode(std::string_view text, bool plusIsSpace = true);
std::string UrlEncode(std::string_view text);

// The decoded value of `name` in a query string, if present.
std::optional<std::string> QueryParam(std::string_view query, std::string_view name);

std::string JsonEscape(std::string_view text);

// A safe file name for anything a device sends: no folders, reserved
// characters, device names or invisible characters that change how the name
// reads ("gpj.exe" shown as "exe.jpg"), never empty. The harmless direction
// marks around Arabic and Hebrew names or WhatsApp's files are dropped. Longer ones than
// `maxLength` are cut, keeping the extension.
inline constexpr size_t kMaxNameLength = 200;
std::wstring SanitizeFileName(std::wstring_view name, size_t maxLength = kMaxNameLength);

// The longest name that fits in `folder` within Windows' path limit, with room
// for " (99)" and the temporary extension.
size_t MaxNameLength(const std::filesystem::path& folder);

// `folder\name`, or "name (2).ext" and so on when that file already exists.
std::filesystem::path UniquePath(const std::filesystem::path& folder, const std::wstring& name);

// Uploads are written as "name.pons-part" until they are complete.
inline constexpr wchar_t kPartialExtension[] = L".pons-part";

// Gives a completely received file its real name in `folder`, or the next
// free one when another upload takes it first. It works on the upload's own
// handle (with DELETE access, sharing nothing), so no other program can remove
// or replace the file in between. Waits a moment when Windows says it is busy.
// If it still cannot be renamed the file is left where it is and `partial`
// returned. Empty when the file is gone or doesn't hold `size` bytes.
std::filesystem::path KeepReceivedFile(HANDLE file, uint64_t size, const std::filesystem::path& partial,
                                       const std::filesystem::path& folder, const std::wstring& name);

// The mark browsers put on downloads: Windows and Office then open the file
// with their usual care. False when it could not be written: drives without
// alternate streams (FAT) can't keep it. Call it while a handle keeps the file
// from being deleted: opening the mark of a missing file would create it.
bool MarkFromAnotherComputer(const std::filesystem::path& file);

// The Content-Disposition value that makes browsers save the file with its
// real name, accents and all.
std::string AttachmentHeader(std::wstring_view fileName);

// 32 random hex characters from the system's cryptographic generator.
std::string GenerateToken();
// Compares in constant time, so the token cannot be guessed byte by byte.
bool TokensEqual(std::string_view a, std::string_view b);

// IPv4 address in host byte order.
bool IsPrivateIPv4(uint32_t address);
std::wstring FormatIPv4(uint32_t address);

// "3.4 MB" style sizes.
std::wstring FormatSize(uint64_t bytes);

}  // namespace pons
