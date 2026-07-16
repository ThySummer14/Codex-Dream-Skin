export function assertLoopbackDebuggerUrl(value, port) {
  if (typeof value !== "string" || !value) {
    throw new Error("CDP target is missing webSocketDebuggerUrl");
  }

  const url = new URL(value);
  if (url.protocol !== "ws:" || url.hostname !== "127.0.0.1" || url.port !== String(port)) {
    throw new Error(`Refusing non-loopback CDP WebSocket endpoint: ${value}`);
  }
  if (!url.pathname.startsWith("/devtools/")) {
    throw new Error(`Unexpected CDP WebSocket path: ${url.pathname}`);
  }
  return url.href;
}

export function isExpectedRendererTarget(target, port) {
  if (target?.type !== "page" || !target.url?.startsWith("app://")) return false;
  try {
    assertLoopbackDebuggerUrl(target.webSocketDebuggerUrl, port);
    return true;
  } catch {
    return false;
  }
}
