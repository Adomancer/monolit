import test from "node:test";
import assert from "node:assert/strict";
import { entry, same, parse, serialize, KEEP, DAYS } from "../logic/history.mjs";

const now = 1e12, note = (more = {}) => ({ id: 3, appName: "Mail", appIcon: "mail", image: "", summary: "Hi", body: "There", urgency: 1, actions: [{}], ...more });
test("what is written comes back", () => assert.deepEqual(parse(serialize([entry(note(), now - 5)]), now), [entry(note(), now - 5)]));
test("buttons are gone, their sender does not listen any more", () => assert.deepEqual(entry(note(), now).actions, []));
test("only pictures that are files are kept", () => {
    assert.equal(entry(note({ image: "image://qsimage/1" }), now).image, "");
    assert.equal(entry(note({ image: "file:///a.png" }), now).image, "file:///a.png");
    assert.equal(entry(note({ image: "/a.png" }), now).image, "/a.png");
    assert.equal(entry(note({ image: "image://icon//a b.png" }), now).image, "/a b.png");
    assert.deepEqual([entry(note({ image: "image://icon/firefox", appIcon: "" }), now)].map(e => [e.image, e.appIcon]), [["", "firefox"]]);
});
test("a screenshot can still be drawn on", () => {
    const e = entry(note({ hints: { "x-monolit-edit": "/a.png" } }), now);
    assert.equal(e.edit, "/a.png"); assert.equal(parse(serialize([e]), now)[0].edit, "/a.png");
});
test("old ones go, and there is a most", () => {
    const old = entry(note(), now - DAYS * 86400000), many = Array.from({ length: KEEP + 9 }, (_, i) => entry(note({ id: i }), now - i));
    assert.equal(parse(serialize([old]), now).length, 0);
    assert.equal(parse(serialize(many), now).length, KEEP);
});
test("an empty file is a fresh start, a broken one is null", () => {
    assert.deepEqual(parse("", now), []);
    for (const t of ["{", "[]", "null", '{"version": 9, "entries": []}', '{"version": 1}']) assert.equal(parse(t, now), null, t);
});
test("odd entries do no harm", () => {
    const [e, ...rest] = parse('{"version": 1, "entries": [null, {"time": "x"}, {"time": 999999999999, "summary": 5, "urgency": 7}]}', now);
    assert.equal(rest.length, 0); assert.equal(e.summary, ""); assert.equal(e.urgency, 1);
});
test("the same notification after a reload is recognised", () => {
    assert.ok(same(entry(note(), now), note()));
    assert.ok(!same(entry(note(), now), note({ body: "Other" })));
});
