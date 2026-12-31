import test from "node:test";
import assert from "node:assert/strict";
import { read, sessionPath } from "../logic/logind.mjs";

test("logind signals", () => {
    const me = sessionPath("3");
    assert.equal(me, "/org/freedesktop/login1/session/_33");
    assert.equal(sessionPath("c2"), "/org/freedesktop/login1/session/c2");
    assert.equal(sessionPath("12"), "/org/freedesktop/login1/session/_312");
    assert.equal(read(`${me}: org.freedesktop.login1.Session.Lock ()`, me), "lock");
    assert.equal(read("/org/freedesktop/login1/session/_34: org.freedesktop.login1.Session.Lock ()", me), null);
    assert.equal(read("/org/freedesktop/login1: org.freedesktop.login1.Manager.PrepareForSleep (true,)", me), "sleep");
    assert.equal(read("/org/freedesktop/login1: org.freedesktop.login1.Manager.PrepareForSleep (false,)", me), "wake");
    assert.equal(read("The name org.freedesktop.login1 is owned by :1.5", me), null);
});
