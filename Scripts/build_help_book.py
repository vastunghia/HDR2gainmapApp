#!/usr/bin/python3
"""Builds the app's Apple Help Book from docs/GUIDE.md. Run by the "Build Help Book" phase of the app target.

    build_help_book.py <GUIDE.md> <output.help> <book id> <version> <build> <work folder>

The book is made in the work folder and then moved to its place in one step: Xcode's script sandbox lets a phase write
its declared output, but nothing inside it. The two must be on the same volume.

Each "## " section of the guide becomes a page, and the introduction becomes the index page. The line after a "## "
heading holds the description of the page (index page and search results), in a comment that GitHub does not show:

    <!-- help: What the page is about. -->

"<!-- help: index -->" puts the section at the end of the index page instead. Anchors are those of GitHub (heading in
lowercase, hyphens for spaces), so [text](#anchor) links work in both places, and the app can open a page by anchor.

Markdown understood: headings, paragraphs, "-" lists, fenced code, ">" quotes, one-line <picture> screenshots, and
**bold**, *italic*, `code`, [links](url) in the text. Anything else stops the build rather than coming out wrong.
"""
import html, os, plistlib, re, shutil, struct, subprocess, sys

HELP = re.compile(r'<!-- help: (.+) -->$')
PICTURE = re.compile(r'<picture><source media="\(prefers-color-scheme: dark\)" srcset="([^"]+)">'
                     r'<img alt="([^"]*)" src="([^"]+)"></picture>$')


def fail(message):
    sys.exit(f"error: help book: {message}")


def slug(heading):
    return re.sub(r"[^\w\- ]", "", heading.lower()).replace(" ", "-")


def png_size(path):
    with open(path, "rb") as f:
        head = f.read(24)
    if head[:8] != b"\x89PNG\r\n\x1a\n":
        fail(f"{path} is not a PNG")
    return struct.unpack(">II", head[16:24])


