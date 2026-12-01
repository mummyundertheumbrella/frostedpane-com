// Keeps internal folders off the public site: retired material, work awaiting approval,
// material held for later, build scripts, and the repo's working notes.
const BLOCKED = [/^\/_historical(\/|$)/i, /^\/_next-push(\/|$)/i, /^\/_future(\/|$)/i, /^\/scripts(\/|$)/i, /^\/claude\.md$/i, /^\/readme\.(txt|md)$/i, /^\/_config\.yml$/i];

export async function onRequest({ request, next }) {
  const path = new URL(request.url).pathname;
  if (BLOCKED.some((re) => re.test(path))) {
    return new Response("Not found", { status: 404, headers: { "content-type": "text/plain; charset=utf-8" } });
  }
  return next();
}
