const redirects = [
  swap("meme.vern.cc", [
    "knowyourmeme.com",
  ]),
  swap("biblioreads.eu.org", [
    "www.goodreads.com",
    "goodreads.com",
  ]),
  swap("red.chatoyer.de", [
    "www.reddit.com",
    "reddit.com",
  ]),
  replace(
    "https://www.youtube.com/watch?v=\\1",
    "^https://(?:www\\.|m\\.)?youtube\\.com/shorts/([^/?#]+).*$",
  ),
]

function swap(redirect_to, redirect_froms) {
  return {
    redirect: { transform: { host: redirect_to } },
    condition: { requestDomains: redirect_froms },
  }
}

function replace(redirect_to, redirect_from) {
  return {
    redirect: { regexSubstitution: redirect_to },
    condition: { regexFilter: redirect_from },
  }
}

glide.autocmds.create("ConfigLoaded", async () => {
  for (const [id, redirect] of redirects.entries())
    // id is 0 is ignored
    await configureRedirect(id+1, redirect)
  cleanupDanglingRedirects(redirects)
});

async function configureRedirect(id, { redirect, condition }) {
  await browser.declarativeNetRequest.updateDynamicRules({
   removeRuleIds: [id],
   addRules: [
     {
       id: id,
       priority: 1,
       action: { type: "redirect", redirect },
       condition: { ...condition, resourceTypes: ["main_frame"] },
     },
   ],
  })
}

// When a redirect is removed from config, it is still persisted between
// browser sessions and needs to be explicitly removed
async function cleanupDanglingRedirects(configRules) {
  const browserRules = await browser.declarativeNetRequest.getDynamicRules()
  const danglingRules = browserRules
    .filter(r => r.id > configRules.length)
    .map(r => r.id)
  await browser.declarativeNetRequest.updateDynamicRules({
   removeRuleIds: danglingRules,
  })
}