class Book:
    def __init__(self, guide, output):
        self.folder = os.path.dirname(os.path.abspath(guide))
        self.pages_folder = os.path.join(output, "Contents/Resources/en.lproj")
        self.page_of = {}     # anchor -> file name

    def inline(self, text):
        codes = []

        def keep_code(m):
            codes.append(f"<code>{html.escape(m[1], quote=False)}</code>")
            return f"\0{len(codes) - 1}\0"

        def link(m):
            url = m[2]
            if url.startswith("#"):
                if url[1:] not in self.page_of:
                    fail(f"no heading for the link {url}")
                url = self.page_of[url[1:]] + url
            elif not url.startswith("https://"):
                fail(f"the link {url} would not work in the app: use an https:// or a #heading link")
            return f'<a href="{html.escape(url)}">{m[1]}</a>'

        text = html.escape(re.sub(r"`([^`]+)`", keep_code, text), quote=False)
        text = re.sub(r"\[([^\]]+)\]\(([^)]+)\)", link, text)
        text = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", text)
        text = re.sub(r"\*(.+?)\*", r"<em>\1</em>", text)
        return re.sub(r"\0(\d+)\0", lambda m: codes[int(m[1])], text)

    def picture(self, match):
        dark, alt, light = match.groups()
        for source, name in ((dark, "dark"), (light, "light")):
            target = os.path.join(self.pages_folder, "images", name)
            os.makedirs(target, exist_ok=True)
            shutil.copyfile(os.path.join(self.folder, source), os.path.join(target, os.path.basename(source)))
        width, height = png_size(os.path.join(self.folder, light))
        # The screenshots are taken on Retina displays: two pixels per point.
        return (f'<p><picture><source media="(prefers-color-scheme: dark)" srcset="images/dark/{os.path.basename(dark)}">'
                f'<img alt="{html.escape(html.unescape(alt))}" src="images/light/{os.path.basename(light)}" '
                f'width="{width // 2}" height="{height // 2}"></picture></p>')

    def body(self, lines):
        out, i = [], 0
        while i < len(lines):
            line = lines[i]
            if not line.strip():
                i += 1
            elif line.startswith("### "):
                heading = line[4:].strip()
                out.append(f'<a name="{slug(heading)}"></a>\n<h2 id="{slug(heading)}">{self.inline(heading)}</h2>')
                i += 1
            elif line.startswith("```"):
                end = next((j for j in range(i + 1, len(lines)) if lines[j].startswith("```")), None)
                if end is None:
                    fail("code block without an end")
                out.append("<pre><code>" + html.escape("\n".join(lines[i + 1:end]), quote=False) + "</code></pre>")
                i = end + 1
            elif PICTURE.match(line):
                out.append(self.picture(PICTURE.match(line)))
                i += 1
            elif line.startswith("- "):
                items = []
                while i < len(lines) and (lines[i].startswith("- ") or (lines[i].startswith("  ") and lines[i].strip())):
                    if lines[i].startswith("- "):
                        items.append(lines[i][2:].strip())
                    elif lines[i].strip().startswith("- "):
                        fail(f"nested list: {lines[i]}")
                    else:
                        items[-1] += " " + lines[i].strip()
                    i += 1
                out.append("<ul>\n" + "\n".join(f"<li>{self.inline(item)}</li>" for item in items) + "\n</ul>")
            elif line.startswith(">"):
                quote = []
                while i < len(lines) and lines[i].startswith(">"):
                    quote.append(lines[i][1:].strip())
                    i += 1
                out.append(f"<blockquote>{self.inline(' '.join(quote))}</blockquote>")
            elif re.match(r"[<#|!*+]|\d+\. ", line) and not line.startswith("**"):
                fail(f"Markdown not supported in the guide: {line}")
            else:
                paragraph = []
                while i < len(lines) and lines[i].strip() and not re.match(r"- |>|```|#|<", lines[i]):
                    paragraph.append(lines[i].strip())
                    i += 1
                out.append(f"<p>{self.inline(' '.join(paragraph))}</p>")
        return "\n".join(out)

    def write(self, name, title, description, body, extra_head=""):
        with open(os.path.join(self.pages_folder, name), "w", encoding="utf-8") as f:
            f.write(f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>{html.escape(title)}</title>
{extra_head}<meta name="description" content="{html.escape(description)}">
<link rel="stylesheet" href="help.css">
</head>
<body>
{body}
</body>
</html>
""")


def main():
    if len(sys.argv) != 7:
        sys.exit(__doc__)
    guide, destination, book_id, version, build, work = sys.argv[1:]
    title = "Controluce Help"
    with open(guide, encoding="utf-8") as f:
        intro, *sections = re.split(r"^## ", f.read(), flags=re.M)

    if os.path.basename(destination) != "Controluce.help":
        fail(f"unexpected output {destination}")
    work = os.path.join(work, "HelpBook")
    shutil.rmtree(work, ignore_errors=True)
    output = os.path.join(work, "Controluce.help")
    book = Book(guide, output)
    os.makedirs(book.pages_folder)
    shutil.copyfile(os.path.join(book.folder, "help/help.css"), os.path.join(book.pages_folder, "help.css"))

    # First the anchors, so that links can point forward.
    pages, closing = [], []
    for section in sections:
        heading, *lines = section.split("\n")
        heading = heading.strip()
        first = next((n for n, l in enumerate(lines) if l.strip()), 0)
        comment = HELP.match(lines[first].strip()) if lines else None
        if not comment:
            fail(f'"## {heading}" needs a "<!-- help: description -->" line under it')
        lines = lines[first + 1:]
        in_index = comment[1] == "index"
        name = "index.html" if in_index else slug(heading) + ".html"
        for anchor in [slug(heading)] + [slug(l[4:].strip()) for l in lines if l.startswith("### ")]:
            if anchor in book.page_of:
                fail(f"two headings give the same anchor, {anchor}")
            book.page_of[anchor] = name
        (closing if in_index else pages).append((heading, comment[1], name, lines))

    for heading, description, name, lines in pages:
        anchor = slug(heading)
        book.write(name, heading, description,
                   f'<a name="{anchor}"></a>\n<h1 id="{anchor}">{book.inline(heading)}</h1>\n{book.body(lines)}')

    intro_lines = [l for l in intro.split("\n") if not l.startswith("# ")]
    links = "\n".join(f'<li><a href="{name}">{html.escape(heading)}</a><span>{html.escape(description)}</span></li>'
                      for heading, description, name, _ in pages)
    end = "\n".join(f'<a name="{slug(h)}"></a>\n<h2 id="{slug(h)}">{book.inline(h)}</h2>\n{book.body(lines)}'
                    for h, _, _, lines in closing)
    book.write("index.html", title, "Turn HDR photos into HEIC files with a gain map.",
               f'<h1>{title}</h1>\n{book.body(intro_lines)}\n<ul class="pages">\n{links}\n</ul>\n{end}',
               extra_head=f'<meta name="AppleTitle" content="{title}">\n')

    index = "Controluce.cshelpindex"
    with open(os.path.join(output, "Contents/Info.plist"), "wb") as f:
        plistlib.dump({
            "CFBundleDevelopmentRegion": "en",
            "CFBundleIdentifier": book_id,
            "CFBundleInfoDictionaryVersion": "6.0",
            "CFBundleName": "Controluce",
            "CFBundlePackageType": "BNDL",
            "CFBundleShortVersionString": version,
            "CFBundleVersion": build,
            "HPDBookAccessPath": "index.html",
            "HPDBookIndexPath": index,
            "HPDBookTitle": title,
            "HPDBookType": "3",
        }, f)
    subprocess.run(["/usr/bin/hiutil", "-I", "corespotlight", "-Caf", os.path.join(book.pages_folder, index),
                    "-s", "en", "-l", "en", book.pages_folder], check=True)

    if os.path.lexists(destination):
        os.rename(destination, os.path.join(work, "previous.help"))
    os.rename(output, destination)
    shutil.rmtree(work)
    print(f"help book: {len(pages) + 1} pages")


main()
