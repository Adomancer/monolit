// Pure JS, tested in tests/panels.test.mjs.
const ENTITIES = { "&lt;": "<", "&gt;": ">", "&quot;": '"', "&apos;": "'", "&#39;": "'", "&amp;": "&" };
// Some apps send markup without asking whether it is supported. Only known tags go; other "<" stay.
export function plain(body) {
    return body.replace(/<br\s*\/?>/gi, "\n").replace(/<\/?(b|i|u|a|p|img|span)(\s[^<>]*)?\/?>/gi, "")
        .replace(/&(lt|gt|quot|apos|#39|amp);/g, e => ENTITIES[e]).trim();
}
