# On Second Thought: where everything lives

The page (`/show/index.html`) contains no episode content. It reads `data/episodes.json`
and builds the hero, Coming Up cards, and Episode Archives from it. To add or change an
episode, edit that one file, add the files it points to, and push.

## Folder map (all paths are inside ost-live/show/)

| What | Where |
| --- | --- |
| Episode data (titles, dates, summaries, links) | `data/episodes.json` |
| Episode artwork, one per episode | `images/episodes/epNN.jpg` (two digits: ep01, ep13) |
| Promo slides for an episode | `promo/epNN/` |
| Monthly newsletter issue | `newsletters/YYYY-MM/` |
| Sponsor logos, host photos, other site art | `images/` |

The page does not display `promo/` or `newsletters/` yet. They exist so every asset has one
known home from the day it is made.

## Fields in each episode record

| Field | Meaning |
| --- | --- |
| `number` | Episode number. |
| `status` | `upcoming` or `archived`. |
| `title` | Episode title, without quotation marks. |
| `subtitle` | Shown after the title on Coming Up cards. Optional. |
| `tagline` | Hero line after "Episode N". Falls back to `subtitle`. Optional. |
| `airs` | Air date and time, like `2027-02-10T19:00:00-06:00` (use -06:00 in winter, -05:00 in summer). Required for `upcoming`. |
| `month` | `YYYY-MM`. Used for archived episodes that have no `airs`. |
| `summary` | The paragraph shown on the hero (upcoming) or archive card. |
| `art` | Path to the artwork. Blank uses the generic show image. |
| `links.youtube` | Watch link. Used first. |
| `links.facebook` | Watch link. Used if there is no YouTube link; if both exist, a small "f" button appears. |
| `links.podcast` | Podcast episode page (headphones button). Blank hides the button. |
| `links.resources` | Resources / quiz page (page button). Blank hides the button. |

A blank watch link is allowed. The Watch button stays on the card but goes nowhere.

## Site-wide switches (the `site` block)

| Field | Meaning |
| --- | --- |
| `liveStreamUrl` | Where the footer "Live Stream" link goes. Blank = goes nowhere. |
| `newsletterFormAction` | Sign-up form address. Blank = the form sends nothing anywhere. |

## Monthly routine

1. Before the show: add the new `upcoming` record (with `airs`, `title`, `summary`) and drop its art in `images/episodes/`.
2. Go live: put the YouTube and Facebook links in the record.
3. After the show: change `status` to `archived`, then add the podcast and resources links when they exist.
4. Add next month's `upcoming` record. The page picks the earliest upcoming episode as the hero.
5. Push to the repository. Cloudflare publishes it.

If no `upcoming` record exists, the page shows the newest archived episode in the hero and hides the Coming Up section.
