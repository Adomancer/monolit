// Where a widget lies on the wallpaper, and whether that spot is bright. Pure JS, tested in tests/layout.test.mjs.
export const ON_BLOCK = ["block", "strip", "paper", "cover", "rows", "fill", "whole"];

// The largest "W x H" in the output of `file`; JPEG also reports its density that way.
export function pictureSize(description) {
    let best = null;
    const re = /(\d+) ?x ?(\d+)/g;
    for (let m = re.exec(description); m; m = re.exec(description)) if (!best || m[1] * m[2] > best.w * best.h) best = { w: +m[1], h: +m[2] };
    return best;
}
// A rectangle on the screen, as pixels of a picture that covers the screen and is cropped evenly.
export function onPicture(r, screenW, screenH, picture) {
    const scale = Math.max(screenW / picture.w, screenH / picture.h);
    const left = (picture.w * scale - screenW) / 2, top = (picture.h * scale - screenH) / 2;
    return { x: Math.round((r.x + left) / scale), y: Math.round((r.y + top) / scale), w: Math.max(1, Math.round(r.w / scale)), h: Math.max(1, Math.round(r.h / scale)) };
}
// colour channels are 0-1
export function isBright(r, g, b) {
    const lin = v => v <= .04045 ? v / 12.92 : ((v + .055) / 1.055) ** 2.4;
    return .2126 * lin(r) + .7152 * lin(g) + .0722 * lin(b) > .32;
}
