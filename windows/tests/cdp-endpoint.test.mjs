import assert from "node:assert/strict";
import test from "node:test";

import {
  assertLoopbackDebuggerUrl,
  isExpectedRendererTarget,
} from "../scripts/cdp-endpoint.mjs";

test("accepts a loopback CDP page endpoint on the selected port", () => {
  const value = "ws://127.0.0.1:9335/devtools/page/abc";
  assert.equal(assertLoopbackDebuggerUrl(value, 9335), value);
  assert.equal(isExpectedRendererTarget({
    type: "page",
    url: "app://codex/index.html",
    webSocketDebuggerUrl: value,
  }, 9335), true);
});

test("rejects external, wrong-port, and non-page endpoints", () => {
  assert.throws(
    () => assertLoopbackDebuggerUrl("ws://192.168.1.10:9335/devtools/page/abc", 9335),
    /non-loopback/,
  );
  assert.throws(
    () => assertLoopbackDebuggerUrl("ws://127.0.0.1:9444/devtools/page/abc", 9335),
    /non-loopback/,
  );
  assert.equal(isExpectedRendererTarget({
    type: "worker",
    url: "app://codex/index.html",
    webSocketDebuggerUrl: "ws://127.0.0.1:9335/devtools/worker/abc",
  }, 9335), false);
});
