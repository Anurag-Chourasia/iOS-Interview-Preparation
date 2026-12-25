"""Check local destinations, including links into GitHub chapters and Pages."""
import json
import re
from pathlib import Path
from urllib.parse import urlsplit, parse_qs, unquote

from bs4 import BeautifulSoup
from markdown_it import MarkdownIt

root = Path.cwd()
site = "https://anurag-chourasia.github.io/iOS-Interview-Preparation/"
repo = "https://github.com/Anurag-Chourasia/iOS-Interview-Preparation/"
anchors = {}
links = []
parser = MarkdownIt().enable("table")
for path in [*root.glob("*.md"), *root.glob("guides/*.md"), root / "Practice/README.md"]:
    tokens = parser.parse(path.read_text())
    anchors[path] = set()
    for i, token in enumerate(tokens):
        if token.type == "heading_open":
            title = tokens[i + 1].content.lower()
            anchors[path].add(re.sub(r"[^\w -]", "", title).replace(" ", "-"))
        if token.type == "fence":
            assert token.map[1] - token.map[0] == token.content.count("\n") + 2, path
        for item in token.children or []:
            if item.type == "link_open":
                links.append((path, item.attrGet("href")))

pages = {}
for path in (root / "docs").glob("*.html"):
    page = BeautifulSoup(path.read_text(), "html.parser")
    pages[path.name] = page
    ids = [e["id"] for e in page.select("[id]")]
    assert len(ids) == len(set(ids)), path
    anchors[path] = set(ids)
    links.extend((path, e["href"]) for e in page.select("a[href]"))
    links.extend((path, e["src"]) for e in page.select("[src]"))

cards = pages["questions.html"].select("article > details")
expected = {f"Q{i:03}" for i in range(1, 820)} | {f"C{i:02}" for i in range(1, 42)}
assert {c["id"] for c in cards} == expected
for card in cards:
    assert card.select_one(".follow" if card["id"][0] == "Q" else "code.language-swift"), card["id"]

home = (root / "docs/index.html").read_text()
plans = json.JSONDecoder().raw_decode(home.split("const plans = ")[1])[0]
related = json.JSONDecoder().raw_decode(home.split("const related=")[1])[0]
assert set(plans) == set(related) == {"7", "30", "90"}
for length, days in plans.items():
    path = root / (length + "-DAYS.md")
    rows = re.findall(r"^- \[ \] Day (\d+) · \[(.*?)\]\((.*?)\) — (.*)$", path.read_text(), re.M)
    assert len(rows) == len(days) == len(related[length]) == int(length)
    for index, (day, title, lesson, task) in enumerate(rows):
        assert int(day) == index + 1 and [title, lesson, task] == days[index], (length, day)
        target = related[length][index]
        page = "questions.html" if target in expected else "workshop.html"
        assert target in anchors[root / "docs" / page], (length, day, target)

for source, href in links:
    url = urlsplit(href)
    if href.startswith(site):
        target = root / "docs" / url.path[len(urlsplit(site).path):]
    elif href.startswith(repo + "issues/new"):
        template = parse_qs(url.query)["template"][0]
        target = root / ".github/ISSUE_TEMPLATE" / template
    elif href.startswith((repo + "blob/main/", repo + "tree/main/")):
        target = root / url.path.split("/main/", 1)[1]
    elif url.scheme:
        continue
    else:
        target = (source.parent / unquote(url.path)).resolve() if url.path else source
    if target == root / "docs":
        target /= "index.html"
    assert target.exists() and target.is_relative_to(root), (source, href)
    if url.fragment:
        assert unquote(url.fragment) in anchors.get(target, set()), (source, href)
print(len(links), "links inspected,", len(cards), "cards and 127 daily tasks checked")
