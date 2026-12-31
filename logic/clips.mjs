// Reads `cliphist list`. Pure JS, tested in tests/search.test.mjs.
export function parse(output) {
    return output.split("\n").filter(l => l.includes("\t")).map(line => {
        const cut = line.indexOf("\t"), id = line.slice(0, cut), text = line.slice(cut + 1);
        const image = text.match(/^\[\[ binary data (.+?) (png|jpe?g|bmp|webp|gif) (\d+)x(\d+) \]\]$/);
        return image ? { id, line, text: `${image[3]} × ${image[4]}`, image: true, width: +image[3], height: +image[4] } : { id, line, text: text.trim(), image: false };
    });
}
export function filter(clips, query) {
    const q = query.trim().toLowerCase();
    return q ? clips.filter(c => !c.image && c.text.toLowerCase().includes(q)) : clips;
}
