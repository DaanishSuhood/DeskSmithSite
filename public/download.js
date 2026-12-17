// Points the download buttons straight at each tool's latest release. Without this, or if GitHub can't be reached,
// they open the release page. Never write a version number into the page.
(function () {
  const KEEP = 30 * 60 * 1000; // GitHub allows 60 unsigned requests an hour

  async function latest(repo) {
    const key = "release:" + repo;
    try {
      const kept = JSON.parse(sessionStorage.getItem(key) || "null");
      if (kept && Date.now() - kept.at < KEEP) return kept.release;
    } catch {}
    const reply = await fetch("https://api.github.com/repos/DaanishSuhood/" + repo + "/releases/latest", {
      headers: { Accept: "application/vnd.github+json" },
    });
    if (!reply.ok) throw new Error("HTTP " + reply.status);
    const json = await reply.json();
    const release = {
      version: String(json.tag_name || "").replace(/^v/i, ""),
      assets: (json.assets || []).map((a) => ({ name: a.name, url: a.browser_download_url, size: a.size })),
    };
    try { sessionStorage.setItem(key, JSON.stringify({ at: Date.now(), release })); } catch {}
    return release;
  }

  const links = [...document.querySelectorAll("a[data-get]")];
  for (const repo of new Set(links.map((a) => a.dataset.repo))) {
    latest(repo).then((release) => {
      for (const link of links) {
        if (link.dataset.repo !== repo) continue;
        const name = link.dataset.get === "setup" ? new RegExp("^" + repo + "-Setup-.*\\.exe$", "i") : new RegExp("^" + repo + "\\.exe$", "i");
        const asset = release.assets.find((a) => name.test(a.name));
        if (!asset) continue; // the release page it already points to will do
        link.href = asset.url;
        link.title = asset.name + ", " + (asset.size / 1048576).toFixed(1) + " MB";
      }
      const line = document.querySelector('.version[data-repo="' + repo + '"]');
      if (line && release.version) line.textContent = "Version " + release.version;
    }).catch(() => {});
  }
})();
