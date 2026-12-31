// Pure JS, tested in tests/panels.test.mjs. networks: [{ name, connected, known, signal }]
export function sorted(networks) {
    const rank = n => (n.connected ? 4 : 0) + (n.known ? 2 : 0);
    return networks.filter(n => n.name).sort((a, b) => rank(b) - rank(a) || b.signal - a.signal || a.name.localeCompare(b.name));
}
