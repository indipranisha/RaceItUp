// Keep the bundled version and the /latest download links usable if GitHub is offline.
async function showLatestRelease() {
  try {
    const response = await fetch('https://api.github.com/repos/indipranisha/RaceItUp/releases/latest', {
      credentials: 'omit',
      referrerPolicy: 'no-referrer',
      cache: 'no-cache'
    });
    if (!response.ok) return;
    const { tag_name: version, draft, prerelease } = await response.json();
    if (draft || prerelease || typeof version !== 'string' || !/^v\d+\.\d+\.\d+$/.test(version)) return;
    for (const label of document.querySelectorAll('[data-version]')) label.textContent = version;
    document.querySelector('[data-release-label]').textContent = 'Latest';
  } catch {
    // An offline browser or content blocker can prevent the release check.
  }
}

showLatestRelease();
