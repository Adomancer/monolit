// Reads `gdbus monitor` output for logind. Pure JS, tested in tests/lock.test.mjs.
// Returns "lock", "unlock", "sleep", "wake" or null. `session` is the object path of this session.
export function read(line, session) {
    if (/\.Manager\.PrepareForSleep \(true,\)/.test(line)) return "sleep";
    if (/\.Manager\.PrepareForSleep \(false,\)/.test(line)) return "wake";
    const m = line.match(/^(\S+): org\.freedesktop\.login1\.Session\.(Lock|Unlock) \(\)/);
    return m && m[1] === session ? m[2].toLowerCase() : null;
}
// What logind calls session "3" is .../session/_33: everything but letters and digits is escaped, and a leading digit too.
export function sessionPath(id) {
    return "/org/freedesktop/login1/session/" + id.replace(/^[0-9]|[^A-Za-z0-9]/g, c => "_" + c.charCodeAt(0).toString(16).padStart(2, "0"));
}
