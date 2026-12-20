"""Render shared static navigation. Run with --write to refresh the public pages."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1] / 'site'
INFO = {'privacy', 'support', 'terms', 'imprint'}
def navigation(page):
    name = page.stem
    film = page.parent.name == 'filme'
    prefix = '../' if film else ''
    home = '' if name == 'index' else prefix + 'index.html'
    contact = home + ('#anfrage-' + name if film else '#kontakt')
    music = home + ('#track-' + name if film and name != 'in-litore' else '#musik')
    def item(label, target, key=None):
        current = ' aria-current="page"' if name == key else ''
        return f'<a href="{target}"{current}>{label}</a>'
    def link(label, key):
        return item(label, prefix + key + '.html', key)
    price = ('' if name == 'produktion' else prefix+'produktion.html')+'#preise'
    channels = '#kanaele' if name == 'links' else prefix+'links.html#kanaele'
    header = f"""<header class="sd-head">
    <div class="sd-bar">
      <a class="sd-mark" href="{prefix}index.html" aria-label="SKYDOWN Startseite"><img src="{prefix}assets/skydown-logo.png" width="38" height="44" alt="">SKYDOWN</a>
      <nav aria-label="Hauptnavigation">
        {link('Arbeiten','arbeiten')}
        {link('Leistungen','produktion')}
        {item('Preise',price)}
        <div class="sd-wide">{item('Musik',music)}{link('Merch','merch')}{item('App',home+'#app')}</div>
        <details class="sd-more">
          <summary>Mehr</summary>
          <div>
            {link('Yang D. Nash','profil')}
            {link('Produktionsstandard','standard')}
            <div class="sd-narrow">{item('Musik',music)}{link('Merch','merch')}{item('App &amp; KI',home+'#app')}</div>
            {item('Alle Kanäle',channels)}
            {link('Support','support')}
          </div>
        </details>
      </nav>
      <a class="sd-start" href="{contact}">Projekt anfragen <span aria-hidden="true">↗</span></a>
    </div>
  </header>"""
    footer = f"""<nav class="sd-directory" aria-label="SKYDOWN im Überblick">
    <div><strong>SKYDOWN</strong><span>Filmproduktion &amp; Entwicklung<br>Hamburg · Yang D. Nash</span>
      {item('Projekt anfragen ↗',contact)}</div>
    <div><strong>Produktion</strong>{link('Arbeiten &amp; Artists','arbeiten')}{link('Leistungen','produktion')}{item('Pakete &amp; Preise',price)}{item('Drehgenehmigungen',prefix+'produktion.html#freigaben')}</div>
    <div><strong>Studio</strong>{link('Yang D. Nash','profil')}{link('Produktionsstandard','standard')}{item('Qualifikationen',home+'#profil')}{item('Kanäle',channels)}</div>
    <div><strong>Entdecken</strong>{item('Musik',music)}{link('Merch','merch')}{item('Skydown x 22',home+'#app')}{link('Support','support')}</div>
  </nav>"""
    return header, footer

stale = []
for page in sorted(ROOT.rglob('*.html')):
    before = page.read_text()
    header, footer = navigation(page)
    text = re.sub(r'<header class="(?:studio-header|topbar|sd-head)">.*?</header>',lambda _: header,before,count=1,flags=re.S)
    text = re.sub(r'<nav class="sd-directory".*?</nav>\s*','',text,flags=re.S)
    text = re.sub(r'<footer class="(?:studio-footer|footer)\b',lambda m: footer+'\n  '+m[0],text,count=1)
    if 'studio-nav.css' not in text:
        prefix = '../' if page.parent.name == 'filme' else ''
        text = text.replace('</head>',f'  <link rel="stylesheet" href="{prefix}studio-nav.css">\n  <script defer src="{prefix}studio-nav.js"></script>\n</head>')
    if page.stem in INFO:
        text = text.replace('<body>', '<body class="sd-info">')
    if text.count(header)!=1 or text.count(footer)!=1:
        raise ValueError(page)
    if text!=before:
        stale.append(page.name)
        if '--write' in sys.argv:
            page.write_text(text)
if stale and '--write' not in sys.argv:
    raise SystemExit('Navigation aktualisieren mit --write: '+', '.join(stale))
print('Navigation:', len(list(ROOT.rglob('*.html'))), 'Seiten')
